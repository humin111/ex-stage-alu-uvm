typedef uvm_sequencer #(alu_transaction) alu_sequencer;

// Random mix of all opcodes
class alu_rand_seq extends uvm_sequence #(alu_transaction);
  `uvm_object_utils(alu_rand_seq)
  int unsigned num_transactions = 200;

  function new(string name = "alu_rand_seq");
    super.new(name);
  endfunction

  task body();
    repeat(num_transactions) begin
      alu_transaction tr = alu_transaction::type_id::create("tr");
      start_item(tr);
      if (!tr.randomize()) `uvm_fatal("RAND", "Randomization failed")
      finish_item(tr);
    end
  endtask
endclass

// Targets overflow/underflow boundaries for ADD and SUB
class alu_overflow_seq extends uvm_sequence #(alu_transaction);
  `uvm_object_utils(alu_overflow_seq)

  function new(string name = "alu_overflow_seq");
    super.new(name);
  endfunction

  task body();
    alu_transaction tr;
    // ADD overflow: MAX_INT + 1
    tr = alu_transaction::type_id::create("tr");
    start_item(tr);
    if (!tr.randomize() with { op == ALU_ADD; a == 32'h7FFF_FFFF; b == 32'd1; })
      `uvm_fatal("RAND", "Randomization failed")
    finish_item(tr);

    // SUB underflow: MIN_INT - 1
    tr = alu_transaction::type_id::create("tr");
    start_item(tr);
    if (!tr.randomize() with { op == ALU_SUB; a == 32'h8000_0000; b == 32'd1; })
      `uvm_fatal("RAND", "Randomization failed")
    finish_item(tr);

    // Zero result
    tr = alu_transaction::type_id::create("tr");
    start_item(tr);
    if (!tr.randomize() with { op == ALU_SUB; a == b; })
      `uvm_fatal("RAND", "Randomization failed")
    finish_item(tr);
  endtask
endclass

// Full opcode sweep with random operands
class alu_opcode_sweep_seq extends uvm_sequence #(alu_transaction);
  `uvm_object_utils(alu_opcode_sweep_seq)

  function new(string name = "alu_opcode_sweep_seq");
    super.new(name);
  endfunction

  task body();
    foreach (alu_op_e[op]) begin
      repeat(20) begin
        alu_transaction tr = alu_transaction::type_id::create("tr");
        start_item(tr);
        if (!tr.randomize() with { op == local::op; })
          `uvm_fatal("RAND", "Randomization failed")
        finish_item(tr);
      end
    end
  endtask
endclass
