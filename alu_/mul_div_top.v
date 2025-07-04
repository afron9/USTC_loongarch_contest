`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/02 10:45:12
// Design Name: 
// Module Name: mul_div_top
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


module mul_div_top(
    input clk,
    input rst,
    input [31:0] src1,
    input [31:0] src2,
    input [13:0] op, //
    input [31:0] imm,
    input [4:0] func,
    output reg [31:0] result,

    //与csr_reg交互
    input [31:0] rd_data,
    output [31:0] wr_data,
    output [13:0] rd_addr,
    output [13:0] wr_addr,
    output csr_wr_en,

    output ready,
    output busy
    );

  div  div_inst (
    .clock(clk),
    .reset(rst),
    .src1(src1),
    .src2(src2),
    .op(op_div),
    .res(res_div),
    .busy(busy),
    .ready(ready)
  );

  mul  mul_inst (
    .clk(clk),
    .rstn(~rst),
    .src1(src1),
    .src2(src2),
    .sign(sign),
    .h_l(h_l),
    .res(res_mul)
  );

    wire [2:0] op_div;
    wire sign;
    wire h_l;
    wire [31:0] res_div;
    wire [31:0] res_mul;

    wire use_div = op[3] | op[4] | op[5] | op[6];
    wire use_mul = op[0] | op[1] | op[2];
    wire use_csr = op[7] | op[8] | op[9];
    

    assign sign = op[0]|op[1];
    assign h_l = op[1];

    assign op_div = {3{op[3]}}&{3'b100}|
                    {3{op[4]}}&{3'b101}|
                    {3{op[5]}}&{3'b110}|
                    {3{op[6]}}&{3'b111}; 
    

  
endmodule
