`include "uvm_macros.svh"
import uvm_pkg::*;
import itch_pkg::*;
import itch_tb_pkg::*;

module tb_top;

  logic clk;
  initial clk = 0;
  always #5 clk = ~clk;

  itch_if dut_if(.clk(clk));

  itch_parser_top dut (
    .clk      (clk),
    .rst_n    (dut_if.rst_n),
    .in_valid (dut_if.in_valid),
    .byte_in  (dut_if.byte_in),
    .out_valid(dut_if.out_valid),
    .decoded  (dut_if.decoded)
  );

  initial begin
    uvm_config_db #(virtual itch_if)::set(null, "uvm_test_top.*", "vif", dut_if);
  end

  initial begin
    string test_name;
    if (!$value$plusargs("UVM_TESTNAME=%s", test_name))
      test_name = "itch_base_test";
    run_test(test_name);
  end

endmodule
