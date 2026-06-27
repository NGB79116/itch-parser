class itch_rand_test extends itch_base_test;
  `uvm_component_utils(itch_rand_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    itch_rand_seq seq;
    phase.raise_objection(this);
    seq    = itch_rand_seq::type_id::create("seq");
    seq.sb = env.scoreboard;
    seq.start(env.agent.sequencer);
    if (env.scoreboard.fail_count == 0)
      `uvm_info("TEST", "\n=== TEST PASSED ===", UVM_NONE)
    else
      `uvm_error("TEST", "\n=== TEST FAILED ===")
    phase.drop_objection(this);
  endtask

endclass
