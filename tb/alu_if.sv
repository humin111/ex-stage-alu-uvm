interface alu_if (input logic clk);
  logic [3:0]  op;
  logic [31:0] a;
  logic [31:0] b;
  logic [31:0] result;
  logic        zero;
  logic        carry;
  logic        overflow;
  logic        negative;

  clocking driver_cb @(posedge clk);
    default output #1;
    output op, a, b;
  endclocking

  clocking monitor_cb @(posedge clk);
    default input #1;
    input op, a, b, result, zero, carry, overflow, negative;
  endclocking
endinterface
