class itch_monitor extends uvm_monitor;
  `uvm_component_utils(itch_monitor)

  virtual itch_if vif;
  uvm_analysis_port #(itch_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db #(virtual itch_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "itch_monitor: no virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    itch_seq_item item;
    forever begin
      @(vif.monitor_cb);
      if (vif.monitor_cb.out_valid) begin
        item                  = itch_seq_item::type_id::create("mon_item");
        item.msg_type         = vif.monitor_cb.decoded.msg_type;
        item.order_ref        = vif.monitor_cb.decoded.order_ref;
        item.stock_symbol     = vif.monitor_cb.decoded.stock_symbol;
        item.price            = vif.monitor_cb.decoded.price;
        item.shares           = vif.monitor_cb.decoded.shares;
        item.side             = vif.monitor_cb.decoded.side;
        item.stock_locate     = vif.monitor_cb.decoded.stock_locate;
        item.cancelled_shares = vif.monitor_cb.decoded.cancelled_shares;
        item.match_number     = vif.monitor_cb.decoded.match_number;
        ap.write(item);
      end
    end
  endtask

endclass
