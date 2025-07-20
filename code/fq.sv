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
    // output logic io_deq_valid_3,
    output logic [`Fetch_Queue_Width-1:0] io_deq_bits_0,
    output logic [`Fetch_Queue_Width-1:0] io_deq_bits_1,
    output logic [`Fetch_Queue_Width-1:0] io_deq_bits_2,

    input logic deq_ready
    // output logic [`Fetch_Queue_Width-1:0] deq_bits_3,
    // input logic deq_ready_0,
    // input logic deq_ready_1,
    // input logic deq_ready_2
    // input logic deq_ready_3

    );

    logic [3:0] deqPtr_0;
    logic [3:0] deqPtr_1;
    logic [3:0] deqPtr_2;

    logic [3:0] casez_tmp;
    logic [3:0] casez_tmp_0;
    logic [3:0] casez_tmp_1;

    logic [`Fetch_Queue_Width-1:0] deq_bits_0;
    logic [`Fetch_Queue_Width-1:0] deq_bits_1;
    logic [`Fetch_Queue_Width-1:0] deq_bits_2;
    logic [`Fetch_Queue_Width-1:0] deq_bits_3;
    
    logic enq_ready_0;
    logic enq_ready_1;
    logic enq_ready_2;
    logic enq_ready_3;

    logic deq_valid_0;
    logic deq_valid_1;
    logic deq_valid_2;
    logic deq_valid_3;

    logic deq_success_0;
    logic deq_success_1;
    logic deq_success_2;

    logic fifo_deq_ready_0;
    logic fifo_deq_ready_1;
    logic fifo_deq_ready_2;
    logic fifo_deq_ready_3;

    logic [1:0] deq_counter;
    logic counter_bit_0;
    logic counter_bit_1;
    assign counter_bit_0 = (~deq_success_2 & ~deq_success_1 & deq_success_0) | 
                           (~deq_success_2 & deq_success_1 & ~deq_success_0) |
                           (deq_success_2 & ~deq_success_1 & ~deq_success_0) |
                           (deq_success_2 & deq_success_1 & deq_success_0);
    assign counter_bit_1 = (deq_success_2 & deq_success_0) |
                            (deq_success_2 & deq_success_1) |
                            (deq_success_1 & deq_success_0);

    assign deq_counter = {counter_bit_1, counter_bit_0};

    assign enq_ready = enq_ready_0 & enq_ready_1 & enq_ready_2 & enq_ready_3;

    assign io_deq_valid_0 = deq_valid_0  & deqPtr_0[0] | deq_valid_1 & deqPtr_0[1] | deq_valid_2 & deqPtr_0[2] | deq_valid_3 & deqPtr_0[3] & ~reset;
    assign io_deq_valid_1 = deq_valid_0  & deqPtr_1[0] | deq_valid_1 & deqPtr_1[1] | deq_valid_2 & deqPtr_1[2] | deq_valid_3 & deqPtr_1[3] & ~reset;
    assign io_deq_valid_2 = deq_valid_0  & deqPtr_2[0] | deq_valid_1 & deqPtr_2[1] | deq_valid_2 & deqPtr_2[2] | deq_valid_3 & deqPtr_2[3] & ~reset;

    assign deq_success_0 = io_deq_valid_0 & deq_ready;
    assign deq_success_1 = io_deq_valid_1 & deq_ready;
    assign deq_success_2 = io_deq_valid_2 & deq_ready;

    assign fifo_deq_ready_0 = deqPtr_0[0] & deq_ready | deqPtr_1[0] & deq_ready | deqPtr_2[0] & deq_ready;
    assign fifo_deq_ready_1 = deqPtr_0[1] & deq_ready | deqPtr_1[1] & deq_ready | deqPtr_2[1] & deq_ready;
    assign fifo_deq_ready_2 = deqPtr_0[2] & deq_ready | deqPtr_1[2] & deq_ready | deqPtr_2[2] & deq_ready;
    assign fifo_deq_ready_3 = deqPtr_0[3] & deq_ready | deqPtr_1[3] & deq_ready | deqPtr_2[3] & deq_ready;

    assign io_deq_bits_0 = deqPtr_0[0] ? deq_bits_0 :
                          deqPtr_0[1] ? deq_bits_1 :
                          deqPtr_0[2] ? deq_bits_2 :
                          deqPtr_0[3] ? deq_bits_3 : `Fetch_Queue_Width'b0;
    assign io_deq_bits_1 = deqPtr_1[0] ? deq_bits_0 :
                          deqPtr_1[1] ? deq_bits_1 :
                          deqPtr_1[2] ? deq_bits_2 :
                          deqPtr_1[3] ? deq_bits_3 : `Fetch_Queue_Width'b0;
    assign io_deq_bits_2 = deqPtr_2[0] ? deq_bits_0 :
                          deqPtr_2[1] ? deq_bits_1 :
                          deqPtr_2[2] ? deq_bits_2 :
                          deqPtr_2[3] ? deq_bits_3 : `Fetch_Queue_Width'b0;

    always @(*) begin
      casez(deq_counter) 
        2'b00: begin
          casez_tmp = deqPtr_0;
        end
        2'b01: begin
          casez_tmp = {deqPtr_0[2:0],deqPtr_0[3]};
        end
        2'b10: begin
          casez_tmp = {deqPtr_0[1:0],deqPtr_0[3:2]};
        end
        2'b11: begin
          casez_tmp = {deqPtr_0[0],deqPtr_0[3:1]};
        end
        default: begin
          casez_tmp = deqPtr_0;
        end      
      endcase
    end

    always @(*) begin
      casez(deq_counter) 
        2'b00: begin
          casez_tmp_0 = deqPtr_1;
          casez_tmp_1 = deqPtr_2;
        end
        2'b01: begin
          casez_tmp_0 = {deqPtr_1[2:0],deqPtr_1[3]};
          casez_tmp_1 = {deqPtr_2[2:0],deqPtr_2[3]};
        end
        2'b10: begin
          casez_tmp_0 = {deqPtr_1[1:0],deqPtr_1[3:2]};
          casez_tmp_1 = {deqPtr_2[1:0],deqPtr_2[3:2]};
        end
        2'b11: begin
          casez_tmp_0 = {deqPtr_1[0],deqPtr_1[3:1]};
          casez_tmp_1 = {deqPtr_2[0],deqPtr_2[3:1]};
        end
        default: begin
          casez_tmp_0 = deqPtr_1;
          casez_tmp_1 = deqPtr_2;
        end      
      endcase
    end

    always @(posedge  clock)  begin
      if(reset) begin
        deqPtr_0 <= 4'b0001;
        deqPtr_1 <= 4'b0010;
        deqPtr_2 <= 4'b0100;
      end
      else if(flush) begin
        deqPtr_0 <= 4'b0001;
        deqPtr_1 <= 4'b0010;
        deqPtr_2 <= 4'b0100;
      end
      else begin
      deqPtr_0 <= casez_tmp;
      deqPtr_1 <= casez_tmp_0;
      deqPtr_2 <= casez_tmp_1;
      end

    end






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
    .deq_ready(fifo_deq_ready_0),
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
    .deq_ready(fifo_deq_ready_1),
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
    .deq_ready(fifo_deq_ready_2),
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
    .deq_ready(fifo_deq_ready_3),
    .flush(flush)
  );
endmodule
