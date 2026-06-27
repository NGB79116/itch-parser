class itch_seq_item extends uvm_sequence_item;
  `uvm_object_utils(itch_seq_item)

  logic [7:0]  raw_bytes [];
  logic [7:0]  msg_type;
  logic [63:0] order_ref;
  logic [63:0] stock_symbol;
  logic [31:0] price;
  logic [31:0] shares;
  logic        side;
  logic [15:0] stock_locate;
  logic [31:0] cancelled_shares;
  logic [63:0] match_number;

  function new(string name = "itch_seq_item");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("msg_type=0x%0h order_ref=0x%016h price=%0d shares=%0d side=%0s",
      msg_type, order_ref, price, shares, side ? "BUY" : "SELL");
  endfunction

endclass
