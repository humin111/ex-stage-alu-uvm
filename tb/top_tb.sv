`timescale 1ns/1ps
import uvm_pkg::*;
`include "uvm_macros.svh"
import alu_pkg::*;

module top_tb;

  logic clk;
  initial clk = 0;
  always #5 clk = ~clk;

  alu_if dut_if(.clk(clk));

  alu dut (
    .op      (dut_if.op),
    .a       (dut_if.a),
    .b       (dut_if.b),
    .result  (dut_if.result),
    .zero    (dut_if.zero),
    .carry   (dut_if.carry),
    .overflow(dut_if.overflow),
    .negative(dut_if.negative)
  );

  alu_assertions assertions (
    .clk     (clk),
    .result  (dut_if.result),
    .zero    (dut_if.zero),
    .negative(dut_if.negative)
  );

  initial begin
    uvm_config_db #(virtual alu_if)::set(null, "uvm_test_top.*", "vif", dut_if);
    run_test();
  end

endmodule
