`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/02 10:35:59
// Design Name: 
// Module Name: alu_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module alu_top(
    input clk,
    input rst,
    input [31:0] src1,
    input [31:0] src2,
    input [13:0] alu_op,
    output reg [31:0] result
    );

    alu  alu_inst (
    .src1(src1),
    .src2(src2),
    .op(alu_op),
    .res(res)
  );

  wire [31:0] res;
  always @(posedge clk ) begin
    if(rst) begin
      result <= 32'b0;
    end else begin
      result <= res;
    end
  end
endmodule
