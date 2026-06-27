class itch_driver extends uvm_driver #(itch_seq_item);
  `uvm_component_utils(itch_driver)

  virtual itch_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual itch_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "itch_driver: no virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    itch_seq_item item;
    vif.driver_cb.rst_n    <= 1'b0;
    vif.driver_cb.in_valid <= 1'b0;
    vif.driver_cb.byte_in  <= 8'h00;
    repeat(5) @(vif.driver_cb);
    vif.driver_cb.rst_n <= 1'b1;
    @(vif.driver_cb);

    forever begin
      seq_item_port.get_next_item(item);
      drive_message(item);
      seq_item_port.item_done();
    end
  endtask

  task drive_message(itch_seq_item item);
    foreach (item.raw_bytes[i]) begin
      @(vif.driver_cb);
      vif.driver_cb.in_valid <= 1'b1;
      vif.driver_cb.byte_in  <= item.raw_bytes[i];
    end
    @(vif.driver_cb);
    vif.driver_cb.in_valid <= 1'b0;
    vif.driver_cb.byte_in  <= 8'h00;
  endtask

endclass
