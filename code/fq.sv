`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/04 08:58:41
// Design Name: 
// Module Name: fq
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

module fq(
    // input signals
    input logic clock,
    input logic reset,
    input logic flush,

    // predecode interface
    input logic enq_valid_0,
    input logic [`Fetch_Queue_Width-1:0] enq_bits_0,
    input logic enq_valid_1,
    input logic [`Fetch_Queue_Width-1:0] enq_bits_1,
    input logic enq_valid_2,
    input logic [`Fetch_Queue_Width-1:0] enq_bits_2,
    input logic enq_valid_3,    
    input logic [`Fetch_Queue_Width-1:0] enq_bits_3,
    output logic enq_ready,

    // rnm & decoder  interface
    output logic io_deq_valid_0,
    output logic io_deq_valid_1,
    output logic io_deq_valid_2,
    output logic io_deq_valid_3,
    output logic [`Fetch_Queue_Width-1:0] deq_bits_0,
    output logic [`Fetch_Queue_Width-1:0] deq_bits_1,
    output logic [`Fetch_Queue_Width-1:0] deq_bits_2,
    output logic [`Fetch_Queue_Width-1:0] deq_bits_3,
    input logic deq_ready_0,
    input logic deq_ready_1,
    input logic deq_ready_2,
    input logic deq_ready_3

    );
    
    logic enq_ready_0;
    logic enq_ready_1;
    logic enq_ready_2;
    logic enq_ready_3;

    logic deq_valid_0;
    logic deq_valid_1;
    logic deq_valid_2;
    logic deq_valid_3;

    assign enq_ready = enq_ready_0 & enq_ready_1 & enq_ready_2 & enq_ready_3;

    assign io_deq_valid_0 = deq_valid_0  & !reset;
    assign io_deq_valid_1 = deq_valid_1  & !reset;
    assign io_deq_valid_2 = deq_valid_2  & !reset;
    assign io_deq_valid_3 = deq_valid_3  & !reset;




    FIFO # (
    .DATA_WIDTH(`Fetch_Queue_Width),
    .DEPTH(8),
    .PREG(0),
    .IQ(0),
    .START_NUM(0)
  )
  FIFO_inst_0 (
    .clock(clock),
    .reset(reset),
    .enq_valid(enq_valid_0),
    .enq_bits(enq_bits_0),
    .enq_ready(enq_ready_0),
    .deq_bits(deq_bits_0),
    .deq_valid(deq_valid_0),
    .deq_ready(deq_ready_0),
    .flush(flush)
  );

  FIFO # (
    .DATA_WIDTH(`Fetch_Queue_Width),
    .DEPTH(8),
    .PREG(0),
    .IQ(0),
    .START_NUM(0)
  )
  FIFO_inst_1 (
    .clock(clock),
    .reset(reset),
    .enq_valid(enq_valid_1),
    .enq_bits(enq_bits_1),
    .enq_ready(enq_ready_1),
    .deq_bits(deq_bits_1),
    .deq_valid(deq_valid_1),
    .deq_ready(deq_ready_1),
    .flush(flush)
  );

  FIFO # (
    .DATA_WIDTH(`Fetch_Queue_Width),
    .DEPTH(8),
    .PREG(0),
    .IQ(0),
    .START_NUM(0)
  )
  FIFO_inst_2 (
    .clock(clock),
    .reset(reset),
    .enq_valid(enq_valid_2),
    .enq_bits(enq_bits_2),
    .enq_ready(enq_ready_2),
    .deq_bits(deq_bits_2),
    .deq_valid(deq_valid_2),
    .deq_ready(deq_ready_2),
    .flush(flush)
  );

  FIFO # (
    .DATA_WIDTH(`Fetch_Queue_Width),
    .DEPTH(8),
    .PREG(0),
    .IQ(0),
    .START_NUM(0)
  )
  FIFO_inst_3 (
    .clock(clock),
    .reset(reset),
    .enq_valid(enq_valid_3),
    .enq_bits(enq_bits_3),
    .enq_ready(enq_ready_3),
    .deq_bits(deq_bits_3),
    .deq_valid(deq_valid_3),
    .deq_ready(deq_ready_3),
    .flush(flush)
  );
endmodule
