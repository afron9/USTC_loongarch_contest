`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/10 17:59:29
// Design Name: 
// Module Name: FList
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


module FList(
    input logic clock,
    input logic reset,
    input logic flush,

    input logic io_enq_0_valid,
    input logic [4:0] io_enq_0_bits,

    input logic io_enq_1_valid,
    input logic [4:0] io_enq_1_bits,

    input logic io_enq_2_valid,
    input logic [4:0] io_enq_2_bits,

    output logic alldeqvalid,
    input logic io_deq_0_ready,
    output logic [4:0] io_deq_0_bits,

    input logic io_deq_1_ready,
    output logic [4:0] io_deq_1_bits,

    input logic io_deq_2_ready,
    output logic [4:0] io_deq_2_bits


    );

    // logic fifo_2_io_enq_valid;
    // logic [4:0] fifo_2_io_enq_bits;
    // logic fifo_2_io_deq_ready;
    // logic fifo_2_io_deq_valid;
    // logic [4:0] fifo_2_io_deq_bits;

    // logic fifo_1_io_enq_valid;
    // logic [4:0] fifo_1_io_enq_bits;
    // logic fifo_1_io_deq_ready;
    // logic fifo_1_io_deq_valid;
    // logic [4:0] fifo_1_io_deq_bits;
    
    // logic fifo_0_io_enq_valid;
    // // logic [4:0] fifo_0_io_enq_bits;
    // logic fifo_0_io_deq_ready;
    // logic fifo_0_io_deq_valid;
    // logic [4:0] fifo_0_io_deq_bits;

    // logic [2:0] enqPtr_0;
    // logic [2:0] enqPtr_1;
    // logic [2:0] enqPtr_2;

    // logic [4:0] fifo_0_enq_0_bits;
    // logic [4:0] fifo_0_enq_1_bits;
    // logic [4:0] fifo_0_enq_2_bits;
    // logic [4:0] fifo_1_enq_0_bits;
    // logic [4:0] fifo_1_enq_1_bits;
    // logic [4:0] fifo_1_enq_2_bits;
    // logic [4:0] fifo_2_enq_0_bits;
    // logic [4:0] fifo_2_enq_1_bits;
    // logic [4:0] fifo_2_enq_2_bits;

    // assign fifo_0_enq_0_bits = enqPtr_0[0] ? io_enq_0_bits : 5'h0;
    // assign fifo_0_enq_1_bits = enqPtr_1[0] ? io_enq_1_bits : 5'h0;
    // assign fifo_0_enq_2_bits = enqPtr_2[0] ? io_enq_2_bits : 5'h0;
    // assign fifo_1_enq_0_bits = enqPtr_0[1] ? io_enq_0_bits : 5'h0;
    // assign fifo_1_enq_1_bits = enqPtr_1[1] ? io_enq_1_bits : 5'h0;
    // assign fifo_1_enq_2_bits = enqPtr_2[1] ? io_enq_2_bits : 5'h0;
    // assign fifo_2_enq_0_bits = enqPtr_0[2] ? io_enq_0_bits : 5'h0;
    // assign fifo_2_enq_1_bits = enqPtr_1[2] ? io_enq_1_bits : 5'h0;
    // assign fifo_2_enq_2_bits = enqPtr_2[2] ? io_enq_2_bits : 5'h0;
    logic fifo_0_io_deq_valid, fifo_1_io_deq_valid, fifo_2_io_deq_valid;

    assign alldeqvalid = fifo_0_io_deq_valid & fifo_1_io_deq_valid & fifo_2_io_deq_valid;

    // // dequeue signals
    // logic [2:0] deqPtr_0;
    // logic [2:0] deqPtr_1;
    // logic [2:0] deqPtr_2;
    // logic [4:0] io_deq_0_bits_0;
    // logic [4:0] io_deq_0_bits_1;
    // logic [4:0] io_deq_0_bits_2;
    // logic [4:0] io_deq_1_bits_0;
    // logic [4:0] io_deq_1_bits_1;
    // logic [4:0] io_deq_1_bits_2;
    // logic [4:0] io_deq_2_bits_0;
    // logic [4:0] io_deq_2_bits_1;
    // logic [4:0] io_deq_2_bits_2;

    // logic [1:0] counter_temp;
    // logic [1:0] counter;


    // assign io_deq_0_bits_0 = deqPtr_0[0] ? fifo_0_io_deq_bits : 5'h0;
    // assign io_deq_0_bits_1 = deqPtr_0[1] ? fifo_1_io_deq_bits : 5'h0;
    // assign io_deq_0_bits_2 = deqPtr_0[2] ? fifo_2_io_deq_bits : 5'h0;

    // assign io_deq_1_bits_0 = deqPtr_1[0] ? fifo_0_io_deq_bits : 5'h0;
    // assign io_deq_1_bits_1 = deqPtr_1[1] ? fifo_1_io_deq_bits : 5'h0;
    // assign io_deq_1_bits_2 = deqPtr_1[2] ? fifo_2_io_deq_bits : 5'h0;

    // assign io_deq_2_bits_0 = deqPtr_2[0] ? fifo_0_io_deq_bits : 5'h0;
    // assign io_deq_2_bits_1 = deqPtr_2[1] ? fifo_1_io_deq_bits : 5'h0;
    // assign io_deq_2_bits_2 = deqPtr_2[2] ? fifo_2_io_deq_bits : 5'h0;

    // assign counter_temp = io_enq_1_valid ? 2'h2 : {1'h0, io_enq_0_valid};
    // assign counter = io_enq_2_valid ? 2'h3 : counter_temp;

    // logic [2:0] casez_tmp;
    // always @(*) begin
    //     casez(counter)
    //     2'b00: casez_tmp = enqPtr_0;
    //     2'b01: casez_tmp = {enqPtr_0[1:0], enqPtr_0[2]};
    //     2'b10: casez_tmp = {enqPtr_0[0], enqPtr_0[2:1]};
    //     default : casez_tmp = enqPtr_0;
    //     endcase
    // end

    // reg [2:0] casez_tmp_0;
    // always @(*) begin
    //     casez(counter)
    //     2'b00: casez_tmp_0 = enqPtr_1;
    //     2'b01: casez_tmp_0 = {enqPtr_1[1:0], enqPtr_1[2]};
    //     2'b10: casez_tmp_0 = {enqPtr_1[0], enqPtr_1[2:1]};
    //     default : casez_tmp_0 = enqPtr_1;
    //     endcase
    // end

    // logic [2:0] casez_tmp_1;
    // always @(*) begin
    //     casez(counter)
    //     2'b00: casez_tmp_1 = enqPtr_2;
    //     2'b01: casez_tmp_1 = {enqPtr_2[1:0], enqPtr_2[2]};
    //     2'b10: casez_tmp_1 = {enqPtr_2[0], enqPtr_2[2:1]};
    //     default : casez_tmp_1 = enqPtr_2;
    //     endcase
    // end

    // logic [1:0] counter_temp_1;
    // logic [1:0] counter_1;

    // assign counter_temp_1 = alldeqvalid & io_deq_1_ready ? 2'h2 : {1'h0, alldeqvalid & io_deq_0_ready};
    // assign counter_1 = alldeqvalid & io_deq_2_ready ? 2'h3 : counter_temp_1;

    // logic [2:0] casez_tmp_2;
    // always @(*) begin
    //     casez(counter_1)
    //     2'b00: casez_tmp_2 = deqPtr_0;
    //     2'b01: casez_tmp_2 = {deqPtr_0[1:0], deqPtr_0[2]};
    //     2'b10: casez_tmp_2 = {deqPtr_0[0], deqPtr_0[2:1]};
    //     default : casez_tmp_2 = deqPtr_0;
    //     endcase
    // end

    // logic [2:0] casez_tmp_3;
    // always @(*) begin
    //     casez(counter_1)
    //     2'b00: casez_tmp_3 = deqPtr_1;
    //     2'b01: casez_tmp_3 = {deqPtr_1[1:0], deqPtr_1[2]};
    //     2'b10: casez_tmp_3 = {deqPtr_1[0], deqPtr_1[2:1]};
    //     default : casez_tmp_3 = deqPtr_1;
    //     endcase
    // end

    // logic [2:0] casez_tmp_4;
    // always @(*) begin
    //     casez(counter_1)
    //     2'b00: casez_tmp_4 = deqPtr_2;
    //     2'b01: casez_tmp_4 = {deqPtr_2[1:0], deqPtr_2[2]};
    //     2'b10: casez_tmp_4 = {deqPtr_2[0], deqPtr_2[2:1]};
    //     default : casez_tmp_4 = deqPtr_2;
    //     endcase
    // end

    // always @(posedge clock) begin
    //     if(reset | flush) begin
    //         // enqPtr_0 <= 3'h1;
    //         // enqPtr_1 <= 3'h2;
    //         // enqPtr_2 <= 3'h4;
    //         deqPtr_0 <= 3'h1;
    //         deqPtr_1 <= 3'h2;
    //         deqPtr_2 <= 3'h4;
    //     end
    //     else begin
    //         // enqPtr_0 <= casez_tmp;
    //         // enqPtr_1 <= casez_tmp_0;
    //         // enqPtr_2 <= casez_tmp_1;
    //         if(alldeqvalid) begin
    //             deqPtr_0 <= casez_tmp_2;
    //             deqPtr_1 <= casez_tmp_3;
    //             deqPtr_2 <= casez_tmp_4;
    //         end
    //     end
    // end

    // assign fifo_0_io_enq_valid = io_enq_0_valid & enqPtr_0[0] | 
                                //   io_enq_1_valid & enqPtr_1[0] |
                                //   io_enq_2_valid & enqPtr_2[0];

    // assign fifo_0_io_enq_bits = fifo_0_enq_0_bits | fifo_0_enq_1_bits | fifo_0_enq_2_bits;
    // assign fifo_0_io_deq_ready = (io_deq_0_ready & deqPtr_0[0] |
    //                               io_deq_1_ready & deqPtr_1[0] |
    //                               io_deq_2_ready & deqPtr_2[0]) & alldeqvalid ;

    IQ_FIFO  IQ_FIFO_inst_0 (
    .clock(clock),
    .reset(reset),
    .flush(flush),
    .io_enq_valid(io_enq_0_valid),
    .io_enq_bits(io_enq_0_bits),
    .io_deq_ready(io_deq_0_ready),        //input
    .io_deq_valid(fifo_0_io_deq_valid),        //output
    .io_deq_bits(io_deq_0_bits)
  );

//   assign fifo_1_io_enq_valid =    io_enq_0_valid & enqPtr_0[1] | 
                                //   io_enq_1_valid & enqPtr_1[1] |
                                //   io_enq_2_valid & enqPtr_2[1];

//   assign fifo_1_io_enq_bits = fifo_1_enq_0_bits | fifo_1_enq_1_bits | fifo_1_enq_2_bits;
  // assign fifo_1_io_deq_ready = (io_deq_0_ready & deqPtr_0[1] |
  //                                 io_deq_1_ready & deqPtr_1[1] |
  //                                 io_deq_2_ready & deqPtr_2[1]) & alldeqvalid ;
    IQ_FIFO  IQ_FIFO_inst_1 (
    .clock(clock),
    .reset(reset),
    .flush(flush),
    .io_enq_valid(io_enq_1_valid),
    .io_enq_bits(io_enq_1_bits),
    .io_deq_ready(io_deq_1_ready),        //input
    .io_deq_valid(fifo_1_io_deq_valid),        //output
    .io_deq_bits(io_deq_1_bits)
  );

//   assign fifo_2_io_enq_valid = io_enq_0_valid & enqPtr_0[2] | 
                                //   io_enq_1_valid & enqPtr_1[2] |
                                //   io_enq_2_valid & enqPtr_2[2];
//   assign fifo_2_io_enq_bits = fifo_2_enq_0_bits | fifo_2_enq_1_bits | fifo_2_enq_2_bits;
  // assign fifo_2_io_deq_ready = (io_deq_0_ready & deqPtr_0[2] |
  //                                 io_deq_1_ready & deqPtr_1[2] |
  //                                 io_deq_2_ready & deqPtr_2[2]) & alldeqvalid ;
    IQ_FIFO  IQ_FIFO_inst_2 (
    .clock(clock),
    .reset(reset),
    .flush(flush),
    .io_enq_valid(io_enq_2_valid),
    .io_enq_bits(io_enq_2_bits),
    .io_deq_ready(io_deq_2_ready),        //input
    .io_deq_valid(fifo_2_io_deq_valid),        //output
    .io_deq_bits(io_deq_2_bits)
  );

  // assign io_deq_0_bits = io_deq_0_bits_0 | io_deq_0_bits_1 | io_deq_0_bits_2;
  // assign io_deq_1_bits = io_deq_1_bits_0 | io_deq_1_bits_1 | io_deq_1_bits_2;
  // assign io_deq_2_bits = io_deq_2_bits_0 | io_deq_2_bits_1 | io_deq_2_bits_2;
endmodule
