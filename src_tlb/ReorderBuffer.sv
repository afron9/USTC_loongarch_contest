`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/06 16:56:40
// Design Name: 
// Module Name: ReorderBuffer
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

module ReorderBuffer(
    // general signals
    input logic clock,
    input logic reset,
    input logic has_int_or_excp_0,
    input logic idle_reg,

    // complete writing signals
    input logic [13:0] widx_0_offset,
    input logic [2:0] widx_0_qidx,
    input logic [13:0] widx_1_offset,
    input logic [2:0] widx_1_qidx,
    input logic [13:0] widx_2_offset,
    input logic [2:0] widx_2_qidx,
    input logic [13:0] widx_3_offset,
    input logic [2:0] widx_3_qidx,
    input logic [13:0] widx_4_offset,
    input logic [2:0] widx_4_qidx,
    input logic [13:0] widx_5_offset,
    input logic [2:0] widx_5_qidx,


    // write enable and data
    input logic wen_0_cmt,    // write enable for commit 0
    // input logic wen_1_cmt,    // write enable for commit 1
    input logic wen_0,
    input logic wen_1,
    input logic wen_2,
    input logic wen_3,
    input logic wen_4,
    input logic wen_5,
    input logic wen_0_cmt_complete,   // write  commit 0 complete
    // input logic wen_1_cmt_complete,    // write commit 1 complete
    input logic wen_0_cmt_nxtCmtEn,     // write commit 0 next commit 
    // input logic wen_1_cmt_nxtCmtEn,     // write commit 1 next commit
    input logic wdata_0_complete,
    input logic wdata_0_nxtCmtEn,
    input logic wdata_1_complete,
    input logic wdata_1_nxtCmtEn,
    input logic wdata_2_complete,
    input logic wdata_2_nxtCmtEn,
    input logic wdata_3_complete,
    input logic wdata_3_nxtCmtEn,
    input logic wdata_4_complete,
    input logic wdata_4_nxtCmtEn,
    input logic wdata_5_complete,
    input logic wdata_5_nxtCmtEn,
    input logic [`EXCEPT_WIDTH-1:0] io_wdata_5_excep,
    input logic [31:0] wdata_5_badv,
    // input logic bke_rob_wen_badv, // badv write enable
    // input logic [31:0] wdata_5_paddr,
    input logic cmt_pass_mul,
    input logic cmt_pass_ls,
    // TODO: 1. 添加vaddr输入端口，input
    `ifdef DIFFTEST_EN
    input logic [31:0] io_wdata_5_vaddr, // vaddr for commit 0
    `endif

    // commit deq output signals
    // deq msg is valid
    output logic deq_0_valid,
    output logic deq_0_bits_rdVld,
    output logic [4:0] deq_0_bits_rd,
    output logic [`Preg_FL_Width-1:0] deq_0_bits_prd,
    output logic [`Preg_FL_Width-1:0] deq_0_bits_pprd,
    output logic [`EXCEPT_WIDTH-1:0] deq_0_bits_excep,
    output logic [31:0] deq_0_bits_pc,
    output logic [21:0] deq_0_bits_op,
    output logic [`FUNC_WIDTH-1:0] deq_0_bits_func,
    output logic [31:0] deq_0_bits_imm,
    output logic [`Preg_FL_Width-1:0] deq_0_bits_prj,
    output logic [`Preg_FL_Width-1:0] deq_0_bits_prk,
    output logic deq_0_bits_complete,
    output logic [13:0] deq_0_hptr,
    output logic [2:0] deq_0_qidx,
    output logic io_eptyn,
    output logic [31:0] deq_0_bits_inst,
    output logic [31:0] deq_0_bits_badv, // badv for commit 0
    // output logic [31:0] deq_0_bits_paddr,

    output logic deq_1_valid,
    output logic deq_1_bits_rdVld,
    output logic [4:0] deq_1_bits_rd,
    output logic [`Preg_FL_Width-1:0] deq_1_bits_prd,
    output logic [`Preg_FL_Width-1:0] deq_1_bits_pprd,
    output logic [`EXCEPT_WIDTH-1:0] deq_1_bits_excep,
    output logic [31:0] deq_1_bits_pc,
    output logic [21:0] deq_1_bits_op,
    output logic [`FUNC_WIDTH-1:0] deq_1_bits_func,
    output logic [31:0] deq_1_bits_imm,
    output logic [`Preg_FL_Width-1:0] deq_1_bits_prj,
    output logic [`Preg_FL_Width-1:0] deq_1_bits_prk,
    // output logic deq_1_bits_complete,
    output logic [13:0] deq_1_hptr,
    output logic [2:0] deq_1_qidx,
    output logic [31:0] deq_1_bits_inst,
    // TODO: 2. 添加deq_1_bits_badv输出端口
    output logic [31:0] deq_1_bits_badv,

    input logic flush,

    // enqueue signals
    output logic enq_ready,
    input logic enq_valid_0,
    input logic [`EXCEPT_WIDTH-1:0] enq_bits_excep_0,
    input logic [31:0] enq_bits_pc_0,
    input logic [21:0] enq_bits_op_0,
    input logic [`FUNC_WIDTH-1:0] enq_bits_func_0,
    input logic [4:0] enq_bits_rd_0,
    input logic [`Preg_FL_Width-1:0] enq_bits_prd_0,
    input logic [`Preg_FL_Width-1:0] enq_bits_pprd_0,
    input logic enq_bits_rdVld_0,
    input logic [31:0] enq_bits_imm_0,
    input logic [`Preg_FL_Width-1:0] enq_bits_prj_0,
    input logic [`Preg_FL_Width-1:0] enq_bits_prk_0,
    input logic [31:0] enq_bits_inst_0,
    input logic [31:0] enq_bits_badv_0,
    // input logic [31:0] enq_bits_paddr_0,

    input logic enq_valid_1,
    input logic [`EXCEPT_WIDTH-1:0] enq_bits_excep_1,
    input logic [31:0] enq_bits_pc_1,
    input logic [21:0] enq_bits_op_1,
    input logic [`FUNC_WIDTH-1:0] enq_bits_func_1,
    input logic [4:0] enq_bits_rd_1,
    input logic [`Preg_FL_Width-1:0] enq_bits_prd_1,
    input logic [`Preg_FL_Width-1:0] enq_bits_pprd_1,
    input logic enq_bits_rdVld_1,
    input logic [31:0] enq_bits_imm_1,
    input logic [`Preg_FL_Width-1:0] enq_bits_prj_1,
    input logic [`Preg_FL_Width-1:0] enq_bits_prk_1,
    input logic [31:0] enq_bits_inst_1,
    input logic [31:0] enq_bits_badv_1,
    // input logic [31:0] enq_bits_paddr_1,


    input logic enq_valid_2,
    input logic [`EXCEPT_WIDTH-1:0] enq_bits_excep_2,
    input logic [31:0] enq_bits_pc_2,
    input logic [21:0] enq_bits_op_2,
    input logic [`FUNC_WIDTH-1:0] enq_bits_func_2,
    input logic [4:0] enq_bits_rd_2,
    input logic [`Preg_FL_Width-1:0] enq_bits_prd_2,
    input logic [`Preg_FL_Width-1:0] enq_bits_pprd_2,
    input logic enq_bits_rdVld_2,
    input logic [31:0] enq_bits_imm_2,
    input logic [`Preg_FL_Width-1:0] enq_bits_prj_2,
    input logic [`Preg_FL_Width-1:0] enq_bits_prk_2,
    input logic [31:0] enq_bits_inst_2,
    input logic [31:0] enq_bits_badv_2,
    // input logic [31:0] enq_bits_paddr_2,

    // enqueue index signals
    output logic [13:0] enqIdx_0_offset,
    output logic [2:0] enqIdx_0_qidx,
    output logic enqIdx_0_high,
    output logic [13:0] enqIdx_1_offset,
    output logic [2:0] enqIdx_1_qidx,
    output logic enqIdx_1_high,
    output logic [13:0] enqIdx_2_offset,
    output logic [2:0] enqIdx_2_qidx,
    output logic enqIdx_2_high

);
logic deq_1_bits_complete;

