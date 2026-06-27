package itch_pkg;

  parameter logic [7:0] MSG_ADD_ORDER    = 8'h41;
  parameter logic [7:0] MSG_DELETE_ORDER = 8'h44;
  parameter logic [7:0] MSG_CANCEL_ORDER = 8'h58;
  parameter logic [7:0] MSG_TRADE        = 8'h50;

  parameter int ADD_ORDER_LEN    = 36;
  parameter int DELETE_ORDER_LEN = 19;
  parameter int CANCEL_ORDER_LEN = 23;
  parameter int TRADE_LEN        = 48;

  typedef struct packed {
    logic [7:0]  msg_type;
    logic [63:0] order_ref;
    logic [63:0] stock_symbol;
    logic [31:0] price;
    logic [31:0] shares;
    logic        side;
    logic [15:0] stock_locate;
    logic [31:0] cancelled_shares;
    logic [63:0] match_number;
  } itch_decoded_t;

  typedef enum logic [2:0] {
    ST_IDLE     = 3'd0,
    ST_PAYLOAD  = 3'd1,
    ST_OUTPUT   = 3'd2
  } parser_state_t;

endpackage
