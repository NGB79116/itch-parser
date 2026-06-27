class itch_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(itch_scoreboard)

  uvm_analysis_imp #(itch_seq_item, itch_scoreboard) analysis_export;

  itch_seq_item exp_q[$];
  int pass_count;
  int fail_count;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
    pass_count = 0;
    fail_count = 0;
  endfunction

  function void write(itch_seq_item got);
    itch_seq_item exp;

    if (exp_q.size() == 0) begin
      `uvm_error("SCOREBOARD", "Received output but expected queue is empty!")
      fail_count++;
      return;
    end

    exp = exp_q.pop_front();

    if (got.msg_type !== exp.msg_type || got.stock_locate !== exp.stock_locate) begin
      `uvm_error("SCOREBOARD", $sformatf(
        "HEADER MISMATCH: got msg_type=0x%0h stock_locate=0x%0h | exp msg_type=0x%0h stock_locate=0x%0h",
        got.msg_type, got.stock_locate, exp.msg_type, exp.stock_locate))
      fail_count++;
      return;
    end

    if (got.order_ref !== exp.order_ref) begin
      `uvm_error("SCOREBOARD", $sformatf(
        "ORDER_REF MISMATCH: got=0x%016h exp=0x%016h", got.order_ref, exp.order_ref))
      fail_count++;
      return;
    end

    case (exp.msg_type)
      8'h41: begin
        if (got.price !== exp.price || got.shares !== exp.shares ||
            got.side !== exp.side || got.stock_symbol !== exp.stock_symbol) begin
          `uvm_error("SCOREBOARD", $sformatf(
            "ADD ORDER field mismatch: got price=%0d shares=%0d side=%0b | exp price=%0d shares=%0d side=%0b",
            got.price, got.shares, got.side, exp.price, exp.shares, exp.side))
          fail_count++;
        end else begin
          `uvm_info("SCOREBOARD", $sformatf("PASS ADD ORDER ref=0x%016h price=%0d shares=%0d",
            got.order_ref, got.price, got.shares), UVM_LOW)
          pass_count++;
        end
      end
      8'h44: begin
        `uvm_info("SCOREBOARD", $sformatf("PASS DELETE ORDER ref=0x%016h", got.order_ref), UVM_LOW)
        pass_count++;
      end
      8'h58: begin
        if (got.cancelled_shares !== exp.cancelled_shares) begin
          `uvm_error("SCOREBOARD", $sformatf(
            "CANCEL ORDER shares mismatch: got=%0d exp=%0d",
            got.cancelled_shares, exp.cancelled_shares))
          fail_count++;
        end else begin
          `uvm_info("SCOREBOARD", $sformatf("PASS CANCEL ORDER ref=0x%016h cancelled=%0d",
            got.order_ref, got.cancelled_shares), UVM_LOW)
          pass_count++;
        end
      end
      8'h50: begin
        if (got.price !== exp.price || got.shares !== exp.shares ||
            got.match_number !== exp.match_number) begin
          `uvm_error("SCOREBOARD", $sformatf(
            "TRADE MESSAGE mismatch: got price=%0d shares=%0d match=0x%016h | exp price=%0d shares=%0d match=0x%016h",
            got.price, got.shares, got.match_number, exp.price, exp.shares, exp.match_number))
          fail_count++;
        end else begin
          `uvm_info("SCOREBOARD", $sformatf("PASS TRADE ref=0x%016h price=%0d match=0x%016h",
            got.order_ref, got.price, got.match_number), UVM_LOW)
          pass_count++;
        end
      end
      default: begin
        `uvm_error("SCOREBOARD", $sformatf("Unknown msg_type=0x%0h in expected queue", exp.msg_type))
        fail_count++;
      end
    endcase
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SCOREBOARD", $sformatf(
      "\n============================================\n  SCOREBOARD SUMMARY: %0d PASSED / %0d FAILED\n============================================",
      pass_count, fail_count), UVM_NONE)
  endfunction

endclass