logic counter_bit_0;
logic counter_bit_1;
logic counter_bit_2;

assign counter_bit_0 = enq_valid_0 | enq_valid_1 | enq_valid_2;
assign counter_bit_1 = (enq_valid_2 & enq_valid_1) | (enq_valid_2 & enq_valid_0) | (enq_valid_1 & enq_valid_0);
assign counter_bit_2 = enq_valid_0 & enq_valid_1 & enq_valid_2;
logic [`EXCEPT_WIDTH-1:0] excep_0; 
logic [`EXCEPT_WIDTH-1:0] excep_1;
logic [`EXCEPT_WIDTH-1:0] excep_2;
logic [31:0] pc_0;
logic [31:0] pc_1;
logic [31:0] pc_2;
logic [21:0] op_0;
logic [21:0] op_1;
logic [21:0] op_2;
logic [`FUNC_WIDTH-1:0] func_0;
logic [`FUNC_WIDTH-1:0] func_1;
logic [`FUNC_WIDTH-1:0] func_2;
logic [4:0] rd_0;
logic [4:0] rd_1;
logic [4:0] rd_2;
logic [`Preg_FL_Width-1:0] prd_0;
logic [`Preg_FL_Width-1:0] prd_1;
logic [`Preg_FL_Width-1:0] prd_2;
logic [`Preg_FL_Width-1:0] pprd_0;
logic [`Preg_FL_Width-1:0] pprd_1;
logic [`Preg_FL_Width-1:0] pprd_2;
logic rdVld_0;
logic rdVld_1;
logic rdVld_2;
logic [31:0] imm_0;
logic [31:0] imm_1;
logic [31:0] imm_2;
logic [`Preg_FL_Width-1:0] prj_0;
logic [`Preg_FL_Width-1:0] prj_1;
logic [`Preg_FL_Width-1:0] prj_2;
logic [`Preg_FL_Width-1:0] prk_0;
logic [`Preg_FL_Width-1:0] prk_1;
logic [`Preg_FL_Width-1:0] prk_2;

