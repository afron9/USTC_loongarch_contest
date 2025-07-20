`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/10 17:37:30
// Design Name: 
// Module Name: IQ_FIFO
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


module IQ_FIFO(
    input logic clock,
    input logic reset,
    input logic flush,
    input logic io_enq_valid,
    input logic [4:0] io_enq_bits,
    input logic io_deq_ready,    //request for dequeue
    output logic io_deq_valid,
    output logic [4:0] io_deq_bits

    );

    logic [4:0] q_0;
    logic [4:0] q_1;
    logic [4:0] q_2;
    logic [4:0] q_3;
    logic [4:0] q_4;
    logic eptyn;
    logic [4:0] hptr;
    logic [4:0] tptr;
    logic [4:0] deq_bits_0;
    logic [4:0] deq_bits_1;
    logic [4:0] deq_bits_2;
    logic [4:0] deq_bits_3;
    logic [4:0] deq_bits_4;
    logic hptrNxt_en;
    logic [4:0] hptrNxt;
    logic [4:0] tptrNxt;

    assign deq_bits_0 = hptr[0] ? q_0 : 5'h0;
    assign deq_bits_1 = hptr[1] ? q_1 : 5'h0;
    assign deq_bits_2 = hptr[2] ? q_2 : 5'h0;
    assign deq_bits_3 = hptr[3] ? q_3 : 5'h0;
    assign deq_bits_4 = hptr[4] ? q_4 : 5'h0;
    assign hptrNxt_en = io_deq_ready & eptyn;
    assign hptrNxt = hptrNxt_en ? {hptr[3:0], hptr[4]} : hptr;
    assign tptrNxt = io_enq_valid ? {tptr[3:0], tptr[4]} : tptr;

    always @(posedge clock) begin
        if(reset | flush) begin
            q_0 <= 5'h1;
            q_1 <= 5'h2;
            q_2 <= 5'h4;
            q_3 <= 5'h8;
            q_4 <= 5'h10;
            eptyn <= 1'b1;
            hptr <= 5'h1;
            tptr <= 5'h1;
        end else begin
            if (tptr[0] & io_enq_valid)
                q_0 <= io_enq_bits;
            if (tptr[1] & io_enq_valid)
                q_1 <= io_enq_bits;
            if (tptr[2] & io_enq_valid)
                q_2 <= io_enq_bits;
            if (tptr[3] & io_enq_valid)
                q_3 <= io_enq_bits;
            if (tptr[4] & io_enq_valid)
                q_4 <= io_enq_bits;

            if (io_deq_ready)
                eptyn <= (hptrNxt & tptrNxt) == 5'h0;
            else
                eptyn <= io_enq_valid | eptyn;

            if (hptrNxt_en)
                hptr <= hptrNxt;

            if (io_enq_valid)
                tptr <= tptrNxt;
        end
    end

    assign io_deq_valid = eptyn;
    assign io_deq_bits = deq_bits_0 | deq_bits_1 |
                         deq_bits_2 | deq_bits_3 | deq_bits_4;


endmodule
