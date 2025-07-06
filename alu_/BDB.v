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
    input [5:0]bke_ridx_1_offset,
    input [5:0]bke_ridx_2_offset,
    input [2:0]bke_ridx_0_qidx,
    input [2:0]bke_ridx_1_qidx,
    input [2:0]bke_ridx_2_qidx,
    output [31:0]bke_rdata_0_offset,
    output [31:0]bke_rdata_1_offset,
    output [31:0]bke_rdata_2_offset,
    output [5:0]bke_widx_0_offset,
    output [5:0]bke_widx_1_offset,
    output [5:0]bke_widx_2_offset,
    output [2:0]bke_widx_0_qidx,
    output [2:0]bke_widx_1_qidx,
    output [2:0]bke_widx_2_qidx,
    input [31:0]bke_wdata_0_offset,
    input [31:0]bke_wdata_1_offset,
    input [31:0]bke_wdata_2_offset,
    input bke_wen_0,
    input bke_wen_1,
    input bke_wen_2,
    input bke_wdata_0_jumpEn,
    input bke_wdata_1_jumpEn,
    input bke_wdata_2_jumpEn,
    input bke_wdata_0_predFail,
    input bke_wdata_1_predFail,
    input bke_wdata_2_predFail,

    input cmt_flush,
    input cmt_deq_ready,
    output [1:0]cmt_deq_bits_predType,
    output [31:0]cmt_deq_bits_offset,  ////nextpc
    output cmt_deq_bits_jumpEn,
    output cmt_deq_bits_predFail,

    output dsp_enq_0_ready,
    // output dsp_enq_1_ready,
    // output dsp_enq_2_ready,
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

    ClusterIndexFIFO_BDB  ClusterIndexFIFO_BDB_inst (
    .clk(clk),
    .rst(rst),
    .enq_0_ready(dsp_enq_0_ready),
    .enq_0_valid(dsp_enq_0_valid),
    .enq_0_bits_offset(dsp_enq_0_bits_offset),
    .enq_0_bits_predType(dsp_enq_0_bits_predType),
    .enq_1_valid(dsp_enq_1_valid),
    .enq_1_bits_offset(dsp_enq_1_bits_offset),
    .enq_1_bits_predType(dsp_enq_1_bits_predType),
    .enq_2_valid(dsp_enq_2_valid),
    .enq_2_bits_offset(dsp_enq_2_bits_offset),
    .enq_2_bits_predType(dsp_enq_2_bits_predType),
    .enqIdx_0_offset(dsp_enqIdx_0_offset),
    .enqIdx_1_offset(dsp_enqIdx_1_offset),
    .enqIdx_2_offset(dsp_enqIdx_2_offset),
    .enqIdx_0_qidx(dsp_enqIdx_0_qidx),
    .enqIdx_1_qidx(dsp_enqIdx_1_qidx),
    .enqIdx_2_qidx(dsp_enqIdx_2_qidx),
    .deq_0_ready(cmt_deq_ready),
    .deq_0_bits_offset(cmt_deq_bits_offset),
    .deq_0_bits_predType(cmt_deq_bits_predType),
    .deq_0_bits_jumpEn(cmt_deq_bits_jumpEn),
    .deq_0_bits_predFail(cmt_deq_bits_predFail),
    .ridx_0_offset(bke_ridx_0_offset),
    .ridx_1_offset(bke_ridx_1_offset),
    .ridx_2_offset(bke_ridx_2_offset),
    .ridx_0_qidx(bke_ridx_0_qidx),
    .ridx_1_qidx(bke_ridx_1_qidx),
    .ridx_2_qidx(bke_ridx_2_qidx),
    ///////////////
    .rdata_0_offset(bke_rdata_0_offset),
    .rdata_1_offset(bke_rdata_1_offset),
    .rdata_2_offset(bke_rdata_2_offset),
    .widx_0_offset(bke_widx_0_offset),
    .widx_1_offset(bke_widx_1_offset),
    .widx_2_offset(bke_widx_2_offset),
    .widx_0_qidx(bke_widx_0_qidx),
    .widx_1_qidx(bke_widx_1_qidx),
    .widx_2_qidx(bke_widx_2_qidx),
    .wen_0(wen_0),
    .wen_1(wen_1),
    .wen_2(wen_2),
    .wdata_0_offset(bke_wdata_0_offset),
    .wdata_1_offset(bke_wdata_1_offset),
    .wdata_2_offset(bke_wdata_2_offset),
    .wdata_0_jumpEn(bke_wdata_0_jumpEn),
    .wdata_1_jumpEn(bke_wdata_1_jumpEn),
    .wdata_2_jumpEn(bke_wdata_2_jumpEn),
    .wdata_0_predFail(bke_wdata_0_predFail),
    .wdata_1_predFail(bke_wdata_1_predFail),
    .wdata_2_predFail(bke_wdata_2_predFail),
    .flush(cmt_flush)
  );
    
endmodule
