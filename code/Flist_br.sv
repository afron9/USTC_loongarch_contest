`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/12 10:18:51
// Design Name: 
// Module Name: Flist_br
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


module Flist_br(
    input logic clock,
    input logic reset,
    input logic io_enq_valid,
    input logic [8:0] io_enq_bits,
    output logic alldeqvalid,
    input logic io_deq_0_ready,
    output logic [8:0] io_deq_0_bits,
    input logic io_deq_1_ready,
    output logic [8:0] io_deq_1_bits,
    input logic io_deq_2_ready,
    output logic [8:0] io_deq_2_bits,
    input logic flush

    );

    logic fifo_2_enq_valid;
    logic fifo_2_deq_ready;
    logic fifo_2_deq_valid;
    logic [8:0] fifo_2_deq_bits;

    logic fifo_1_enq_valid;
    logic fifo_1_deq_ready;
    logic fifo_1_deq_valid;
    logic [8:0] fifo_1_deq_bits;

    logic fifo_enq_valid;
    logic fifo_deq_ready;
    logic fifo_deq_valid;
    logic [8:0] fifo_deq_bits;
    logic [2:0] enqPtr_0;
    assign alldeqvalid = fifo_deq_valid & fifo_1_deq_valid & fifo_2_deq_valid;

    logic [2:0] deqPtr_0;
    logic [2:0] deqPtr_1;
    logic [2:0] deqPtr_2;

    logic [8:0] deq_0_bits_0;
    logic [8:0] deq_0_bits_1;
    logic [8:0] deq_0_bits_2;
    logic [8:0] deq_1_bits_0;
    logic [8:0] deq_1_bits_1;
    logic [8:0] deq_1_bits_2;
    logic [8:0] deq_2_bits_0;
    logic [8:0] deq_2_bits_1;
    logic [8:0] deq_2_bits_2;

    assign deq_0_bits_0 = deqPtr_0[0] ? fifo_deq_bits : 8'h0;
    assign deq_0_bits_1 = deqPtr_0[1] ? fifo_1_deq_bits : 8'h0;
    assign deq_0_bits_2 = deqPtr_0[2] ? fifo_2_deq_bits : 8'h0;

    assign deq_1_bits_0 = deqPtr_1[0] ? fifo_deq_bits : 8'h0;
    assign deq_1_bits_1 = deqPtr_1[1] ? fifo_1_deq_bits : 8'h0;
    assign deq_1_bits_2 = deqPtr_1[2] ? fifo_2_deq_bits : 8'h0;

    assign deq_2_bits_0 = deqPtr_2[0] ? fifo_deq_bits : 8'h0;
    assign deq_2_bits_1 = deqPtr_2[1] ? fifo_1_deq_bits : 8'h0;
    assign deq_2_bits_2 = deqPtr_2[2] ? fifo_2_deq_bits : 8'h0;

    logic [2:0] casez_tmp;
    always @ (*) begin
      casez(io_enq_valid)
        1'b0: casez_tmp = enqPtr_0;
        1'b1: casez_tmp = {enqPtr_0[1:0], enqPtr_0[2]};
        default: casez_tmp = enqPtr_0; // Default case to avoid latches
      endcase
    end

    logic [1:0] counter_temp;
    assign counter_temp = io_deq_1_ready & alldeqvalid ? 2'h2 : {1'h0, io_deq_0_ready & alldeqvalid};
    logic [1:0] counter;
    assign counter = io_deq_2_ready & alldeqvalid ? 2'h3 : counter_temp;
    logic [2:0] casez_tmp_0;
    always @ (*) begin
      casez(counter)
        2'b00: casez_tmp_0 = deqPtr_0;
        2'b01: casez_tmp_0 = {deqPtr_0[1:0], deqPtr_0[2]};
        2'b10: casez_tmp_0 = {deqPtr_0[0], deqPtr_0[2:1]};
        default: casez_tmp_0 = deqPtr_0; // Default case to avoid latches
      endcase
    end
    logic [2:0] casez_tmp_1;
    always @ (*) begin
      casez(counter)
        2'b00: casez_tmp_1 = deqPtr_1;
        2'b01: casez_tmp_1 = {deqPtr_1[1:0], deqPtr_1[2]};
        2'b10: casez_tmp_1 = {deqPtr_1[0], deqPtr_1[2:1]};
        default: casez_tmp_1 = deqPtr_1; // Default case to avoid latches
      endcase
    end
    logic [2:0] casez_tmp_2;
    always @ (*) begin
      casez(counter)
        2'b00: casez_tmp_2 = deqPtr_2;
        2'b01: casez_tmp_2 = {deqPtr_2[1:0], deqPtr_2[2]};
        2'b10: casez_tmp_2 = {deqPtr_2[0], deqPtr_2[2:1]};
        default: casez_tmp_2 = deqPtr_2;
      endcase
    end
    always @ (posedge clock) begin
      if (reset) begin
        enqPtr_0 <= 3'h1;
        deqPtr_0 <= 3'h1;
        deqPtr_1 <= 3'h2;
        deqPtr_2 <= 3'h4;
      end 
      else if(flush) begin
        enqPtr_0 <= 3'h1;
        deqPtr_0 <= 3'h1;
        deqPtr_1 <= 3'h2;
        deqPtr_2 <= 3'h4;
      end    
      else begin
        enqPtr_0 <= casez_tmp;
       if(alldeqvalid)  begin
        deqPtr_0 <= casez_tmp_0;
        deqPtr_1 <= casez_tmp_1;
        deqPtr_2 <= casez_tmp_2;
       end
      end
    end

    assign fifo_enq_valid = io_enq_valid & enqPtr_0[0];
    assign fifo_deq_ready = (io_deq_0_ready & deqPtr_0[0] | 
                            io_deq_1_ready & deqPtr_1[0] |
                            io_deq_2_ready & deqPtr_2[0]) & alldeqvalid;


    IQ_FIFO_br # (
      .FIRST(1),
      .SECOND(2),
      .THIRD(4)
    ) 
    IQ_FIFO_br_0 (
    .clock(clock),
    .reset(reset),
    .io_enq_valid(fifo_enq_valid),
    .io_enq_bits(io_enq_bits),
    .io_deq_ready(fifo_deq_ready),
    .io_deq_valid(fifo_deq_valid),
    .io_deq_bits(fifo_deq_bits),
    .flush(flush)
  );
    assign fifo_1_enq_valid = io_enq_valid & enqPtr_0[1];
    assign fifo_1_deq_ready = (io_deq_0_ready & deqPtr_0[1] | 
                              io_deq_1_ready & deqPtr_1[1] |
                              io_deq_2_ready & deqPtr_2[1]) & alldeqvalid;
  IQ_FIFO_br #(
    .FIRST(8),
    .SECOND(16),
    .THIRD(32)
  ) IQ_FIFO_br_1 (
    .clock(clock),
    .reset(reset),
    .io_enq_valid(fifo_1_enq_valid),
    .io_enq_bits(io_enq_bits),
    .io_deq_ready(fifo_1_deq_ready),
    .io_deq_valid(fifo_1_deq_valid),
    .io_deq_bits(fifo_1_deq_bits),
    .flush(flush)
  );
  assign fifo_2_enq_valid = io_enq_valid & enqPtr_0[2];
  assign fifo_2_deq_ready = (io_deq_0_ready & deqPtr_0[2] | 
                            io_deq_1_ready & deqPtr_1[2] |
                            io_deq_2_ready & deqPtr_2[2]) & alldeqvalid;


  IQ_FIFO_br #(
    .FIRST(64),
    .SECOND(128),
    .THIRD(256)
  ) IQ_FIFO_br_2 (
    .clock(clock),
    .reset(reset),
    .io_enq_valid(fifo_2_enq_valid),
    .io_enq_bits(io_enq_bits),
    .io_deq_ready(fifo_2_deq_ready),
    .io_deq_valid(fifo_2_deq_valid),
    .io_deq_bits(fifo_2_deq_bits),
    .flush(flush)
  );

  assign io_deq_0_bits = deq_0_bits_0 | deq_0_bits_1 | deq_0_bits_2;
  assign io_deq_1_bits = deq_1_bits_0 | deq_1_bits_1 | deq_1_bits_2;
  assign io_deq_2_bits = deq_2_bits_0 | deq_2_bits_1 | deq_2_bits_2;
endmodule
