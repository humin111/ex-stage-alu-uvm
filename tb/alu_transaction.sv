class alu_transaction extends uvm_sequence_item;
  `uvm_object_utils_begin(alu_transaction)
    `uvm_field_enum(alu_op_e, op, UVM_ALL_ON)
    `uvm_field_int(a,         UVM_ALL_ON)
    `uvm_field_int(b,         UVM_ALL_ON)
    `uvm_field_int(result,    UVM_ALL_ON)
    `uvm_field_int(zero,      UVM_ALL_ON)
    `uvm_field_int(carry,     UVM_ALL_ON)
    `uvm_field_int(overflow,  UVM_ALL_ON)
    `uvm_field_int(negative,  UVM_ALL_ON)
  `uvm_object_utils_end

  rand alu_op_e    op;
  rand logic [31:0] a;
  rand logic [31:0] b;

  // Outputs captured by monitor
  logic [31:0] result;
  logic        zero, carry, overflow, negative;

  // Corner case constraints
  constraint c_corner {
    a dist { 32'd0            :/ 10,
             32'hFFFF_FFFF    :/ 10,
             32'h8000_0000    :/ 10,
             32'h7FFF_FFFF    :/ 10,
             [0:32'hFFFF_FFFF]:/ 60 };
    b dist { 32'd0            :/ 10,
             32'hFFFF_FFFF    :/ 10,
             32'h8000_0000    :/ 10,
             [0:32'hFFFF_FFFF]:/ 70 };
  }

  // Shift amount only uses lower 5 bits; limit b for shift ops
  constraint c_shift {
    (op inside {ALU_SLL, ALU_SRL, ALU_SRA}) -> b[31:5] == 0;
  }

  function new(string name = "alu_transaction");
    super.new(name);
  endfunction
endclass
