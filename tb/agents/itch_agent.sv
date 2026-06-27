class itch_agent extends uvm_agent;
  `uvm_component_utils(itch_agent)

  itch_sequencer sequencer;
  itch_driver    driver;
  itch_monitor   monitor;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sequencer = itch_sequencer::type_id::create("sequencer", this);
    driver    = itch_driver::type_id::create("driver",    this);
    monitor   = itch_monitor::type_id::create("monitor",  this);
  endfunction

  function void connect_phase(uvm_phase phase);
    driver.seq_item_port.connect(sequencer.seq_item_export);
  endfunction

endclass
