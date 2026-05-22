// SVA properties for ALU flag consistency
module alu_assertions (
  input logic        clk,
  input logic [31:0] result,
  input logic        zero,
  input logic        negative
);

  // zero flag must be set iff result is zero
  property zero_flag_correct;
    @(posedge clk) (result == 0) |-> zero;
  endproperty

  property zero_flag_not_spurious;
    @(posedge clk) (result != 0) |-> !zero;
  endproperty

  // negative flag must match MSB of result
  property negative_flag_correct;
    @(posedge clk) negative == result[31];
  endproperty

  assert property (zero_flag_correct)
    else $error("SVA FAIL: zero flag not set when result==0");

  assert property (zero_flag_not_spurious)
    else $error("SVA FAIL: zero flag set when result!=0");

  assert property (negative_flag_correct)
    else $error("SVA FAIL: negative flag != result[31]");

endmodule
