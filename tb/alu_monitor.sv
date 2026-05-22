class alu_monitor extends uvm_monitor;
  `uvm_component_utils(alu_monitor)

  virtual alu_if vif;
  uvm_analysis_port #(alu_transaction) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db #(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "alu_monitor: virtual interface not found")
  endfunction

  task run_phase(uvm_phase phase);
    forever begin
      alu_transaction tr;
      @(vif.monitor_cb);
      tr          = alu_transaction::type_id::create("tr");
      tr.op       = alu_op_e'(vif.monitor_cb.op);
      tr.a        = vif.monitor_cb.a;
      tr.b        = vif.monitor_cb.b;
      tr.result   = vif.monitor_cb.result;
      tr.zero     = vif.monitor_cb.zero;
      tr.carry    = vif.monitor_cb.carry;
      tr.overflow = vif.monitor_cb.overflow;
      tr.negative = vif.monitor_cb.negative;
      ap.write(tr);
    end
  endtask
endclass
