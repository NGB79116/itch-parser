import itch_pkg::*;

interface itch_if (input logic clk);

  logic            rst_n;
  logic            in_valid;
  logic [7:0]      byte_in;
  logic            out_valid;
  itch_decoded_t   decoded;

  clocking driver_cb @(posedge clk);
    default input #1 output #1;
    output rst_n;
    output in_valid;
    output byte_in;
    input  out_valid;
    input  decoded;
  endclocking

  clocking monitor_cb @(posedge clk);
    default input #1;
    input out_valid;
    input decoded;
  endclocking

endinterface
