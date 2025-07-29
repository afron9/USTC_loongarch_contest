`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/23 09:05:34
// Design Name: 
// Module Name: freelistpreg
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


`include "defs.vh"
module freelistpreg(
input logic clock,
input logic reset,
input logic io_enq_0_valid,
input logic [`Preg_FL_Width-1:0] io_enq_0_bits,
input logic io_enq_1_valid,
input logic [`Preg_FL_Width-1:0] io_enq_1_bits,

input logic io_deq_0_ready,
output logic io_deq_0_valid,
output logic [`Preg_FL_Width-1:0] io_deq_0_bits,
input logic io_deq_1_ready,
output logic io_deq_1_valid,
output logic [`Preg_FL_Width-1:0] io_deq_1_bits,
input logic io_deq_2_ready,
output logic io_deq_2_valid,
output logic [`Preg_FL_Width-1:0] io_deq_2_bits,
input logic flush


    );

    logic fifo_2_io_enq_valid;
    logic [`Preg_FL_Width-1:0] fifo_2_io_enq_bits;
    logic fifo_2_io_deq_ready;
endmodule
