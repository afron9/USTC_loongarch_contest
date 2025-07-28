`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/05 09:28:10
// Design Name: 
// Module Name: BDB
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


module BDB(
    input clk,
    input rst,

    input [5:0]bke_ridx_0_offset,
    // input [5:0]bke_ridx_1_offset,
    // input [5:0]bke_ridx_2_offset,
    input [2:0]bke_ridx_0_qidx,
    // input [2:0]bke_ridx_1_qidx,
    // input [2:0]bke_ridx_2_qidx,

    output [31:0]bke_rdata_0_offset,
    // output [31:0]bke_rdata_1_offset,
    // output [31:0]bke_rdata_2_offset,

    input [5:0]bke_widx_0_offset,
    // output [5:0]bke_widx_1_offset,
    // output [5:0]bke_widx_2_offset,
    input [2:0]bke_widx_0_qidx,
    // output [2:0]bke_widx_1_qidx,
    // output [2:0]bke_widx_2_qidx,
    input [31:0]bke_wdata_0_offset,
    // input [31:0]bke_wdata_1_offset,
    // input [31:0]bke_wdata_2_offset,
    input bke_wen_0,
    // input bke_wen_1,
    // input bke_wen_2,

    input bke_wdata_0_jumpEn,   //后端写是否跳转
    // input bke_wdata_1_jumpEn,
    // input bke_wdata_2_jumpEn,

    input bke_wdata_0_predFail,   //是否预测失败，预测失败是1
    // input bke_wdata_1_predFail,
    // input bke_wdata_2_predFail,

    input cmt_flush,
    input cmt_deq_ready,
    // output [1:0]cmt_deq_bits_predType,
    output [31:0]cmt_deq_bits_offset,  ////nextpc
    // output cmt_deq_bits_jumpEn,
    output cmt_deq_bits_predFail,

    output BDB_enq_ready,

    input dsp_enq_0_valid,
    input dsp_enq_1_valid,
    input dsp_enq_2_valid,
    input [31:0]dsp_enq_0_bits_offset,
    input [31:0]dsp_enq_1_bits_offset,
    input [31:0]dsp_enq_2_bits_offset,
    input [1:0]dsp_enq_0_bits_predType,
    input [1:0]dsp_enq_1_bits_predType,
    input [1:0]dsp_enq_2_bits_predType,
    output [5:0]dsp_enqIdx_0_offset,
    output [5:0]dsp_enqIdx_1_offset,
    output [5:0]dsp_enqIdx_2_offset,
    output [2:0]dsp_enqIdx_0_qidx,
    output [2:0]dsp_enqIdx_1_qidx,
    output [2:0]dsp_enqIdx_2_qidx

    );
    logic counter_bit_0;
    logic counter_bit_1;
    logic counter_bit_2;
    logic [31:0] offset_0;
    logic [31:0] offset_1;
    logic [31:0] offset_2;
    logic [1:0] predType_0;
    logic [1:0] predType_1;
    logic [1:0] predType_2;

    logic [5:0] enq_Idx_0_offset;
    logic [5:0] enq_Idx_1_offset;
    logic [5:0] enq_Idx_2_offset;
    logic [2:0] enq_Idx_0_qidx;
    logic [2:0] enq_Idx_1_qidx;
    logic [2:0] enq_Idx_2_qidx;

    assign counter_bit_0 = dsp_enq_0_valid | dsp_enq_1_valid | dsp_enq_2_valid;
    assign counter_bit_1 = (dsp_enq_2_valid & dsp_enq_1_valid) | (dsp_enq_2_valid & dsp_enq_0_valid) | (dsp_enq_1_valid & dsp_enq_0_valid);
    assign counter_bit_2 = dsp_enq_0_valid & dsp_enq_1_valid & dsp_enq_2_valid;

    assign offset_0 = dsp_enq_0_valid ? dsp_enq_0_bits_offset :
                      dsp_enq_1_valid ? dsp_enq_1_bits_offset :
                      dsp_enq_2_valid ? dsp_enq_2_bits_offset : 32'b0;

    assign offset_1 = (dsp_enq_0_valid & dsp_enq_1_valid) ? dsp_enq_1_bits_offset :
                      (dsp_enq_2_valid & (dsp_enq_1_valid | dsp_enq_0_valid)) ? dsp_enq_2_bits_offset : 32'b0;

    assign offset_2 = (dsp_enq_0_valid & dsp_enq_1_valid & dsp_enq_2_valid) ? dsp_enq_2_bits_offset : 32'b0;

    assign predType_0 = dsp_enq_0_valid ? dsp_enq_0_bits_predType :
                        dsp_enq_1_valid ? dsp_enq_1_bits_predType :
                        dsp_enq_2_valid ? dsp_enq_2_bits_predType : 2'b0;
    assign predType_1 = (dsp_enq_0_valid & dsp_enq_1_valid) ? dsp_enq_0_bits_predType :
                        (dsp_enq_2_valid & (dsp_enq_1_valid | dsp_enq_0_valid)) ? dsp_enq_2_bits_predType : 2'b0;
    assign predType_2 = (dsp_enq_0_valid & dsp_enq_1_valid & dsp_enq_2_valid) ? dsp_enq_0_bits_predType : 2'b0;

    // enqIdx mapping

    assign dsp_enqIdx_0_offset = {6{dsp_enq_0_valid}} & enq_Idx_0_offset;
    assign dsp_enqIdx_1_offset = {6{dsp_enq_1_valid & ~dsp_enq_0_valid}} & enq_Idx_0_offset |
                                  {6{dsp_enq_1_valid & dsp_enq_0_valid}} & enq_Idx_1_offset;  
                                  
    assign dsp_enqIdx_2_offset = {6{dsp_enq_2_valid & ~dsp_enq_0_valid & ~dsp_enq_1_valid}} & enq_Idx_0_offset |
                                  {6{dsp_enq_2_valid & ((dsp_enq_0_valid & ~dsp_enq_1_valid) | (~dsp_enq_0_valid & dsp_enq_1_valid))}} & enq_Idx_1_offset |
                                  {6{dsp_enq_2_valid & dsp_enq_0_valid & dsp_enq_1_valid}} & enq_Idx_2_offset;

    assign dsp_enqIdx_0_qidx = {3{dsp_enq_0_valid}} & enq_Idx_0_qidx;
    assign dsp_enqIdx_1_qidx = {3{dsp_enq_1_valid & ~dsp_enq_0_valid}} & enq_Idx_0_qidx |
                                {3{dsp_enq_1_valid & dsp_enq_0_valid}} & enq_Idx_1_qidx;
    assign dsp_enqIdx_2_qidx = {3{dsp_enq_2_valid & ~dsp_enq_0_valid & ~dsp_enq_1_valid}} & enq_Idx_0_qidx |
                                {3{dsp_enq_2_valid & ((dsp_enq_0_valid & ~dsp_enq_1_valid) | (~dsp_enq_0_valid & dsp_enq_1_valid))}} & enq_Idx_1_qidx |
                                {3{dsp_enq_2_valid & dsp_enq_0_valid & dsp_enq_1_valid}} & enq_Idx_2_qidx;
    
    ClusterIndexFIFO_BDB  ClusterIndexFIFO_BDB_inst (
    .clk(clk),
    .rst(rst),

    // dispatch 0 signals
    .enq_0_ready(BDB_enq_ready),
    .enq_0_valid(counter_bit_0),
    .enq_0_bits_offset(offset_0),
    .enq_0_bits_predType(predType_0),

    // dispatch 1 signals
    .enq_1_valid(counter_bit_1),
    .enq_1_bits_offset(offset_1),
    .enq_1_bits_predType(predType_1),

    // dispatch 2 signals
    .enq_2_valid(counter_bit_2),
    .enq_2_bits_offset(offset_2),
    .enq_2_bits_predType(predType_2),

    .enqIdx_0_offset(enq_Idx_0_offset),
    .enqIdx_1_offset(enq_Idx_1_offset),
    .enqIdx_2_offset(enq_Idx_2_offset),
    .enqIdx_0_qidx(enq_Idx_0_qidx),
    .enqIdx_1_qidx(enq_Idx_1_qidx),
    .enqIdx_2_qidx(enq_Idx_2_qidx),

    .deq_0_ready(cmt_deq_ready),
    .deq_0_bits_offset(cmt_deq_bits_offset),
    // .deq_0_bits_predType(cmt_deq_bits_predType),
    // .deq_0_bits_jumpEn(cmt_deq_bits_jumpEn),
    .deq_0_bits_predFail(cmt_deq_bits_predFail),
    .ridx_0_offset(bke_ridx_0_offset),
    // .ridx_1_offset(bke_ridx_1_offset),
    // .ridx_2_offset(bke_ridx_2_offset),
    .ridx_0_qidx(bke_ridx_0_qidx),
    // .ridx_1_qidx(bke_ridx_1_qidx),
    // .ridx_2_qidx(bke_ridx_2_qidx),
    ///////////////
    .rdata_0_offset(bke_rdata_0_offset),
    // .rdata_1_offset(bke_rdata_1_offset),
    // .rdata_2_offset(bke_rdata_2_offset),
    .widx_0_offset(bke_widx_0_offset),
    // .widx_1_offset(bke_widx_1_offset),
    // .widx_2_offset(bke_widx_2_offset),
    .widx_0_qidx(bke_widx_0_qidx),
    // .widx_1_qidx(bke_widx_1_qidx),
    // .widx_2_qidx(bke_widx_2_qidx),
    .wen_0(bke_wen_0),
    // .wen_1(wen_1),
    // .wen_2(wen_2),
    .wdata_0_offset(bke_wdata_0_offset),
    // .wdata_1_offset(bke_wdata_1_offset),
    // .wdata_2_offset(bke_wdata_2_offset),
    .wdata_0_jumpEn(bke_wdata_0_jumpEn),
    // .wdata_1_jumpEn(bke_wdata_1_jumpEn),
    // .wdata_2_jumpEn(bke_wdata_2_jumpEn),
    .wdata_0_predFail(bke_wdata_0_predFail),
    // .wdata_1_predFail(bke_wdata_1_predFail),
    // .wdata_2_predFail(bke_wdata_2_predFail),
    .flush(cmt_flush)
  );
    
endmodule
