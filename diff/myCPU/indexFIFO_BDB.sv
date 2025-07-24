`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/05 10:33:14
// Design Name: 
// Module Name: indexFIFO_BDB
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


module indexFIFO_BDB(
    input clk,
    input rst,
    output enq_ready,
    input enq_valid,
    input [1:0] enq_bits_predType,
    input [31:0] enq_bits_offset,
    output [5:0]enqIdx,

    input deq_ready,
    output deq_valid,
    output [1:0] deq_bits_predType,
    output [31:0] deq_bits_offset,
    output deq_bits_jumpEn,
    output deq_bits_predFail,

    input [5:0] ridx_0,
    // input [5:0] ridx_1,
    // input [5:0] ridx_2,
    output [31:0] rdata_0_offset,
    // input [31:0] rdata_1_offset,
    // input [31:0] rdata_2_offset,
    input [5:0] widx_0,
    // input [5:0] widx_1,
    // input [5:0] widx_2,
    input wen_0,
    // input wen_1,
    // input wen_2,
    input [31:0] wdata_0_offset,
    // input [31:0] wdata_1_offset,
    // input [31:0] wdata_2_offset,
    input wdata_0_jumpEn,
    // input wdata_1_jumpEn,
    // input wdata_2_jumpEn,
    input wdata_0_predFail,
    // input wdata_1_predFail,
    // input wdata_2_predFail,
    input flush

    );

    // FIFO implementation here
    reg [1:0] predType_0;
    reg [31:0] offset_0;
    reg jumpEn_0;
    reg predFail_0;

    reg [1:0] predType_1;
    reg [31:0] offset_1;
    reg jumpEn_1;
    reg predFail_1;

    reg [1:0] predType_2;
    reg [31:0] offset_2;
    reg jumpEn_2;
    reg predFail_2;

    reg [1:0] predType_3;
    reg [31:0] offset_3;
    reg jumpEn_3;
    reg predFail_3;

    reg [31:0] predType_4;
    reg [31:0] offset_4;
    reg jumpEn_4;
    reg predFail_4;

    reg [31:0] predType_5;
    reg [31:0] offset_5;
    reg jumpEn_5;
    reg predFail_5;

    reg fulln;
    reg emptyn;
    reg [5:0] hptr;
    reg [5:0] tptr;

    wire enq0 = tptr[0] & enq_valid & (fulln);
    wire enq1 = tptr[1] & enq_valid & (fulln);
    wire enq2 = tptr[2] & enq_valid & (fulln);
    wire enq3 = tptr[3] & enq_valid & (fulln);
    wire enq4 = tptr[4] & enq_valid & (fulln);
    wire enq5 = tptr[5] & enq_valid & (fulln);

    wire [5:0]hptrNext = (deq_ready & emptyn)? {hptr[4:0], hptr[5]} : hptr;
    wire [5:0]tptrNext = (enq_valid & fulln)? {tptr[4:0], tptr[5]} : tptr;

    wire fulln_T = enq_valid ? ((hptrNext&tptrNext) == 6'b0) : deq_ready | fulln;
    wire emptyn_T = deq_ready ? ((hptrNext&tptrNext) == 6'b0) : enq_valid | emptyn;

    always @(posedge clk ) begin
        if(rst)begin
            predType_0 <= 2'b0;
            offset_0 <= 32'b0;
            jumpEn_0 <= 1'b0;
            predFail_0 <= 1'b0;

            predType_1 <= 2'b0;
            offset_1 <= 32'b0;
            jumpEn_1 <= 1'b0;
            predFail_1 <= 1'b0;

            predType_2 <= 2'b0;
            offset_2 <= 32'b0;
            jumpEn_2 <= 1'b0;
            predFail_2 <= 1'b0;

            predType_3 <= 2'b0;
            offset_3 <= 32'b0;
            jumpEn_3 <= 1'b0;
            predFail_3 <= 1'b0;

            predType_4 <= 2'b0;
            offset_4 <= 32'b0;
            jumpEn_4 <= 1'b0;
            predFail_4 <= 1'b0;

            predType_5 <= 2'b0;
            offset_5 <= 32'b0;
            jumpEn_5 <= 1'b0;
            predFail_5 <= 1'b0;

            fulln <= 1'b1; // FIFO is empty
            emptyn <= 1'b0; // FIFO is empty
            hptr <= 6'b1; // Head pointer
            tptr <= 6'b1; // Tail pointer
        end else begin
            if(enq0)
                predType_0 <= enq_bits_predType;
            // if(wen_2 & widx_2[0])begin
                // offset_0 <= wdata_2_offset;
                // jumpEn_0 <= wdata_2_jumpEn;
                // predFail_0 <= wdata_2_predFail;
            // end
            // else if(wen_1 & widx_1[0])begin
                // offset_0 <= wdata_1_offset;
                // jumpEn_0 <= wdata_1_jumpEn;
                // predFail_0 <= wdata_1_predFail;
            // end
            /*else*/ if(wen_0 & widx_0[0])begin
                offset_0 <= wdata_0_offset;
                jumpEn_0 <= wdata_0_jumpEn;
                predFail_0 <= wdata_0_predFail;
            end 
            else if(enq0)
                offset_0 <= enq_bits_offset;
            if(enq1)
                predType_1 <= enq_bits_predType;
            // if(wen_2 & widx_2[1])begin
                // offset_1 <= wdata_2_offset;
                // jumpEn_1 <= wdata_2_jumpEn;
                // predFail_1 <= wdata_2_predFail;
            // end
            // else if(wen_1 & widx_1[1])begin
                // offset_1 <= wdata_1_offset;
                // jumpEn_1 <= wdata_1_jumpEn;
                // predFail_1 <= wdata_1_predFail;
            // end
            /*else*/ if(wen_0 & widx_0[1])begin
                offset_1 <= wdata_0_offset;
                jumpEn_1 <= wdata_0_jumpEn;
                predFail_1 <= wdata_0_predFail;
            end 
            else if(enq1)
                offset_1 <= enq_bits_offset;
            if(enq2)
                predType_2 <= enq_bits_predType;
            // if(wen_2 & widx_2[2])begin
                // offset_2 <= wdata_2_offset;
                // jumpEn_2 <= wdata_2_jumpEn;
                // predFail_2 <= wdata_2_predFail;
            // end
            // else if(wen_1 & widx_1[2])begin
                // offset_2 <= wdata_1_offset;
                // jumpEn_2 <= wdata_1_jumpEn;
                // predFail_2 <= wdata_1_predFail;
            // end
            /*else*/ if(wen_0 & widx_0[2])begin
                offset_2 <= wdata_0_offset;
                jumpEn_2 <= wdata_0_jumpEn;
                predFail_2 <= wdata_0_predFail;
            end 
            else if(enq2)
                offset_2 <= enq_bits_offset;
            if(enq3)
                predType_3 <= enq_bits_predType;
            // if(wen_2 & widx_2[3])begin
                // offset_3 <= wdata_2_offset;
                // jumpEn_3 <= wdata_2_jumpEn;
                // predFail_3 <= wdata_2_predFail;
            // end
            // else if(wen_1 & widx_1[3])begin
                // offset_3 <= wdata_1_offset;
                // jumpEn_3 <= wdata_1_jumpEn;
                // predFail_3 <= wdata_1_predFail;
            // end
            /*else*/ if(wen_0 & widx_0[3])begin
                offset_3 <= wdata_0_offset;
                jumpEn_3 <= wdata_0_jumpEn;
                predFail_3 <= wdata_0_predFail;
            end 
            else if(enq3)
                offset_3 <= enq_bits_offset;
            if(enq4)
                predType_4 <= enq_bits_predType;
            // if(wen_2 & widx_2[4])begin
                // offset_4 <= wdata_2_offset;
                // jumpEn_4 <= wdata_2_jumpEn;
                // predFail_4 <= wdata_2_predFail;
            // end
            // else if(wen_1 & widx_1[4])begin
                // offset_4 <= wdata_1_offset;
                // jumpEn_4 <= wdata_1_jumpEn;
                // predFail_4 <= wdata_1_predFail;
            // end
            /*else*/ if(wen_0 & widx_0[4])begin
                offset_4 <= wdata_0_offset;
                jumpEn_4 <= wdata_0_jumpEn;
                predFail_4 <= wdata_0_predFail;
            end 
            else if(enq4)
                offset_4 <= enq_bits_offset;
            if(enq5)
                predType_5 <= enq_bits_predType;
            // if(wen_2 & widx_2[5])begin
                // offset_5 <= wdata_2_offset;
                // jumpEn_5 <= wdata_2_jumpEn;
                // predFail_5 <= wdata_2_predFail;
            // end
            // else if(wen_1 & widx_1[5])begin
                // offset_5 <= wdata_1_offset;
                // jumpEn_5 <= wdata_1_jumpEn;
                // predFail_5 <= wdata_1_predFail;
            // end
            /*else*/ if(wen_0 & widx_0[5])begin
                offset_5 <= wdata_0_offset;
                jumpEn_5 <= wdata_0_jumpEn;
                predFail_5 <= wdata_0_predFail;
            end 
            else if(enq5)
                offset_5 <= enq_bits_offset;
            fulln <= flush | fulln_T;
            emptyn <= ~flush & emptyn_T;
            if(deq_ready & emptyn)
                hptr <= {hptr[4:0], hptr[5]};
            if(flush)
                tptr <= hptrNext;
            else if(enq_valid & fulln)
                tptr <= {tptr[4:0], tptr[5]};
        end
    end
    assign enq_ready = fulln;
    assign enqIdx = tptr;
    assign deq_valid = emptyn;
    assign deq_bits_predType = {2{hptr[0]}}& predType_0 | 
                                {2{hptr[1]}}& predType_1 |
                                {2{hptr[2]}}& predType_2 |
                                {2{hptr[3]}}& predType_3 |
                                {2{hptr[4]}}& predType_4 |
                                {2{hptr[5]}}& predType_5;
    assign deq_bits_offset = {32{hptr[0]}}& offset_0 |
                             {32{hptr[1]}}& offset_1 |
                             {32{hptr[2]}}& offset_2 |
                             {32{hptr[3]}}& offset_3 |
                             {32{hptr[4]}}& offset_4 |
                             {32{hptr[5]}}& offset_5;
    assign deq_bits_jumpEn = {1{hptr[0]}}& jumpEn_0 |
                             {1{hptr[1]}}& jumpEn_1 |
                             {1{hptr[2]}}& jumpEn_2 |
                             {1{hptr[3]}}& jumpEn_3 |
                             {1{hptr[4]}}& jumpEn_4 |
                             {1{hptr[5]}}& jumpEn_5;
    assign deq_bits_predFail = {1{hptr[0]}}& predFail_0 |
                                {1{hptr[1]}}& predFail_1 |
                                {1{hptr[2]}}& predFail_2 |
                                {1{hptr[3]}}& predFail_3 |
                                {1{hptr[4]}}& predFail_4 |
                                {1{hptr[5]}}& predFail_5;
    assign rdata_0_offset = {32{ridx_0[0]}} & offset_0 |
                            {32{ridx_0[1]}} & offset_1 |
                            {32{ridx_0[2]}} & offset_2 |
                            {32{ridx_0[3]}} & offset_3 |
                            {32{ridx_0[4]}} & offset_4 |
                            {32{ridx_0[5]}} & offset_5;
    // assign rdata_1_offset = {32{ridx_1[0]}} & offset_0 |
                            // {32{ridx_1[1]}} & offset_1 |
                            // {32{ridx_1[2]}} & offset_2 |
                            // {32{ridx_1[3]}} & offset_3 |
                            // {32{ridx_1[4]}} & offset_4 |
                            // {32{ridx_1[5]}} & offset_5;
    // assign rdata_2_offset = {32{ridx_2[0]}} & offset_0 |
                            // {32{ridx_2[1]}} & offset_1 |
                            // {32{ridx_2[2]}} & offset_2 |
                            // {32{ridx_2[3]}} & offset_3 |
                            // {32{ridx_2[4]}} & offset_4 |
                            // {32{ridx_2[5]}} & offset_5;
    
endmodule
