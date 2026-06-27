class itch_directed_seq extends uvm_sequence #(itch_seq_item);
  `uvm_object_utils(itch_directed_seq)

  itch_scoreboard sb;

  function new(string name = "itch_directed_seq");
    super.new(name);
  endfunction

  task body();
    itch_seq_item item;

    // --- Add Order ---
    item = itch_seq_item::type_id::create("add");
    item.raw_bytes = new[36];
    item.raw_bytes[0]  = 8'h41;
    item.raw_bytes[1]  = 8'h00; item.raw_bytes[2]  = 8'h01;
    item.raw_bytes[3]  = 8'h00; item.raw_bytes[4]  = 8'h01;
    item.raw_bytes[5]  = 8'h00; item.raw_bytes[6]  = 8'h00;
    item.raw_bytes[7]  = 8'h00; item.raw_bytes[8]  = 8'h00;
    item.raw_bytes[9]  = 8'h00; item.raw_bytes[10] = 8'h00;
    // order_ref = 0xDEADBEEF12345678
    item.raw_bytes[11] = 8'hDE; item.raw_bytes[12] = 8'hAD;
    item.raw_bytes[13] = 8'hBE; item.raw_bytes[14] = 8'hEF;
    item.raw_bytes[15] = 8'h12; item.raw_bytes[16] = 8'h34;
    item.raw_bytes[17] = 8'h56; item.raw_bytes[18] = 8'h78;
    item.raw_bytes[19] = 8'h42; // 'B' Buy
    // shares = 1000 = 0x000003E8
    item.raw_bytes[20] = 8'h00; item.raw_bytes[21] = 8'h00;
    item.raw_bytes[22] = 8'h03; item.raw_bytes[23] = 8'hE8;
    // symbol = "AAPL    "
    item.raw_bytes[24] = 8'h41; item.raw_bytes[25] = 8'h41;
    item.raw_bytes[26] = 8'h50; item.raw_bytes[27] = 8'h4C;
    item.raw_bytes[28] = 8'h20; item.raw_bytes[29] = 8'h20;
    item.raw_bytes[30] = 8'h20; item.raw_bytes[31] = 8'h20;
    // price = 1500000 = 0x0016E360
    item.raw_bytes[32] = 8'h00; item.raw_bytes[33] = 8'h16;
    item.raw_bytes[34] = 8'hE3; item.raw_bytes[35] = 8'h60;
    item.msg_type     = 8'h41;
    item.stock_locate = 16'h0001;
    item.order_ref    = 64'hDEADBEEF12345678;
    item.side         = 1'b1;
    item.shares       = 32'd1000;
    item.stock_symbol = 64'h4141504C20202020;
    item.price        = 32'd1500000;
    sb.exp_q.push_back(item);
    start_item(item); finish_item(item);

    // --- Delete Order ---
    item = itch_seq_item::type_id::create("del");
    item.raw_bytes = new[19];
    item.raw_bytes[0]  = 8'h44;
    item.raw_bytes[1]  = 8'h00; item.raw_bytes[2]  = 8'h02;
    item.raw_bytes[3]  = 8'h00; item.raw_bytes[4]  = 8'h01;
    item.raw_bytes[5]  = 8'h00; item.raw_bytes[6]  = 8'h00;
    item.raw_bytes[7]  = 8'h00; item.raw_bytes[8]  = 8'h00;
    item.raw_bytes[9]  = 8'h00; item.raw_bytes[10] = 8'h00;
    item.raw_bytes[11] = 8'hCA; item.raw_bytes[12] = 8'hFE;
    item.raw_bytes[13] = 8'hBA; item.raw_bytes[14] = 8'hBE;
    item.raw_bytes[15] = 8'hDE; item.raw_bytes[16] = 8'hAD;
    item.raw_bytes[17] = 8'hC0; item.raw_bytes[18] = 8'hDE;
    item.msg_type     = 8'h44;
    item.stock_locate = 16'h0002;
    item.order_ref    = 64'hCAFEBABEDEADC0DE;
    sb.exp_q.push_back(item);
    start_item(item); finish_item(item);

    // --- Cancel Order ---
    item = itch_seq_item::type_id::create("can");
    item.raw_bytes = new[23];
    item.raw_bytes[0]  = 8'h58;
    item.raw_bytes[1]  = 8'h00; item.raw_bytes[2]  = 8'h03;
    item.raw_bytes[3]  = 8'h00; item.raw_bytes[4]  = 8'h01;
    item.raw_bytes[5]  = 8'h00; item.raw_bytes[6]  = 8'h00;
    item.raw_bytes[7]  = 8'h00; item.raw_bytes[8]  = 8'h00;
    item.raw_bytes[9]  = 8'h00; item.raw_bytes[10] = 8'h00;
    item.raw_bytes[11] = 8'h11; item.raw_bytes[12] = 8'h22;
    item.raw_bytes[13] = 8'h33; item.raw_bytes[14] = 8'h44;
    item.raw_bytes[15] = 8'h55; item.raw_bytes[16] = 8'h66;
    item.raw_bytes[17] = 8'h77; item.raw_bytes[18] = 8'h88;
    // cancelled_shares = 500 = 0x000001F4
    item.raw_bytes[19] = 8'h00; item.raw_bytes[20] = 8'h00;
    item.raw_bytes[21] = 8'h01; item.raw_bytes[22] = 8'hF4;
    item.msg_type         = 8'h58;
    item.stock_locate     = 16'h0003;
    item.order_ref        = 64'h1122334455667788;
    item.cancelled_shares = 32'd500;
    sb.exp_q.push_back(item);
    start_item(item); finish_item(item);

    // --- Trade Message ---
    item = itch_seq_item::type_id::create("trd");
    item.raw_bytes = new[48];
    item.raw_bytes[0]  = 8'h50;
    item.raw_bytes[1]  = 8'h00; item.raw_bytes[2]  = 8'h04;
    item.raw_bytes[3]  = 8'h00; item.raw_bytes[4]  = 8'h01;
    item.raw_bytes[5]  = 8'h00; item.raw_bytes[6]  = 8'h00;
    item.raw_bytes[7]  = 8'h00; item.raw_bytes[8]  = 8'h00;
    item.raw_bytes[9]  = 8'h00; item.raw_bytes[10] = 8'h00;
    item.raw_bytes[11] = 8'hAA; item.raw_bytes[12] = 8'hBB;
    item.raw_bytes[13] = 8'hCC; item.raw_bytes[14] = 8'hDD;
    item.raw_bytes[15] = 8'hEE; item.raw_bytes[16] = 8'hFF;
    item.raw_bytes[17] = 8'h00; item.raw_bytes[18] = 8'h11;
    item.raw_bytes[19] = 8'h53; // 'S' Sell
    // shares = 200 = 0x000000C8
    item.raw_bytes[20] = 8'h00; item.raw_bytes[21] = 8'h00;
    item.raw_bytes[22] = 8'h00; item.raw_bytes[23] = 8'hC8;
    // symbol = "TSLA    "
    item.raw_bytes[24] = 8'h54; item.raw_bytes[25] = 8'h53;
    item.raw_bytes[26] = 8'h4C; item.raw_bytes[27] = 8'h41;
    item.raw_bytes[28] = 8'h20; item.raw_bytes[29] = 8'h20;
    item.raw_bytes[30] = 8'h20; item.raw_bytes[31] = 8'h20;
    // price = 2500000 = 0x00262490
    item.raw_bytes[32] = 8'h00; item.raw_bytes[33] = 8'h26;
    item.raw_bytes[34] = 8'h24; item.raw_bytes[35] = 8'h90;
    // bytes 36-39 unused
    item.raw_bytes[36] = 8'h00; item.raw_bytes[37] = 8'h00;
    item.raw_bytes[38] = 8'h00; item.raw_bytes[39] = 8'h00;
    // match_number = 0xFEEDFACECAFED00D
    item.raw_bytes[40] = 8'hFE; item.raw_bytes[41] = 8'hED;
    item.raw_bytes[42] = 8'hFA; item.raw_bytes[43] = 8'hCE;
    item.raw_bytes[44] = 8'hCA; item.raw_bytes[45] = 8'hFE;
    item.raw_bytes[46] = 8'hD0; item.raw_bytes[47] = 8'h0D;
    item.msg_type     = 8'h50;
    item.stock_locate = 16'h0004;
    item.order_ref    = 64'hAABBCCDDEEFF0011;
    item.side         = 1'b0;
    item.shares       = 32'd200;
    item.stock_symbol = 64'h54534C4120202020;
    item.price        = 32'd2500000;
    item.match_number = 64'hFEEDFACECAFED00D;
    sb.exp_q.push_back(item);
    start_item(item); finish_item(item);

    #5000;
  endtask

endclass

class itch_base_test extends uvm_test;
  `uvm_component_utils(itch_base_test)

  itch_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = itch_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    itch_directed_seq seq;
    phase.raise_objection(this);
    seq    = itch_directed_seq::type_id::create("seq");
    seq.sb = env.scoreboard;
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask

endclass