logic [31:0] inst_0;
logic [31:0] inst_1;
logic [31:0] inst_2;

logic [31:0] badv_0;
logic [31:0] badv_1;
logic [31:0] badv_2;

// logic [31:0] paddr_0;
// logic [31:0] paddr_1;
// logic [31:0] paddr_2;

assign badv_0 = enq_valid_0 ? enq_bits_badv_0 :
                enq_valid_1 ? enq_bits_badv_1 :
                enq_valid_2 ? enq_bits_badv_2 : 32'b0;
assign badv_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_badv_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_badv_2 : 32'b0;
assign badv_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_badv_2 : 32'b0;
// assign paddr_0 = enq_valid_0 ? enq_bits_paddr_0 :
//                 enq_valid_1 ? enq_bits_paddr_1 :
//                 enq_valid_2 ? enq_bits_paddr_2 : 32'b0;
// assign paddr_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_paddr_1 : 
//                 (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_paddr_2 : 32'b0;
// assign paddr_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_paddr_2 : 32'b0;


assign inst_0 = enq_valid_0 ? enq_bits_inst_0 :
                enq_valid_1 ? enq_bits_inst_1 :
                enq_valid_2 ? enq_bits_inst_2 : 32'b0;
assign inst_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_inst_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_inst_2 : 32'b0;
assign inst_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_inst_2 : 32'b0;


