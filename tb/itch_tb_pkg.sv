package itch_tb_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import itch_pkg::*;

  `include "itch_seq_item.sv"
  `include "agents/itch_sequencer.sv"
  `include "itch_driver.sv"
  `include "itch_monitor.sv"
  `include "env/itch_scoreboard.sv"
  `include "agents/itch_agent.sv"
  `include "env/itch_env.sv"
  `include "sequences/itch_rand_seq.sv"
  `include "tests/itch_base_test.sv"
  `include "tests/itch_rand_test.sv"

endpackage
