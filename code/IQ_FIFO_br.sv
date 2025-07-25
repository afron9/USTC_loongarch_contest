`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/12 10:10:23
// Design Name: 
// Module Name: IQ_FIFO_br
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


module IQ_FIFO_br #(parameter FIRST = 1,
parameter SECOND = 2,
parameter THIRD = 4
)(
    input logic clock,
    input logic reset,
    input logic io_enq_valid,
    input logic [8:0] io_enq_bits,
    input logic io_deq_ready,
    output logic io_deq_valid,
    output logic [8:0] io_deq_bits,
    input logic flush
    );

    logic [8:0] q_0;
    logic [8:0] q_1;
    logic [8:0] q_2;
    logic eptyn;
    logic [2:0] hptr;
    logic [2:0] tptr;
    logic [8:0] deq_bits_0;
    logic [8:0] deq_bits_1;
    logic [8:0] deq_bits_2;
    assign deq_bits_0 = hptr[0] ? q_0 : 9'h0;
    assign deq_bits_1 = hptr[1] ? q_1 : 9'h0;
    assign deq_bits_2 = hptr[2] ? q_2 : 9'h0;

    logic hptrNxt_T;
    assign hptrNxt_T = io_deq_ready & eptyn;
    logic [2:0] hptrNxt_y;
    assign hptrNxt_y = {hptr[1:0], hptr[2]};
    logic [2:0] tptrNxt_y;
    assign tptrNxt_y = {tptr[1:0], tptr[2]};
    logic [2:0] hptrNxt;
    assign hptrNxt = hptrNxt_T ? hptrNxt_y : hptr;
    logic [2:0] tptrNxt;
    assign tptrNxt = io_enq_valid ? tptrNxt_y : tptr;

    always @ (posedge clock) begin
        if (reset) begin
            q_0 <= FIRST;
            q_1 <= SECOND;
            q_2 <= THIRD;
            eptyn <= 1'h1;
            hptr <= 3'h1;
            tptr <= 3'h1;
        end 
        else if (flush) begin
            q_0 <= FIRST;
            q_1 <= SECOND;
            q_2 <= THIRD;
            eptyn <= 1'h1;
            hptr <= 3'h1;
            tptr <= 3'h1;
        end       
        else begin
            if (tptr[0] & io_enq_valid)
                q_0 <= io_enq_bits;
            if (tptr[1] & io_enq_valid)
                q_1 <= io_enq_bits;
            if (tptr[2] & io_enq_valid)
                q_2 <= io_enq_bits;

            if (io_deq_ready)
                eptyn <= (hptrNxt & tptrNxt) == 3'h0;
            else
                eptyn <= io_enq_valid | eptyn;

            if (hptrNxt_T)
                hptr <= hptrNxt_y;
            if (io_enq_valid)
                tptr <= tptrNxt_y;
        end
    end

    assign io_deq_valid = eptyn;
    assign io_deq_bits = deq_bits_0 | deq_bits_1 | deq_bits_2;

endmodule
