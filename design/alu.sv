// EX-Stage ALU: supports ADD, SUB, MUL, AND, OR, XOR, SLL, SRL, SRA, SLT
module alu (
  input  logic [3:0]  op,
  input  logic [31:0] a,
  input  logic [31:0] b,
  output logic [31:0] result,
  output logic        zero,
  output logic        carry,
  output logic        overflow,
  output logic        negative
);

  localparam ADD = 4'd0, SUB = 4'd1, MUL = 4'd2,
             AND = 4'd3, OR  = 4'd4, XOR = 4'd5,
             SLL = 4'd6, SRL = 4'd7, SRA = 4'd8, SLT = 4'd9;

  logic [32:0] sum;

  always_comb begin
    sum      = '0;
    result   = '0;
    carry    = 0;
    overflow = 0;

    unique case (op)
      ADD: begin
        sum    = {1'b0, a} + {1'b0, b};
        result = sum[31:0];
        carry  = sum[32];
        overflow = (~a[31] & ~b[31] &  result[31]) |
                   ( a[31] &  b[31] & ~result[31]);
      end
      SUB: begin
        sum    = {1'b0, a} - {1'b0, b};
        result = sum[31:0];
        carry  = sum[32];
        overflow = (~a[31] &  b[31] &  result[31]) |
                   ( a[31] & ~b[31] & ~result[31]);
      end
      MUL:    result = a * b;
      AND:    result = a & b;
      OR:     result = a | b;
      XOR:    result = a ^ b;
      SLL:    result = a << b[4:0];
      SRL:    result = a >> b[4:0];
      SRA:    result = $signed(a) >>> b[4:0];
      SLT:    result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
      default: result = '0;
    endcase

    zero     = (result == 0);
    negative = result[31];
  end

endmodule