assign excep_0 = enq_valid_0 ? enq_bits_excep_0 :
                (enq_valid_1 ? enq_bits_excep_1 :
                (enq_valid_2 ? enq_bits_excep_2 : 7'b1111100));
assign excep_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_excep_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_excep_2 : 7'b1111100;

assign excep_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_excep_2 : 7'b1111100;

assign pc_0 = enq_valid_0 ? enq_bits_pc_0 :
                enq_valid_1 ? enq_bits_pc_1 :
                enq_valid_2 ? enq_bits_pc_2 : 32'b0;
assign pc_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_pc_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_pc_2 : 32'b0;
assign pc_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_pc_2 : 32'b0;

assign op_0 = enq_valid_0 ? enq_bits_op_0 :
                enq_valid_1 ? enq_bits_op_1 :
                enq_valid_2 ? enq_bits_op_2 : 22'b0;
assign op_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_op_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_op_2 : 22'b0;
assign op_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_op_2 : 22'b0;
assign func_0 = enq_valid_0 ? enq_bits_func_0 :
                enq_valid_1 ? enq_bits_func_1 :
                enq_valid_2 ? enq_bits_func_2 : `FUNC_WIDTH'b0;
assign func_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_func_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_func_2 : `FUNC_WIDTH'b0;
assign func_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_func_2 : `FUNC_WIDTH'b0;
assign rd_0 = enq_valid_0 ? enq_bits_rd_0 :
                enq_valid_1 ? enq_bits_rd_1 :
                enq_valid_2 ? enq_bits_rd_2 : 5'b0;
assign rd_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_rd_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_rd_2 : 5'b0;
assign rd_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_rd_2 : 5'b0;
assign prd_0 = enq_valid_0 ? enq_bits_prd_0 :
                enq_valid_1 ? enq_bits_prd_1 :
                enq_valid_2 ? enq_bits_prd_2 : `Preg_FL_Width'b0;
assign prd_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_prd_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_prd_2 : `Preg_FL_Width'b0;
assign prd_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_prd_2 : `Preg_FL_Width'b0;
assign pprd_0 = enq_valid_0 ? enq_bits_pprd_0 :
                enq_valid_1 ? enq_bits_pprd_1 :
                enq_valid_2 ? enq_bits_pprd_2 : `Preg_FL_Width'b0;
assign pprd_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_pprd_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_pprd_2 : `Preg_FL_Width'b0;
assign pprd_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_pprd_2 : `Preg_FL_Width'b0;
assign rdVld_0 = enq_valid_0 ? enq_bits_rdVld_0 :
                enq_valid_1 ? enq_bits_rdVld_1 :
                enq_valid_2 ? enq_bits_rdVld_2 : 1'b0;
assign rdVld_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_rdVld_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_rdVld_2 : 1'b0;
assign rdVld_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_rdVld_2 : 1'b0;

assign imm_0 = enq_valid_0 ? enq_bits_imm_0 :
                enq_valid_1 ? enq_bits_imm_1 :
                enq_valid_2 ? enq_bits_imm_2 : 32'b0;
assign imm_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_imm_1 :
              (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_imm_2 : 32'b0;
assign imm_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_imm_2 : 32'b0;

assign prj_0 = enq_valid_0 ? enq_bits_prj_0 :
                enq_valid_1 ? enq_bits_prj_1 :
                enq_valid_2 ? enq_bits_prj_2 : `Preg_FL_Width'b0;
assign prj_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_prj_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_prj_2 : `Preg_FL_Width'b0;
assign prj_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_prj_2 : `Preg_FL_Width'b0;
assign prk_0 = enq_valid_0 ? enq_bits_prk_0 :
                enq_valid_1 ? enq_bits_prk_1 :
                enq_valid_2 ? enq_bits_prk_2 : `Preg_FL_Width'b0;
assign prk_1 = (enq_valid_0 & enq_valid_1) ? enq_bits_prk_1 :
                (enq_valid_2 & (enq_valid_1 | enq_valid_0)) ? enq_bits_prk_2 : `Preg_FL_Width'b0;
assign prk_2 = (enq_valid_0 & enq_valid_1 & enq_valid_2) ? enq_bits_prk_2 : `Preg_FL_Width'b0;


logic deq_0_bits_nxtCmtEn;
logic rob_deq_0_valid;
logic rob_deq_1_valid;

assign deq_0_valid = deq_0_bits_complete & rob_deq_0_valid & ~idle_reg & ~flush;     //完成+能够出队
assign deq_1_valid = ~has_int_or_excp_0 & rob_deq_1_valid & deq_1_bits_complete & deq_0_bits_complete & deq_0_bits_nxtCmtEn & ~idle_reg & ~flush;   //完成+能够出队+上一条允许



Clusterrob  Clusterrob_inst (
    .clock(clock),
    .reset(reset),
    .io_flush(flush),

    // enqueue signals
    .io_enq_valid_0(counter_bit_0),
    .io_enq_valid_1(counter_bit_1),
    .io_enq_valid_2(counter_bit_2),
    .io_enq_ready(enq_ready),
    .io_enq_bits_excep_0(excep_0),
    .io_enq_bits_excep_1(excep_1),
    .io_enq_bits_excep_2(excep_2),
    .io_enq_bits_pc_0(pc_0),
    .io_enq_bits_pc_1(pc_1),
    .io_enq_bits_pc_2(pc_2),
    .io_enq_bits_op_0(op_0),
    .io_enq_bits_op_1(op_1),
    .io_enq_bits_op_2(op_2),
    .io_enq_bits_func_0(func_0),
    .io_enq_bits_func_1(func_1),
    .io_enq_bits_func_2(func_2),
    .io_enq_bits_rdVld_0(rdVld_0),
    .io_enq_bits_rdVld_1(rdVld_1),
    .io_enq_bits_rdVld_2(rdVld_2),
    .io_enq_bits_rd_0(rd_0),
    .io_enq_bits_rd_1(rd_1),
    .io_enq_bits_rd_2(rd_2),
    .io_enq_bits_preg_0(prd_0),
    .io_enq_bits_preg_1(prd_1),
    .io_enq_bits_preg_2(prd_2),
    .io_enq_bits_Opreg_0(pprd_0),
    .io_enq_bits_Opreg_1(pprd_1),
    .io_enq_bits_Opreg_2(pprd_2),
    .io_enq_bits_imm_0(imm_0),
    .io_enq_bits_imm_1(imm_1),
    .io_enq_bits_imm_2(imm_2),
    .io_enq_bits_prj_0(prj_0),
    .io_enq_bits_prj_1(prj_1),
    .io_enq_bits_prj_2(prj_2),
    .io_enq_bits_prk_0(prk_0),
    .io_enq_bits_prk_1(prk_1),
    .io_enq_bits_prk_2(prk_2),
    .io_enq_bits_inst_0(inst_0),
    .io_enq_bits_inst_1(inst_1),
    .io_enq_bits_inst_2(inst_2),
    .io_enq_bits_badv_0(badv_0),
    .io_enq_bits_badv_1(badv_1),
    .io_enq_bits_badv_2(badv_2),
    // .io_enq_bits_paddr_0(paddr_0),
    // .io_enq_bits_paddr_1(paddr_1),
    // .io_enq_bits_paddr_2(paddr_2),
    .io_enqIdx_0_offset(enqIdx_0_offset),
    .io_enqIdx_0_qidx(enqIdx_0_qidx),
    .io_enqIdx_0_high(enqIdx_0_high),
    .io_enqIdx_1_offset(enqIdx_1_offset),
    .io_enqIdx_1_qidx(enqIdx_1_qidx),
    .io_enqIdx_1_high(enqIdx_1_high),
    .io_enqIdx_2_offset(enqIdx_2_offset),
    .io_enqIdx_2_qidx(enqIdx_2_qidx),
    .io_enqIdx_2_high(enqIdx_2_high),

    // deq signals
    .io_deq_0_ready(deq_0_valid),   //input : allowed to retire
    .io_deq_0_valid(rob_deq_0_valid),
    .io_deq_0_bits_rdVld(deq_0_bits_rdVld),
    .io_deq_0_bits_rd(deq_0_bits_rd),
    .io_deq_0_bits_excep(deq_0_bits_excep),
    .io_deq_0_bits_prd(deq_0_bits_prd),
    .io_deq_0_bits_pprd(deq_0_bits_pprd),
    .io_deq_0_bits_pc(deq_0_bits_pc),
    .io_deq_0_bits_op(deq_0_bits_op),
    .io_deq_0_bits_func(deq_0_bits_func),
    .io_deq_0_bits_imm(deq_0_bits_imm),
    .io_deq_0_bits_prj(deq_0_bits_prj),
    .io_deq_0_bits_prk(deq_0_bits_prk),
    .io_deq_bits_0_complete(deq_0_bits_complete),
    .io_deq_bits_0_nxtCmtEn(deq_0_bits_nxtCmtEn),
    .io_wen_cmt_0(wen_0_cmt),    // write enable for commit 0
    .io_wdata_cmt_0_complete(wen_0_cmt_complete),
    .io_wdata_cmt_0_nxtCmtEn(wen_0_cmt_nxtCmtEn),
    .io_deq_0_hptr(deq_0_hptr),
    .io_deq_0_qidx(deq_0_qidx),
    .io_eptyn(io_eptyn),
    .io_deq_0_bits_badv(deq_0_bits_badv),
    .io_deq_0_bits_inst(deq_0_bits_inst),
    // .io_deq_0_bits_paddr(deq_0_bits_paddr),

    .io_deq_1_ready(deq_1_valid),   //input : allowed to retire
    .io_deq_1_valid(rob_deq_1_valid),
    .io_deq_1_bits_rdVld(deq_1_bits_rdVld),
    .io_deq_1_bits_rd(deq_1_bits_rd),
    .io_deq_1_bits_excep(deq_1_bits_excep),
    .io_deq_1_bits_prd(deq_1_bits_prd),
    .io_deq_1_bits_pprd(deq_1_bits_pprd),
    .io_deq_1_bits_pc(deq_1_bits_pc),
    .io_deq_1_bits_op(deq_1_bits_op),
    .io_deq_1_bits_func(deq_1_bits_func),
    .io_deq_1_bits_imm(deq_1_bits_imm),
    .io_deq_1_bits_prj(deq_1_bits_prj),
    .io_deq_1_bits_prk(deq_1_bits_prk),
    .io_deq_bits_1_complete(deq_1_bits_complete),
    // .io_wen_1_cmt(wen_1_cmt),    // write enable for commit 1
    // .io_wdata_cmt_1_complete(wen_1_cmt_complete),
    // .io_wdata_cmt_1_nxtCmtEn(wen_1_cmt_nxtCmtEn),
    .io_deq_1_hptr(deq_1_hptr),
    .io_deq_1_qidx(deq_1_qidx),
    .io_deq_1_bits_inst(deq_1_bits_inst),
    // TODO: 3. ClusterRob添加输出端口deq_1_bits_badv
    .io_deq_1_bits_badv(deq_1_bits_badv),

    .io_widx_0_offset(widx_0_offset),
    .io_widx_0_qidx(widx_0_qidx),
    .io_widx_1_offset(widx_1_offset),
    .io_widx_1_qidx(widx_1_qidx),
    .io_widx_2_offset(widx_2_offset),
    .io_widx_2_qidx(widx_2_qidx),
    .io_widx_3_offset(widx_3_offset),
    .io_widx_3_qidx(widx_3_qidx),
    .io_widx_4_offset(widx_4_offset),
    .io_widx_4_qidx(widx_4_qidx),
    .io_widx_5_offset(widx_5_offset),
    .io_widx_5_qidx(widx_5_qidx),

    .io_wen_0(wen_0),
    .io_wen_1(wen_1),
    .io_wen_2(wen_2),
    .io_wen_3(wen_3),
    .io_wen_4(wen_4),
    .io_wen_5(wen_5),
    .io_wdata_0_complete(wdata_0_complete),
    .io_wdata_0_nxtCmtEn(wdata_0_nxtCmtEn),
    .io_wdata_1_complete(wdata_1_complete),
    .io_wdata_1_nxtCmtEn(wdata_1_nxtCmtEn),
    .io_wdata_2_complete(wdata_2_complete),
    .io_wdata_2_nxtCmtEn(wdata_2_nxtCmtEn),
    .io_wdata_3_complete(wdata_3_complete),
    .io_wdata_3_nxtCmtEn(wdata_3_nxtCmtEn),
    .io_wdata_4_complete(wdata_4_complete),
    .io_wdata_4_nxtCmtEn(wdata_4_nxtCmtEn),
    .io_wdata_5_excep(io_wdata_5_excep),
    .io_wdata_5_complete(wdata_5_complete),
    .io_wdata_5_nxtCmtEn(wdata_5_nxtCmtEn),
    .io_wdata_5_badv(wdata_5_badv),
    // .bke_rob_wen_badv(bke_rob_wen_badv),
    // .io_wdata_5_paddr(wdata_5_paddr),
    .cmt_pass_mul(cmt_pass_mul),
    .cmt_pass_ls(cmt_pass_ls)
    // TODO: 4. 添加paddr输入端口，io_wdata_5_vaddr
    `ifdef DIFFTEST_EN
    ,
    .io_wdata_5_vaddr(io_wdata_5_vaddr)
    `endif
  

  );

endmodule
