`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/23 9:07:05
// Design Name: 
// Module Name: csr_reg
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

module FIFO_FreeList (
    input clk,
    input rst,
    input enq_valid,
    input [6:0] enq_bits,
    input deq_ready,
    output deq_valid,
    output [6:0] deq_bits,
    input flush
);

reg [6:0] q_0, q_1, q_2, q_3, q_4, q_5, q_6, q_7, q_8, q_9, q_10, q_11;
reg eptyn;
reg [11:0] hptr, tptr;

wire [11:0] hptrNxt = (deq_ready & eptyn) ? {hptr[10:0], hptr[11]} : hptr;
wire [11:0] tptrNxt = enq_valid ? {tptr[10:0], tptr[11]} : tptr;

always @(posedge clk ) begin
    if (rst) begin
        q_0 <= 7'h20;
        q_1 <= 7'h21;
        q_2 <= 7'h22;
        q_3 <= 7'h23;
        q_4 <= 7'h24;
        q_5 <= 7'h25;
        q_6 <= 7'h26;
        q_7 <= 7'h27;
        q_8 <= 7'h28;
        q_9 <= 7'h29;
        q_10 <= 7'h2A;
        q_11 <= 7'h2B;
        hptr <= 12'b1;
        tptr <= 12'b1;
        eptyn <= 1'b1;
    end else begin
        if(tptr[0] & enq_valid)
            q_0 <= enq_bits;
        if(tptr[1] & enq_valid)
            q_1 <= enq_bits;
        if(tptr[2] & enq_valid)
            q_2 <= enq_bits;
        if(tptr[3] & enq_valid)
            q_3 <= enq_bits;
        if(tptr[4] & enq_valid)
            q_4 <= enq_bits;
        if(tptr[5] & enq_valid)
            q_5 <= enq_bits;
        if(tptr[6] & enq_valid) 
            q_6 <= enq_bits;
        if(tptr[7] & enq_valid)
            q_7 <= enq_bits;
        if(tptr[8] & enq_valid)
            q_8 <= enq_bits;
        if(tptr[9] & enq_valid)
            q_9 <= enq_bits;
        if(tptr[10] & enq_valid)
            q_10 <= enq_bits;
        if(tptr[11] & enq_valid)
            q_11 <= enq_bits;
        eptyn <= flush | (deq_ready ? (hptrNxt & tptrNxt) == 12'h0 : enq_valid | eptyn  );
        if (flush)
            hptr <= tptrNxt;
        else if (deq_ready & eptyn)
            hptr <= {hptr[10:0], hptr[11]};
        if (enq_valid)
            tptr <= {tptr[10:0], tptr[11]};
    end
end


    assign deq_valid = eptyn;
    assign deq_bits = {7{hptr[0]}} & q_0 |
                      {7{hptr[1]}} & q_1 |
                      {7{hptr[2]}} & q_2 |
                      {7{hptr[3]}} & q_3 |
                      {7{hptr[4]}} & q_4 |
                      {7{hptr[5]}} & q_5 |
                      {7{hptr[6]}} & q_6 |
                      {7{hptr[7]}} & q_7 |
                      {7{hptr[8]}} & q_8 |
                      {7{hptr[9]}} & q_9 |
                      {7{hptr[10]}} & q_10 |
                      {7{hptr[11]}} & q_11;
    
endmodule

