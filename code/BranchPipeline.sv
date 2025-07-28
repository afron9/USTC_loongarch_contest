`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/12 20:25:20
// Design Name: 
// Module Name: BranchPipeline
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
module BranchPipeline(
    input logic clock,
    input logic reset,
    input logic flush,

    // issue signals
    input logic inst_valid,             // connected
    input logic [`Preg_FL_Width-1:0] prj,     // connected
    input logic [`Preg_FL_Width-1:0] prk,   // connected
    input logic [`Preg_FL_Width-1:0] prd,   // connected
    input logic rdVld,             // connected
    input logic rjVld,       // connected
    input logic rkVld,       // connected  
    input logic [31:0] pc,             // connected
    input logic [21:0] op,         // connected
    input logic [31:0] imm,          // connected
    input logic [13:0] robIdx_offset, // connected
    input logic [2:0] robIdx_qidx,  // connected
    input logic [5:0] bdbIdx_offset, // connected
    input logic [2:0] bdbIdx_qidx,  // connected
    input logic [2:0] prjlpv,        // connected
    input logic [2:0] prklpv,        // connected

    // readfile signals
    output logic [`Preg_FL_Width-1:0] rf_prj,  // connected
    output logic [`Preg_FL_Width-1:0] rf_prk,  // connected
    input logic [31:0] rf_prjData,              // connected
    input logic [31:0] rf_prkData,        // connected
    output logic [`Preg_FL_Width-1:0] rf_prd,   // connected
    output logic rf_rdVld,                     // connected
    output logic [31:0] rf_prdData,     // connected

    // commit signals
    output logic [13:0] cmt_rob_widx_offset,  // connected
    output logic [2:0] cmt_rob_widx_qidx, // connected
    output logic cmt_rob_wen,     // connected
    output logic cmt_rob_wdata_complete,    // connected
    output logic cmt_rob_wdata_nxtCmtEn,    // connected
    output logic [5:0] cmt_bdb_widx_offset,
    output logic [2:0] cmt_bdb_widx_qidx,
    output logic cmt_bdb_wen,
    output logic [31:0] cmt_bdb_wdata_offset, // connected
    output logic cmt_bdb_wdata_jumpEn,        // connected
    output logic cmt_bdb_wdata_predFail,      // connected
    output logic [5:0] rf_bdb_ridx_offset,    //connected
    output logic [2:0] rf_bdb_ridx_qidx,    //connected
    input logic [31:0] rf_bdb_rdata_offset, // connected

    // forwarding signals
    output logic [`Preg_FL_Width-1:0] fwd_prj,
    output logic [`Preg_FL_Width-1:0] fwd_prk,
    output logic [`Preg_FL_Width-1:0] fwd_prd,
    output logic [31:0] fwd_prdData,
    output logic fwd_rdVld,


    input logic [31:0] fwd_prjData,
    input logic [31:0] fwd_prkData
    
    );

    // 16
    logic inst_valid_rf;
    logic [`Preg_FL_Width-1:0] prj_rf;
    logic [`Preg_FL_Width-1:0] prk_rf;
    logic [`Preg_FL_Width-1:0] prd_rf;
    logic rdVld_rf;
    logic rjVld_rf;
    logic rkVld_rf;
    logic [31:0] pc_rf;
    logic [21:0] op_rf;
    logic [31:0] imm_rf;
    logic [13:0] robIdx_offset_rf;
    logic [2:0] robIdx_qidx_rf;
    logic [5:0] bdbIdx_offset_rf;
    logic [2:0] bdbIdx_qidx_rf;
    logic [2:0] prjlpv_rf;
    logic [2:0] prklpv_rf;
    logic rf_prjData_valid;
    logic rf_prkData_valid;

    //19
    logic inst_valid_ex;
    logic [`Preg_FL_Width-1:0] prj_ex;
    logic [`Preg_FL_Width-1:0] prk_ex;
    logic [`Preg_FL_Width-1:0] prd_ex;
    logic rdVld_ex;
    logic rjVld_ex;
    logic rkVld_ex;
    logic [31:0] pc_ex;
    logic [21:0] op_ex;
    logic [31:0] imm_ex;
    logic [13:0] robIdx_offset_ex;
    logic [2:0] robIdx_qidx_ex;
    logic [5:0] bdbIdx_offset_ex;
    logic [2:0] bdbIdx_qidx_ex;
    logic  rf_prjData_valid_ex;
    logic  rf_prkData_valid_ex;
    logic [31:0] rf_prjData_ex;
    logic [31:0] rf_prkData_ex;
    logic [31:0] rf_bdb_rdata_offset_ex;

    logic [31:0] wdata;


    assign rf_prj = prj_rf;
    assign rf_prk = prk_rf;
    assign rf_prjData_valid = ~(|prjlpv_rf);
    assign rf_prkData_valid = ~(|prklpv_rf);
    assign rf_bdb_ridx_offset = bdbIdx_offset_rf;
    assign rf_bdb_ridx_qidx = bdbIdx_qidx_rf;

    assign fwd_prj = prj_ex;
    assign fwd_prk = prk_ex;

    wire [31:0] src1;
    wire [31:0] src2;
    assign src1 = {32{rf_prjData_valid_ex}} & rf_prjData_ex | 
                  {32{~rf_prjData_valid_ex}} & fwd_prjData;
    assign src2 = {32{rf_prkData_valid_ex}} & rf_prkData_ex | 
                  {32{~rf_prkData_valid_ex}} & fwd_prkData;
    
    // forwarding signals
    assign fwd_prd = prd_ex;
    assign fwd_prdData = wdata;
    assign fwd_rdVld = rdVld_ex & inst_valid_ex;

    // readfile signals
    assign rf_prd = prd_ex;
    assign rf_rdVld = rdVld_ex & inst_valid_ex;
    assign rf_prdData = wdata;

    // commit signals
    assign cmt_rob_widx_offset = robIdx_offset_ex;
    assign cmt_rob_widx_qidx = robIdx_qidx_ex;
    assign cmt_rob_wen = inst_valid_ex;
    assign cmt_rob_wdata_complete = 1'b1;
    assign cmt_rob_wdata_nxtCmtEn = 1'b0; 

    assign cmt_bdb_widx_offset = bdbIdx_offset_ex;
    assign cmt_bdb_widx_qidx = bdbIdx_qidx_ex;
    assign cmt_bdb_wen = inst_valid_ex;

    always @ (posedge clock)  begin
      if(reset) begin
      inst_valid_rf <= 1'b0;
      prj_rf <= `Preg_FL_Width'b0;
      prk_rf <= `Preg_FL_Width'b0;
      prd_rf <= `Preg_FL_Width'b0;
      rdVld_rf <= 1'b0;
      rjVld_rf <= 1'b0;
      rkVld_rf <= 1'b0;
      pc_rf <= 32'b0;
      op_rf <= 22'b0;
      imm_rf <= 32'b0;
      robIdx_offset_rf <= 14'b0;
      robIdx_qidx_rf <= 3'b0;
      bdbIdx_offset_rf <= 6'b0;
      bdbIdx_qidx_rf <= 3'b0;
      prjlpv_rf <= 3'b0;
      prklpv_rf <= 3'b0;     
      end
      else if(flush) begin
        inst_valid_rf <= 1'b0;
        prj_rf <= `Preg_FL_Width'b0;
        prk_rf <= `Preg_FL_Width'b0;
        prd_rf <= `Preg_FL_Width'b0;
        rdVld_rf <= 1'b0;
        rjVld_rf <= 1'b0;
        rkVld_rf <= 1'b0;
        pc_rf <= 32'b0;
        op_rf <= 22'b0;
        imm_rf <= 32'b0;
        robIdx_offset_rf <= 14'b0;
        robIdx_qidx_rf <= 3'b0;
        bdbIdx_offset_rf <= 6'b0;
        bdbIdx_qidx_rf <= 3'b0;
        prjlpv_rf <= 3'b0;
        prklpv_rf <= 3'b0;
      end
      else begin
        inst_valid_rf <= inst_valid;
        prj_rf <= prj;
        prk_rf <= prk;
        prd_rf <= prd; 
        rdVld_rf <= rdVld;
        rjVld_rf <= rjVld;
        rkVld_rf <= rkVld;
        pc_rf <= pc;
        op_rf <= op;
        imm_rf <= imm;
        robIdx_offset_rf <= robIdx_offset;
        robIdx_qidx_rf <= robIdx_qidx;
        bdbIdx_offset_rf <= bdbIdx_offset;
        bdbIdx_qidx_rf <= bdbIdx_qidx;
        prjlpv_rf <= prjlpv;
        prklpv_rf <= prklpv;     
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        inst_valid_ex <= 1'b0;
        prj_ex <= `Preg_FL_Width'b0;
        prk_ex <= `Preg_FL_Width'b0;
        prd_ex <= `Preg_FL_Width'b0;
        rdVld_ex <= 1'b0;
        rjVld_ex <= 1'b0;
        rkVld_ex <= 1'b0;
        pc_ex <= 32'b0;
        op_ex <= 22'b0;
        imm_ex <= 32'b0;
        robIdx_offset_ex <= 14'b0;
        robIdx_qidx_ex <= 3'b0;
        bdbIdx_offset_ex <= 6'b0;
        bdbIdx_qidx_ex <= 3'b0;
        rf_prjData_valid_ex <= 1'b0;
        rf_prkData_valid_ex <= 1'b0;
        rf_prjData_ex <= 32'b0;
        rf_prkData_ex <= 32'b0;
        rf_bdb_rdata_offset_ex <= 32'b0;
      end
      else if(flush) begin
        inst_valid_ex <= 1'b0;
        prj_ex <= `Preg_FL_Width'b0;
        prk_ex <= `Preg_FL_Width'b0;
        prd_ex <= `Preg_FL_Width'b0;
        rdVld_ex <= 1'b0;
        rjVld_ex <= 1'b0;
        rkVld_ex <= 1'b0;
        pc_ex <= 32'b0;
        op_ex <= 22'b0;
        imm_ex <= 32'b0;
        robIdx_offset_ex <= 14'b0;
        robIdx_qidx_ex <= 3'b0;
        bdbIdx_offset_ex <= 6'b0;
        bdbIdx_qidx_ex <= 3'b0; 
        rf_prjData_valid_ex <= 1'b0;
        rf_prkData_valid_ex <= 1'b0;
        rf_prjData_ex <= 32'b0;
        rf_prkData_ex <= 32'b0; 
        rf_bdb_rdata_offset_ex <= 32'b0;  
      end
      else begin
          inst_valid_ex <= inst_valid_rf; 
          prj_ex <= prj_rf; 
          prk_ex <= prk_rf; 
          prd_ex <= prd_rf; 
          rdVld_ex <= rdVld_rf; 
          rjVld_ex <= rjVld_rf; 
          rkVld_ex <= rkVld_rf; 
          pc_ex <= pc_rf; 
          op_ex <= op_rf; 
          imm_ex <= imm_rf; 
          robIdx_offset_ex <= robIdx_offset_rf; 
          robIdx_qidx_ex <= robIdx_qidx_rf; 
          bdbIdx_offset_ex <= bdbIdx_offset_rf; 
          bdbIdx_qidx_ex <= bdbIdx_qidx_rf;
          rf_prjData_valid_ex <= rf_prjData_valid;
          rf_prkData_valid_ex <= rf_prkData_valid;
          rf_prjData_ex <= rf_prjData;
          rf_prkData_ex <= rf_prkData;
          rf_bdb_rdata_offset_ex <= rf_bdb_rdata_offset;
      end
    end


    br_top  br_top_inst (

    .src1(src1),
    .src2(src2),
    .imm(imm_ex),
    .pc(pc_ex),
    .op(op_ex[13:0]),
    .nextpc(cmt_bdb_wdata_offset),
    .wdata(wdata),
    .predPc(rf_bdb_rdata_offset_ex),
    .JumpEn(cmt_bdb_wdata_jumpEn),
    .predFail(cmt_bdb_wdata_predFail)
  );
endmodule
