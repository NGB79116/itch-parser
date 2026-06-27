class itch_rand_seq extends uvm_sequence #(itch_seq_item);
  `uvm_object_utils(itch_rand_seq)

  itch_scoreboard sb;
  int unsigned num_messages = 50;

  function new(string name = "itch_rand_seq");
    super.new(name);
  endfunction

  task body();
    // Corner cases first
    send_add_order(16'h0001, 64'hFFFFFFFFFFFFFFFF, 1'b1, 32'hFFFFFFFF,
                   64'h4141504C20202020, 32'd0);
    send_delete_order(16'h0001, 64'hFFFFFFFFFFFFFFFF);
    send_cancel_order(16'h0001, 64'h0000000000000001, 32'd1);
    send_trade(16'hFFFF, 64'h0000000000000001, 1'b0, 32'd1,
               64'h4141504C20202020, 32'd77359400, 64'hFFFFFFFFFFFFFFFF);

    // Random messages
    for (int i = 0; i < num_messages - 4; i++) begin
      case ($urandom() % 4)
        0: send_add_order(
             $urandom() % 65536,
             {$urandom(), $urandom()},
             $urandom() % 2,
             $urandom() % 100000 + 1,
             64'h4141504C20202020,
             $urandom() % 77359400);
        1: send_delete_order(
             $urandom() % 65536,
             {$urandom(), $urandom()});
        2: send_cancel_order(
             $urandom() % 65536,
             {$urandom(), $urandom()},
             $urandom() % 100000 + 1);
        3: send_trade(
             $urandom() % 65536,
             {$urandom(), $urandom()},
             $urandom() % 2,
             $urandom() % 100000 + 1,
             64'h4141504C20202020,
             $urandom() % 77359400,
             {$urandom(), $urandom()});
      endcase
    end
    #5000;
  endtask

  task send_add_order(logic [15:0] sl, logic [63:0] oref, logic side,
                      logic [31:0] shares, logic [63:0] sym, logic [31:0] price);
    itch_seq_item item;
    item = itch_seq_item::type_id::create("add");
    item.raw_bytes = new[36];
    item.raw_bytes[0]  = 8'h41;
    item.raw_bytes[1]  = sl[15:8];   item.raw_bytes[2]  = sl[7:0];
    item.raw_bytes[3]  = 8'h00;      item.raw_bytes[4]  = 8'h01;
    foreach (item.raw_bytes[i]) if (i>=5 && i<=10) item.raw_bytes[i] = 8'h00;
    for (int i=0;i<8;i++) item.raw_bytes[11+i] = oref[63-i*8 -: 8];
    item.raw_bytes[19] = side ? 8'h42 : 8'h53;
    for (int i=0;i<4;i++) item.raw_bytes[20+i] = shares[31-i*8 -: 8];
    for (int i=0;i<8;i++) item.raw_bytes[24+i] = sym[63-i*8 -: 8];
    for (int i=0;i<4;i++) item.raw_bytes[32+i] = price[31-i*8 -: 8];
    item.msg_type=8'h41; item.stock_locate=sl; item.order_ref=oref;
    item.side=side; item.shares=shares; item.stock_symbol=sym; item.price=price;
    sb.exp_q.push_back(item);
    start_item(item); finish_item(item);
  endtask

  task send_delete_order(logic [15:0] sl, logic [63:0] oref);
    itch_seq_item item;
    item = itch_seq_item::type_id::create("del");
    item.raw_bytes = new[19];
    item.raw_bytes[0] = 8'h44;
    item.raw_bytes[1] = sl[15:8]; item.raw_bytes[2] = sl[7:0];
    item.raw_bytes[3] = 8'h00;   item.raw_bytes[4] = 8'h01;
    foreach (item.raw_bytes[i]) if (i>=5 && i<=10) item.raw_bytes[i] = 8'h00;
    for (int i=0;i<8;i++) item.raw_bytes[11+i] = oref[63-i*8 -: 8];
    item.msg_type=8'h44; item.stock_locate=sl; item.order_ref=oref;
    sb.exp_q.push_back(item);
    start_item(item); finish_item(item);
  endtask

  task send_cancel_order(logic [15:0] sl, logic [63:0] oref, logic [31:0] cs);
    itch_seq_item item;
    item = itch_seq_item::type_id::create("can");
    item.raw_bytes = new[23];
    item.raw_bytes[0] = 8'h58;
    item.raw_bytes[1] = sl[15:8]; item.raw_bytes[2] = sl[7:0];
    item.raw_bytes[3] = 8'h00;   item.raw_bytes[4] = 8'h01;
    foreach (item.raw_bytes[i]) if (i>=5 && i<=10) item.raw_bytes[i] = 8'h00;
    for (int i=0;i<8;i++) item.raw_bytes[11+i] = oref[63-i*8 -: 8];
    for (int i=0;i<4;i++) item.raw_bytes[19+i] = cs[31-i*8 -: 8];
    item.msg_type=8'h58; item.stock_locate=sl; item.order_ref=oref;
    item.cancelled_shares=cs;
    sb.exp_q.push_back(item);
    start_item(item); finish_item(item);
  endtask

  task send_trade(logic [15:0] sl, logic [63:0] oref, logic side,
                  logic [31:0] shares, logic [63:0] sym,
                  logic [31:0] price, logic [63:0] mn);
    itch_seq_item item;
    item = itch_seq_item::type_id::create("trd");
    item.raw_bytes = new[48];
    item.raw_bytes[0] = 8'h50;
    item.raw_bytes[1] = sl[15:8]; item.raw_bytes[2] = sl[7:0];
    item.raw_bytes[3] = 8'h00;   item.raw_bytes[4] = 8'h01;
    foreach (item.raw_bytes[i]) if (i>=5 && i<=10) item.raw_bytes[i] = 8'h00;
    for (int i=0;i<8;i++) item.raw_bytes[11+i] = oref[63-i*8 -: 8];
    item.raw_bytes[19] = side ? 8'h42 : 8'h53;
    for (int i=0;i<4;i++) item.raw_bytes[20+i] = shares[31-i*8 -: 8];
    for (int i=0;i<8;i++) item.raw_bytes[24+i] = sym[63-i*8 -: 8];
    for (int i=0;i<4;i++) item.raw_bytes[32+i] = price[31-i*8 -: 8];
    foreach (item.raw_bytes[i]) if (i>=36 && i<=39) item.raw_bytes[i] = 8'h00;
    for (int i=0;i<8;i++) item.raw_bytes[40+i] = mn[63-i*8 -: 8];
    item.msg_type=8'h50; item.stock_locate=sl; item.order_ref=oref;
    item.side=side; item.shares=shares; item.stock_symbol=sym;
    item.price=price; item.match_number=mn;
    sb.exp_q.push_back(item);
    start_item(item); finish_item(item);
  endtask

endclass
