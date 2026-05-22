// Golden ALU reference model: recomputes expected result and all flags,
// then compares against DUT output on every transaction.
class alu_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(alu_scoreboard)

  uvm_analysis_imp #(alu_transaction, alu_scoreboard) analysis_export;

  int pass_count;
  int fail_count;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
  endfunction

  function void write(alu_transaction tr);
    logic [31:0] exp_result;
    logic        exp_zero, exp_carry, exp_overflow, exp_negative;
    logic [32:0] sum;

    exp_carry    = 0;
    exp_overflow = 0;

    unique case (tr.op)
      ALU_ADD: begin
        sum          = {1'b0, tr.a} + {1'b0, tr.b};
        exp_result   = sum[31:0];
        exp_carry    = sum[32];
        exp_overflow = (~tr.a[31] & ~tr.b[31] &  exp_result[31]) |
                       ( tr.a[31] &  tr.b[31] & ~exp_result[31]);
      end
      ALU_SUB: begin
        sum          = {1'b0, tr.a} - {1'b0, tr.b};
        exp_result   = sum[31:0];
        exp_carry    = sum[32];
        exp_overflow = (~tr.a[31] &  tr.b[31] &  exp_result[31]) |
                       ( tr.a[31] & ~tr.b[31] & ~exp_result[31]);
      end
      ALU_MUL: exp_result = tr.a * tr.b;
      ALU_AND: exp_result = tr.a & tr.b;
      ALU_OR:  exp_result = tr.a | tr.b;
      ALU_XOR: exp_result = tr.a ^ tr.b;
      ALU_SLL: exp_result = tr.a << tr.b[4:0];
      ALU_SRL: exp_result = tr.a >> tr.b[4:0];
      ALU_SRA: exp_result = $signed(tr.a) >>> tr.b[4:0];
      ALU_SLT: exp_result = ($signed(tr.a) < $signed(tr.b)) ? 32'd1 : 32'd0;
      default: exp_result = '0;
    endcase

    exp_zero     = (exp_result == 0);
    exp_negative = exp_result[31];

    if (tr.result !== exp_result || tr.zero !== exp_zero ||
        tr.carry !== exp_carry   || tr.overflow !== exp_overflow ||
        tr.negative !== exp_negative) begin
      `uvm_error("SB", $sformatf(
        "MISMATCH op=%s a=0x%08x b=0x%08x | got result=0x%08x z=%0b c=%0b ov=%0b n=%0b | exp result=0x%08x z=%0b c=%0b ov=%0b n=%0b",
        tr.op.name(), tr.a, tr.b,
        tr.result,    tr.zero, tr.carry, tr.overflow, tr.negative,
        exp_result,   exp_zero, exp_carry, exp_overflow, exp_negative))
      fail_count++;
    end else begin
      pass_count++;
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB", $sformatf("Scoreboard: %0d pass, %0d fail", pass_count, fail_count), UVM_NONE)
    if (fail_count > 0) `uvm_error("SB", "TEST FAILED")
  endfunction

endclass
