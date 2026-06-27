import itch_pkg::*;

module itch_parser_top (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       in_valid,
  input  logic [7:0] byte_in,
  output logic           out_valid,
  output itch_decoded_t  decoded
);

  parser_state_t state;
  logic [7:0]  msg_type_reg;
  logic [7:0]  payload [0:47];
  logic [5:0]  byte_cnt;
  logic [5:0]  msg_len;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state        <= ST_IDLE;
      byte_cnt     <= '0;
      msg_len      <= '0;
      msg_type_reg <= '0;
      out_valid    <= 1'b0;
    end else begin
      out_valid <= 1'b0;

      case (state)

        ST_IDLE: begin
          if (in_valid) begin
            msg_type_reg  <= byte_in;
            payload[0]    <= byte_in;
            byte_cnt      <= 6'd1;
            case (byte_in)
              MSG_ADD_ORDER:    begin msg_len <= ADD_ORDER_LEN;    state <= ST_PAYLOAD; end
              MSG_DELETE_ORDER: begin msg_len <= DELETE_ORDER_LEN; state <= ST_PAYLOAD; end
              MSG_CANCEL_ORDER: begin msg_len <= CANCEL_ORDER_LEN; state <= ST_PAYLOAD; end
              MSG_TRADE:        begin msg_len <= TRADE_LEN;        state <= ST_PAYLOAD; end
              default:          begin state <= ST_IDLE; end
            endcase
          end
        end

        ST_PAYLOAD: begin
          if (in_valid) begin
            payload[byte_cnt] <= byte_in;
            byte_cnt          <= byte_cnt + 1;
            if (byte_cnt == msg_len - 1) begin
              state <= ST_OUTPUT;
            end
          end
        end

        ST_OUTPUT: begin
          out_valid <= 1'b1;
          state     <= ST_IDLE;
          byte_cnt  <= '0;
        end

      endcase
    end
  end

  always_comb begin
    decoded                  = '0;
    decoded.msg_type         = msg_type_reg;
    decoded.stock_locate     = {payload[1], payload[2]};

    case (msg_type_reg)

      MSG_ADD_ORDER: begin
        decoded.order_ref    = {payload[11],payload[12],payload[13],payload[14],
                                payload[15],payload[16],payload[17],payload[18]};
        decoded.side         = (payload[19] == 8'h42);
        decoded.shares       = {payload[20],payload[21],payload[22],payload[23]};
        decoded.stock_symbol = {payload[24],payload[25],payload[26],payload[27],
                                payload[28],payload[29],payload[30],payload[31]};
        decoded.price        = {payload[32],payload[33],payload[34],payload[35]};
      end

      MSG_DELETE_ORDER: begin
        decoded.order_ref = {payload[11],payload[12],payload[13],payload[14],
                             payload[15],payload[16],payload[17],payload[18]};
      end

      MSG_CANCEL_ORDER: begin
        decoded.order_ref        = {payload[11],payload[12],payload[13],payload[14],
                                    payload[15],payload[16],payload[17],payload[18]};
        decoded.cancelled_shares = {payload[19],payload[20],payload[21],payload[22]};
      end

      MSG_TRADE: begin
        decoded.order_ref    = {payload[11],payload[12],payload[13],payload[14],
                                payload[15],payload[16],payload[17],payload[18]};
        decoded.side         = (payload[19] == 8'h42);
        decoded.shares       = {payload[20],payload[21],payload[22],payload[23]};
        decoded.stock_symbol = {payload[24],payload[25],payload[26],payload[27],
                                payload[28],payload[29],payload[30],payload[31]};
        decoded.price        = {payload[32],payload[33],payload[34],payload[35]};
        decoded.match_number = {payload[40],payload[41],payload[42],payload[43],
                                payload[44],payload[45],payload[46],payload[47]};
      end

      default: ;
    endcase
  end

endmodule
