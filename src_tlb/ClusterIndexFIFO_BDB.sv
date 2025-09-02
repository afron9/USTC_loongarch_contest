`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/05 15:23:39
// Design Name: 
// Module Name: ClusterIndexFIFO_BDB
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


module ClusterIndexFIFO_BDB(
    input clk,
    input rst,

//  enque 0 signals
    output enq_0_ready,
    input enq_0_valid,
    input [31:0]enq_0_bits_offset,
    input [1:0]enq_0_bits_predType,

// enque 1 signals
    input enq_1_valid,
    input [31:0]enq_1_bits_offset,
    input [1:0]enq_1_bits_predType,

// enque 2 signals
    input enq_2_valid,
    input [31:0]enq_2_bits_offset,
    input [1:0]enq_2_bits_predType,
    output [5:0]enqIdx_0_offset,
    output [5:0]enqIdx_1_offset,
    output [5:0]enqIdx_2_offset,
    output [2:0]enqIdx_0_qidx,
    output [2:0]enqIdx_1_qidx,
    output [2:0]enqIdx_2_qidx,

//  deque signals
    input deq_0_ready,
    output [31:0]deq_0_bits_offset,
    output [1:0]deq_0_bits_predType,
    output deq_0_bits_jumpEn,
    output deq_0_bits_predFail,
    input [5:0]ridx_0_offset,
    // input [5:0]ridx_1_offset,
    // input [5:0]ridx_2_offset,
    input [2:0]ridx_0_qidx,
    // input [2:0]ridx_1_qidx,
    // input [2:0]ridx_2_qidx,
    output [31:0]rdata_0_offset,
    // output [31:0]rdata_1_offset,
    // output [31:0]rdata_2_offset,
    input [5:0]widx_0_offset,
    // output [5:0]widx_1_offset,
    // output [5:0]widx_2_offset,
    input [2:0]widx_0_qidx,

    // output [2:0]widx_1_qidx,
    // output [2:0]widx_2_qidx,
    input wen_0,
    // input wen_1,
    // input wen_2,
    input [31:0]wdata_0_offset,
    // input [31:0]wdata_1_offset,
    // input [31:0]wdata_2_offset,
    input wdata_0_jumpEn,
    // input wdata_1_jumpEn,
    // input wdata_2_jumpEn,
    input wdata_0_predFail,
    // input wdata_1_predFail,
    // input wdata_2_predFail,
    input flush
    );

    reg [2:0] enqPtr_0;
    reg [2:0] enqPtr_1;
    reg [2:0] enqPtr_2;
    reg [2:0] deqPtr_0;

    wire IndexFIFO_0_enq_valid;
    wire IndexFIFO_0_enq_ready;
    wire [31:0] IndexFIFO_0_enq_bits_offset;
    wire [1:0] IndexFIFO_0_enq_bits_predType;
    wire [5:0]IndexFIFO_0_enqIdx;
    wire IndexFIFO_0_deq_ready;
    wire [31:0] IndexFIFO_0_deq_bits_offset;
    wire [1:0] IndexFIFO_0_deq_bits_predType;
    wire IndexFIFO_0_deq_bits_jumpEn;
    wire IndexFIFO_0_deq_bits_predFail;
    wire IndexFIFO_0_deq_valid;

    wire IndexFIFO_0_wen_0;
    // wire IndexFIFO_0_wen_1;
    // wire IndexFIFO_0_wen_2;
    wire [31:0] IndexFIFO_0_rdata_0_offset;
    // wire IndexFIFO_0_rdata_1_offset;
    // wire IndexFIFO_0_rdata_2_offset;

    wire IndexFIFO_1_enq_valid;
    wire IndexFIFO_1_enq_ready;
    wire [31:0] IndexFIFO_1_enq_bits_offset;
    wire [1:0] IndexFIFO_1_enq_bits_predType;
    wire [5:0]IndexFIFO_1_enqIdx;
    wire IndexFIFO_1_deq_ready;
    wire [31:0] IndexFIFO_1_deq_bits_offset;
    wire [1:0] IndexFIFO_1_deq_bits_predType;
    wire IndexFIFO_1_deq_bits_jumpEn;
    wire IndexFIFO_1_deq_bits_predFail;
    wire IndexFIFO_1_deq_valid;
    wire IndexFIFO_1_wen_0;
    // wire IndexFIFO_1_wen_1;
    // wire IndexFIFO_1_wen_2;
    wire [31:0] IndexFIFO_1_rdata_0_offset;
    // wire IndexFIFO_1_rdata_1_offset;
    // wire IndexFIFO_1_rdata_2_offset;

    wire IndexFIFO_2_enq_valid;
    wire IndexFIFO_2_enq_ready;
    wire [31:0] IndexFIFO_2_enq_bits_offset;
    wire [1:0] IndexFIFO_2_enq_bits_predType;
    wire [5:0]IndexFIFO_2_enqIdx;
    wire IndexFIFO_2_deq_ready;
    wire [31:0] IndexFIFO_2_deq_bits_offset;
    wire [1:0] IndexFIFO_2_deq_bits_predType;
    wire IndexFIFO_2_deq_bits_jumpEn;
    wire IndexFIFO_2_deq_bits_predFail;
    wire IndexFIFO_2_deq_valid;
    wire IndexFIFO_2_wen_0;
    // wire IndexFIFO_2_wen_1;
    // wire IndexFIFO_2_wen_2;
    wire [31:0] IndexFIFO_2_rdata_0_offset;
    // wire IndexFIFO_2_rdata_1_offset;
    // wire IndexFIFO_2_rdata_2_offset;

    wire allEnqReady = IndexFIFO_0_enq_ready & IndexFIFO_1_enq_ready & IndexFIFO_2_enq_ready;
    wire [1:0] counter = (enq_2_valid & allEnqReady)?2'h3:(
                        (enq_1_valid & allEnqReady)?2'h2:
                        {1'h0,enq_0_valid&allEnqReady});

    reg [2:0]enqPtr_0_T;

    always @(*) begin
        casez (counter)
            2'b00: 
                enqPtr_0_T = enqPtr_0;
            2'b01:
                enqPtr_0_T = {enqPtr_0[1:0], enqPtr_0[2]};
            2'b10:
                enqPtr_0_T = {enqPtr_0[0], enqPtr_0[2:1]};
            default: enqPtr_0_T = enqPtr_0;
        endcase
    end

    reg [2:0]enqPtr_1_T;
    always @(*) begin
        casez (counter)
            2'b00: 
                enqPtr_1_T = enqPtr_1;
            2'b01:
                enqPtr_1_T = {enqPtr_1[1:0], enqPtr_1[2]};
            2'b10:
                enqPtr_1_T = {enqPtr_1[0], enqPtr_1[2:1]};
            default: enqPtr_1_T = enqPtr_1;
        endcase
    end

    reg [2:0]enqPtr_2_T;
    always @(*) begin
        casez (counter)
            2'b00: 
                enqPtr_2_T = enqPtr_2;
            2'b01:
                enqPtr_2_T = {enqPtr_2[1:0], enqPtr_2[2]};
            2'b10:
                enqPtr_2_T = {enqPtr_2[0], enqPtr_2[2:1]};
            default: enqPtr_2_T = enqPtr_2;
        endcase
    end

    reg [2:0] deqPtr_0_T;
    always @(*) begin
        casez ((deqPtr_0[0] & IndexFIFO_0_deq_valid | deqPtr_0[1]
             & IndexFIFO_1_deq_valid | deqPtr_0[2] & IndexFIFO_2_deq_valid)
              & deq_0_ready)
            1'b1: deqPtr_0_T = {deqPtr_0[1:0], deqPtr_0[2]};
            1'b0: deqPtr_0_T = deqPtr_0;
            default: deqPtr_0_T = deqPtr_0;
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            enqPtr_0 <= 3'h1;
            enqPtr_1 <= 3'h2;
            enqPtr_2 <= 3'h4;
            deqPtr_0 <= 3'h1;
        end
        else if (flush) begin
            enqPtr_0 <= deqPtr_0;
            enqPtr_1 <= {deqPtr_0[1:0], deqPtr_0[2]};
            enqPtr_2 <= {deqPtr_0[0], deqPtr_0[2:1]};
            deqPtr_0 <= deqPtr_0;
        end
        else begin
        if (allEnqReady) begin
            enqPtr_0 <= enqPtr_0_T;
            enqPtr_1 <= enqPtr_1_T;
            enqPtr_2 <= enqPtr_2_T;
        end
        deqPtr_0 <= deqPtr_0_T;
        end
    end

    assign IndexFIFO_0_enq_valid = ((enqPtr_0[0] & enq_0_valid) | (enqPtr_1[0] & enq_1_valid) | (enqPtr_2[0] & enq_2_valid))& allEnqReady;
    assign IndexFIFO_0_enq_bits_offset = {32{enqPtr_0[0]}} & enq_0_bits_offset | 
                                         {32{enqPtr_1[0]}} & enq_1_bits_offset | 
                                         {32{enqPtr_2[0]}} & enq_2_bits_offset;
    assign IndexFIFO_0_enq_bits_predType = {2{enqPtr_0[0]}} & enq_0_bits_predType | 
                                           {2{enqPtr_1[0]}} & enq_1_bits_predType | 
                                           {2{enqPtr_2[0]}} & enq_2_bits_predType;
    assign IndexFIFO_0_deq_ready = deq_0_ready & deqPtr_0[0];
    assign IndexFIFO_0_wen_0 = wen_0 & widx_0_qidx[0];
    // assign IndexFIFO_wen_1 = wen_1 & widx_1_qidx[0];
    // assign IndexFIFO_wen_2 = wen_2 & widx_2_qidx[0];

    indexFIFO_BDB IndexFIFO_0(
        .clk(clk),
        .rst(rst),
        .enq_valid(IndexFIFO_0_enq_valid),
        .enq_ready(IndexFIFO_0_enq_ready),
        .enq_bits_offset(IndexFIFO_0_enq_bits_offset),
        .enq_bits_predType(IndexFIFO_0_enq_bits_predType),
        .enqIdx(IndexFIFO_0_enqIdx),
        .deq_ready(IndexFIFO_0_deq_ready),
        .deq_bits_offset(IndexFIFO_0_deq_bits_offset),
        .deq_bits_predType(IndexFIFO_0_deq_bits_predType),
        .deq_bits_jumpEn(IndexFIFO_0_deq_bits_jumpEn),
        .deq_bits_predFail(IndexFIFO_0_deq_bits_predFail),
        .deq_valid(IndexFIFO_0_deq_valid),
        .ridx_0(ridx_0_offset),
        // .ridx_1(ridx_1_offset),
        // .ridx_2(ridx_2_offset),
        .widx_0(widx_0_offset),
        // .widx_1(widx_1_offset),
        // .widx_2(widx_2_offset),
        .wen_0(IndexFIFO_0_wen_0),
        // .wen_1(IndexFIFO_wen_1),
        // .wen_2(IndexFIFO_wen_2),
        .rdata_0_offset(IndexFIFO_0_rdata_0_offset),
        // .rdata_1_offset(IndexFIFO_0_rdata_1_offset),
        // .rdata_2_offset(IndexFIFO_0_rdata_2_offset),
        .wdata_0_offset(wdata_0_offset),
        // .wdata_1_offset(wdata_1_offset),
        // .wdata_2_offset(wdata_2_offset),
        .wdata_0_jumpEn(wdata_0_jumpEn),
        // .wdata_1_jumpEn(wdata_1_jumpEn),
        // .wdata_2_jumpEn(wdata_2_jumpEn),
        .wdata_0_predFail(wdata_0_predFail),
        // .wdata_1_predFail(wdata_1_predFail),
        // .wdata_2_predFail(wdata_2_predFail),
        .flush(flush)
    );

    assign IndexFIFO_1_enq_valid = ((enqPtr_0[1] & enq_0_valid) | (enqPtr_1[1] & enq_1_valid) | (enqPtr_2[1] & enq_2_valid))& allEnqReady;
    assign IndexFIFO_1_enq_bits_offset = {32{enqPtr_0[1]}} & enq_0_bits_offset | 
                                         {32{enqPtr_1[1]}} & enq_1_bits_offset | 
                                         {32{enqPtr_2[1]}} & enq_2_bits_offset;
    assign IndexFIFO_1_enq_bits_predType = {2{enqPtr_0[1]}} & enq_0_bits_predType | 
                                           {2{enqPtr_1[1]}} & enq_1_bits_predType | 
                                           {2{enqPtr_2[1]}} & enq_2_bits_predType;
    assign IndexFIFO_1_deq_ready = deq_0_ready & deqPtr_0[1];
    assign IndexFIFO_1_wen_0 = wen_0 & widx_0_qidx[1];
    // assign IndexFIFO_wen_1 = wen_1 & widx_1_qidx[1];
    // assign IndexFIFO_wen_2 = wen_2 & widx_2_qidx[1];
    indexFIFO_BDB IndexFIFO_1(
        .clk(clk),
        .rst(rst),
        .enq_valid(IndexFIFO_1_enq_valid),
        .enq_ready(IndexFIFO_1_enq_ready),
        .enq_bits_offset(IndexFIFO_1_enq_bits_offset),
        .enq_bits_predType(IndexFIFO_1_enq_bits_predType),
        .enqIdx(IndexFIFO_1_enqIdx),
        .deq_ready(IndexFIFO_1_deq_ready),
        .deq_bits_offset(IndexFIFO_1_deq_bits_offset),
        .deq_bits_predType(IndexFIFO_1_deq_bits_predType),
        .deq_bits_jumpEn(IndexFIFO_1_deq_bits_jumpEn),
        .deq_bits_predFail(IndexFIFO_1_deq_bits_predFail),
        .deq_valid(IndexFIFO_1_deq_valid),
        .ridx_0(ridx_0_offset),
        // .ridx_1(ridx_1_offset),
        // .ridx_2(ridx_2_offset),
        .widx_0(widx_0_offset),
        // .widx_1(widx_1_offset),
        // .widx_2(widx_2_offset),
        .wen_0(IndexFIFO_1_wen_0),
        // .wen_1(IndexFIFO_wen_1),
        // .wen_2(IndexFIFO_wen_2),
        .rdata_0_offset(IndexFIFO_1_rdata_0_offset),
        // .rdata_1_offset(IndexFIFO_1_rdata_1_offset),
        // .rdata_2_offset(IndexFIFO_1_rdata_2_offset),
        .wdata_0_offset(wdata_0_offset),
        // .wdata_1_offset(wdata_1_offset),
        // .wdata_2_offset(wdata_2_offset),
        .wdata_0_jumpEn(wdata_0_jumpEn),
        // .wdata_1_jumpEn(wdata_1_jumpEn),
        // .wdata_2_jumpEn(wdata_2_jumpEn),
        .wdata_0_predFail(wdata_0_predFail),
        // .wdata_1_predFail(wdata_1_predFail),
        // .wdata_2_predFail(wdata_2_predFail),
        .flush(flush)
    );

    assign IndexFIFO_2_enq_valid = ((enqPtr_0[2] & enq_0_valid) | (enqPtr_1[2] & enq_1_valid) | (enqPtr_2[2] & enq_2_valid))& allEnqReady;
    assign IndexFIFO_2_enq_bits_offset = {32{enqPtr_0[2]}} & enq_0_bits_offset | 
                                         {32{enqPtr_1[2]}} & enq_1_bits_offset | 
                                         {32{enqPtr_2[2]}} & enq_2_bits_offset;
    assign IndexFIFO_2_enq_bits_predType = {2{enqPtr_0[2]}} & enq_0_bits_predType | 
                                           {2{enqPtr_1[2]}} & enq_1_bits_predType | 
                                           {2{enqPtr_2[2]}} & enq_2_bits_predType;
    assign IndexFIFO_2_deq_ready = deq_0_ready & deqPtr_0[2];
    assign IndexFIFO_2_wen_0 = wen_0 & widx_0_qidx[2];
    // assign IndexFIFO_wen_1 = wen_1 & widx_1_qidx[2];
    // assign IndexFIFO_wen_2 = wen_2 & widx_2_qidx[2];
    indexFIFO_BDB IndexFIFO_2(
        .clk(clk),
        .rst(rst),
        .enq_valid(IndexFIFO_2_enq_valid),
        .enq_ready(IndexFIFO_2_enq_ready),
        .enq_bits_offset(IndexFIFO_2_enq_bits_offset),
        .enq_bits_predType(IndexFIFO_2_enq_bits_predType),
        .enqIdx(IndexFIFO_2_enqIdx),
        .deq_ready(IndexFIFO_2_deq_ready),
        .deq_bits_offset(IndexFIFO_2_deq_bits_offset),
        .deq_bits_predType(IndexFIFO_2_deq_bits_predType),
        .deq_bits_jumpEn(IndexFIFO_2_deq_bits_jumpEn),
        .deq_bits_predFail(IndexFIFO_2_deq_bits_predFail),
        .deq_valid(IndexFIFO_2_deq_valid),
        .ridx_0(ridx_0_offset),
        // .ridx_1(ridx_1_offset),
        // .ridx_2(ridx_2_offset),
        .widx_0(widx_0_offset),
        // .widx_1(widx_1_offset),
        // .widx_2(widx_2_offset),
        .wen_0(IndexFIFO_2_wen_0),
        // .wen_1(IndexFIFO_wen_1),
        // .wen_2(IndexFIFO_wen_2),
        .rdata_0_offset(IndexFIFO_2_rdata_0_offset),
        // .rdata_1_offset(IndexFIFO_2_rdata_1_offset),
        // .rdata_2_offset(IndexFIFO_2_rdata_2_offset),
        .wdata_0_offset(wdata_0_offset),
        // .wdata_1_offset(wdata_1_offset),
        // .wdata_2_offset(wdata_2_offset),
        .wdata_0_jumpEn(wdata_0_jumpEn),
        // .wdata_1_jumpEn(wdata_1_jumpEn),
        // .wdata_2_jumpEn(wdata_2_jumpEn),
        .wdata_0_predFail(wdata_0_predFail),
        // .wdata_1_predFail(wdata_1_predFail),
        // .wdata_2_predFail(wdata_2_predFail),
        .flush(flush)
    );

    assign rdata_0_offset = ({32{ridx_0_qidx[0]}} & IndexFIFO_0_rdata_0_offset) | 
                        ({32{ridx_0_qidx[1]}} & IndexFIFO_1_rdata_0_offset) | 
                        ({32{ridx_0_qidx[2]}} & IndexFIFO_2_rdata_0_offset);
    // assign rdata_1_offset = ({32{ridx_1_qidx[0]}} & IndexFIFO_0_rdata_1_offset) |
                        // ({32{ridx_1_qidx[1]}} & IndexFIFO_1_rdata_1_offset) | 
                        // ({32{ridx_1_qidx[2]}} & IndexFIFO_2_rdata_1_offset);
    // assign rdata_2_offset = ({32{ridx_2_qidx[0]}} & IndexFIFO_0_rdata_2_offset) | 
                        // ({32{ridx_2_qidx[1]}} & IndexFIFO_1_rdata_2_offset) | 
                        // ({32{ridx_2_qidx[2]}} & IndexFIFO_2_rdata_2_offset);
    assign enq_0_ready = allEnqReady;
    assign enqIdx_0_offset = ({6{enqPtr_0[0]}} & IndexFIFO_0_enqIdx) | 
                            ({6{enqPtr_0[1]}} & IndexFIFO_1_enqIdx) | 
                            ({6{enqPtr_0[2]}} & IndexFIFO_2_enqIdx);
    assign enqIdx_1_offset = ({6{enqPtr_1[0]}} & IndexFIFO_0_enqIdx) | 
                            ({6{enqPtr_1[1]}} & IndexFIFO_1_enqIdx) | 
                            ({6{enqPtr_1[2]}} & IndexFIFO_2_enqIdx);
    assign enqIdx_2_offset = ({6{enqPtr_2[0]}} & IndexFIFO_0_enqIdx) | 
                            ({6{enqPtr_2[1]}} & IndexFIFO_1_enqIdx) | 
                            ({6{enqPtr_2[2]}} & IndexFIFO_2_enqIdx);
                            
    assign enqIdx_0_qidx = enqPtr_0;
    assign enqIdx_1_qidx = enqPtr_1;
    assign enqIdx_2_qidx = enqPtr_2;

    assign deq_0_bits_offset = ({32{deqPtr_0[0]}} & IndexFIFO_0_deq_bits_offset) | 
                            ({32{deqPtr_0[1]}} & IndexFIFO_1_deq_bits_offset) | 
                            ({32{deqPtr_0[2]}} & IndexFIFO_2_deq_bits_offset);
    assign deq_0_bits_predType = ({2{deqPtr_0[0]}} & IndexFIFO_0_deq_bits_predType) | 
                                ({2{deqPtr_0[1]}} & IndexFIFO_1_deq_bits_predType) | 
                                ({2{deqPtr_0[2]}} & IndexFIFO_2_deq_bits_predType);
    assign deq_0_bits_jumpEn = ({1'b1{deqPtr_0[0]}} & IndexFIFO_0_deq_bits_jumpEn) | 
                             ({1'b1{deqPtr_0[1]}} & IndexFIFO_1_deq_bits_jumpEn) | 
                             ({1'b1{deqPtr_0[2]}} & IndexFIFO_2_deq_bits_jumpEn);
    assign deq_0_bits_predFail = ({1'b1{deqPtr_0[0]}} & IndexFIFO_0_deq_bits_predFail) | 
                                ({1'b1{deqPtr_0[1]}} & IndexFIFO_1_deq_bits_predFail) | 
                                ({1'b1{deqPtr_0[2]}} & IndexFIFO_2_deq_bits_predFail);
endmodule
