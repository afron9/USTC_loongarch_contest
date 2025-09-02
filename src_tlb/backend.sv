`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/16 15:22:27
// Design Name: 
// Module Name: backend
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

module backend(

// general signals
    input logic clock,
    input logic reset,
    input logic bke_flush_0,
    input logic bke_flush_1,
    input logic bke_flush_2,
    input logic bke_flush_3,
    input logic bke_flush_4,
    input logic bke_flush_5,

    output logic alu_ready,
    output logic mul_ready,
    output logic branch_ready,
    output logic ld_st_ready,

    input logic alu_0_req,
    input logic alu_1_req,
    input logic alu_2_req,
    input logic mul_0_req,
    input logic mul_1_req,
    input logic mul_2_req,
    input logic branch_0_req,
    input logic branch_1_req,
    input logic branch_2_req,
    input logic ld_st_0_req,
    input logic ld_st_1_req,
    input logic ld_st_2_req,

    input logic [31:0] dsp_bke_pc_0,
    input logic [31:0] dsp_bke_pc_1,
    input logic [31:0] dsp_bke_pc_2,

    input logic [21:0] dsp_bke_op_0,
    input logic [21:0] dsp_bke_op_1,
    input logic [21:0] dsp_bke_op_2,

    input logic [`FUNC_WIDTH-1:0] dsp_bke_func_0,
    input logic [`FUNC_WIDTH-1:0] dsp_bke_func_1,
    input logic [`FUNC_WIDTH-1:0] dsp_bke_func_2,

    input logic [31:0] dsp_bke_imm_0,
    input logic [31:0] dsp_bke_imm_1,
    input logic [31:0] dsp_bke_imm_2,

    input logic dsp_bke_rdVld_0,
    input logic dsp_bke_rdVld_1,
    input logic dsp_bke_rdVld_2,

    input logic dsp_bke_rjVld_0,
    input logic dsp_bke_rjVld_1,
    input logic dsp_bke_rjVld_2,

    input logic [`Preg_FL_Width-1:0] dsp_bke_prj_0,
    input logic [`Preg_FL_Width-1:0] dsp_bke_prj_1,
    input logic [`Preg_FL_Width-1:0] dsp_bke_prj_2,

    input logic [`Preg_FL_Width-1:0] dsp_bke_prk_0,
    input logic [`Preg_FL_Width-1:0] dsp_bke_prk_1,
    input logic [`Preg_FL_Width-1:0] dsp_bke_prk_2,

    input logic dsp_bke_rkVld_0,
    input logic dsp_bke_rkVld_1,
    input logic dsp_bke_rkVld_2,

    input logic [`Preg_FL_Width-1:0] dsp_bke_prd_0,
    input logic [`Preg_FL_Width-1:0] dsp_bke_prd_1,
    input logic [`Preg_FL_Width-1:0] dsp_bke_prd_2,

    input logic prj_0_ready,
    input logic prj_1_ready,
    input logic prj_2_ready,

    input logic prk_0_ready,
    input logic prk_1_ready,
    input logic prk_2_ready,

    input logic [2:0] prj_0_lpv,
    input logic [2:0] prj_1_lpv,
    input logic [2:0] prj_2_lpv,

    input logic [2:0] prk_0_lpv,
    input logic [2:0] prk_1_lpv,
    input logic [2:0] prk_2_lpv,

    input logic [13:0] dsp_bke_robIdx_offset_0,
    input logic [13:0] dsp_bke_robIdx_offset_1,
    input logic [13:0] dsp_bke_robIdx_offset_2,

    input logic [2:0] dsp_bke_robIdx_qidx_0,
    input logic [2:0] dsp_bke_robIdx_qidx_1,
    input logic [2:0] dsp_bke_robIdx_qidx_2,

    input logic dsp_bke_robIdx_high_0,
    input logic dsp_bke_robIdx_high_1,
    input logic dsp_bke_robIdx_high_2,

    input logic [5:0] dsp_bke_bdbIdx_offset_0,
    input logic [5:0] dsp_bke_bdbIdx_offset_1,
    input logic [5:0] dsp_bke_bdbIdx_offset_2,

    input logic [2:0] dsp_bke_bdbIdx_qidx_0,
    input logic [2:0] dsp_bke_bdbIdx_qidx_1,
    input logic [2:0] dsp_bke_bdbIdx_qidx_2,

    output logic [`Preg_FL_Width-1:0] wakebus_0_prd,
    output logic [2:0] wakebus_0_lpv,
    output logic [`Preg_FL_Width-1:0] wakebus_1_prd,
    output logic [2:0] wakebus_1_lpv,
    output logic [`Preg_FL_Width-1:0] wakebus_2_prd,
    output logic [2:0] wakebus_2_lpv,
    output logic [`Preg_FL_Width-1:0] wakebus_3_prd,
    output logic [2:0] wakebus_3_lpv,
    output logic [`Preg_FL_Width-1:0] wakebus_4_prd,
    output logic [`Preg_FL_Width-1:0] wakebus_5_prd,

    // commit signals
    output logic [13:0] cmt_robIdx_offset_0,
    output logic [13:0] cmt_robIdx_offset_1,
    output logic [13:0] cmt_robIdx_offset_2,
    output logic [13:0] cmt_robIdx_offset_3,
    output logic [13:0] cmt_robIdx_offset_4,
    output logic [13:0] cmt_robIdx_offset_5,
    output logic [2:0] cmt_robIdx_qidx_0,
    output logic [2:0] cmt_robIdx_qidx_1,
    output logic [2:0] cmt_robIdx_qidx_2,
    output logic [2:0] cmt_robIdx_qidx_3,
    output logic [2:0] cmt_robIdx_qidx_4,
    output logic [2:0] cmt_robIdx_qidx_5,
    output logic cmt_wen_0,
    output logic cmt_wen_1,
    output logic cmt_wen_2,
    output logic cmt_wen_3,
    output logic cmt_wen_4,
    output logic cmt_wen_5,
    output logic cmt_wdata_complete_0,
    output logic cmt_wdata_complete_1,
    output logic cmt_wdata_complete_2,
    output logic cmt_wdata_complete_3,
    output logic cmt_wdata_complete_4,
    output logic cmt_wdata_complete_5,
    output logic cmt_wdata_nxtCmtEn_0,
    output logic cmt_wdata_nxtCmtEn_1,
    output logic cmt_wdata_nxtCmtEn_2,
    output logic cmt_wdata_nxtCmtEn_3,
    output logic cmt_wdata_nxtCmtEn_4,
    output logic cmt_wdata_nxtCmtEn_5,
    output logic [`EXCEPT_WIDTH-1:0] cmt_except_5,
    output logic [31:0] cmt_badv_5,
 
    // output logic cmt_badv_wen,
    output logic cmt_pass_mul,
    output logic cmt_pass_ls,

    // csr instruction execution ports
    input logic [`Preg_FL_Width-1:0] cmt_rf_prj_6,
    input logic [`Preg_FL_Width-1:0] cmt_rf_prk_6,
    input logic [`Preg_FL_Width-1:0] cmt_rf_prd_6,
    input logic cmt_rf_rdVld_6,
    output logic [31:0] cmt_rf_prjdata_6,
    output logic [31:0] cmt_rf_prkdata_6,
    input logic [31:0] cmt_rf_prddata_6,

    // branch signals
    output logic [5:0] rf_bdb_ridx_offset,
    output logic [2:0] rf_bdb_ridx_qidx,
    input logic [31:0] rf_bdb_rdata_offset,
    output logic [5:0] cmt_bdb_widx_offset_3,
    output logic [2:0] cmt_bdb_widx_qidx_3,
    output logic cmt_bdb_wen_3,
    output logic [31:0] cmt_bdb_wdata_offset_3,
    output logic cmt_bdb_wdata_jumpEn_3,
    output logic cmt_bdb_wdata_predFail_3,

    // cache signals
    input logic dcache_miss_0,
    input logic dcache_miss_1,
    input logic stfulln,
    input logic rdata_valid,
    input logic [31:0] rdata,
    output logic [31:0] vaddr,
    output logic [31:0] wdata,
    input logic rply,
    output logic [21:0] mem_op,
    output logic [`FUNC_WIDTH-1:0] mem_func,
    output logic [13:0] mem_robIdx_offset,
    output logic [2:0] mem_robIdx_qidx,
    output logic mem_islatest,
    output logic mem_valid,
    input logic [`EXCEPT_WIDTH-1:0] mem_except,
    input logic st_finish,
    `ifdef DIFFTEST_EN
    input logic [31:0] badv_in,
    `endif
    
    // input logic badv_enable,

    // cpucfg
    output logic [13:0] cpucfg_addr0,
    input logic [31:0] cpucfg_data0,
    output logic [13:0] cpucfg_addr1,
    input logic [31:0] cpucfg_data1,
    output logic [13:0] cpucfg_addr2,
    input logic [31:0] cpucfg_data2,

    // debug signals
    input logic [`Preg_FL_Width-1:0] debug0_rf_num,
    input logic [`Preg_FL_Width-1:0] debug1_rf_num,
    output logic [31:0] debug0_rf_data,
    output logic [31:0] debug1_rf_data

    `ifdef DIFFTEST_EN
    ,
    output logic [31:0] pregs[0:67] // 
       // TODO: 1. 添加vaddr端口output
    ,
    output [31:0] cmt_vaddr_5
    `endif

    );
    logic fulln;
    logic mul_fulln;

    logic alu_enq_0_valid;
    logic alu_enq_1_valid;
    logic alu_enq_2_valid;

    logic [31:0] alu_enq_0_pc;
    logic [31:0] alu_enq_1_pc;
    logic [31:0] alu_enq_2_pc;

    logic [21:0] alu_enq_0_op;
    logic [21:0] alu_enq_1_op;
    logic [21:0] alu_enq_2_op;

    logic [`FUNC_WIDTH-1:0] alu_enq_0_func;
    logic [`FUNC_WIDTH-1:0] alu_enq_1_func;
    logic [`FUNC_WIDTH-1:0] alu_enq_2_func;

    logic [31:0] alu_enq_0_imm;
    logic [31:0] alu_enq_1_imm;
    logic [31:0] alu_enq_2_imm;

    logic alu_enq_0_rdVld;
    logic alu_enq_1_rdVld;
    logic alu_enq_2_rdVld;

    logic [`Preg_FL_Width-1:0] alu_enq_0_prd;
    logic [`Preg_FL_Width-1:0] alu_enq_1_prd;
    logic [`Preg_FL_Width-1:0] alu_enq_2_prd;

    logic alu_enq_0_rjVld;
    logic alu_enq_1_rjVld;
    logic alu_enq_2_rjVld;

    logic alu_enq_0_rjRdy;
    logic alu_enq_1_rjRdy;
    logic alu_enq_2_rjRdy;

    logic [2:0] alu_enq_0_rjlpv;
    logic [2:0] alu_enq_1_rjlpv;
    logic [2:0] alu_enq_2_rjlpv;

    logic [`Preg_FL_Width-1:0] alu_enq_0_prj;
    logic [`Preg_FL_Width-1:0] alu_enq_1_prj;
    logic [`Preg_FL_Width-1:0] alu_enq_2_prj;

    logic alu_enq_0_rkVld;
    logic alu_enq_1_rkVld;
    logic alu_enq_2_rkVld;

    logic alu_enq_0_rkRdy;
    logic alu_enq_1_rkRdy;
    logic alu_enq_2_rkRdy;

    logic [2:0] alu_enq_0_rklpv;
    logic [2:0] alu_enq_1_rklpv;
    logic [2:0] alu_enq_2_rklpv;

    logic [`Preg_FL_Width-1:0] alu_enq_0_prk;
    logic [`Preg_FL_Width-1:0] alu_enq_1_prk;
    logic [`Preg_FL_Width-1:0] alu_enq_2_prk;

    logic [13:0] alu_enq_0_robIdx_offset;
    logic [13:0] alu_enq_1_robIdx_offset;
    logic [13:0] alu_enq_2_robIdx_offset;

    logic [2:0] alu_enq_0_robIdx_qidx;
    logic [2:0] alu_enq_1_robIdx_qidx;
    logic [2:0] alu_enq_2_robIdx_qidx;

    logic alu_enq_0_robIdx_high;
    logic alu_enq_1_robIdx_high;
    logic alu_enq_2_robIdx_high;

    assign alu_enq_0_valid = alu_0_req | alu_1_req | alu_2_req;
    assign alu_enq_1_valid = (alu_2_req & alu_1_req) | (alu_2_req & alu_0_req) | (alu_1_req & alu_0_req);
    assign alu_enq_2_valid = alu_2_req & alu_1_req & alu_0_req;
// 1
    assign alu_enq_0_pc = alu_0_req ? dsp_bke_pc_0 :
                          (~alu_0_req & alu_1_req) ? dsp_bke_pc_1 :
                          (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_pc_2 : 32'h0;

    assign alu_enq_1_pc = (alu_0_req & alu_1_req) ? dsp_bke_pc_1:
                          ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_pc_2 : 32'h0;

    assign alu_enq_2_pc = alu_2_req & alu_1_req & alu_0_req ? dsp_bke_pc_2 : 32'h0;
// 2
    assign alu_enq_0_op = alu_0_req ? dsp_bke_op_0 :
                          (~alu_0_req & alu_1_req) ? dsp_bke_op_1 :
                          (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_op_2 : 22'h0;
    assign alu_enq_1_op = (alu_0_req & alu_1_req) ? dsp_bke_op_1 :
                          ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_op_2 : 22'h0;
    assign alu_enq_2_op = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_op_2 : 22'h0;
// 3
    assign alu_enq_0_func = alu_0_req ? dsp_bke_func_0 :
                            (~alu_0_req & alu_1_req) ? dsp_bke_func_1 :
                            (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_func_2 : `FUNC_WIDTH'h0;
    assign alu_enq_1_func = (alu_0_req & alu_1_req) ? dsp_bke_func_1 :
                            ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_func_2 : `FUNC_WIDTH'h0;
    assign alu_enq_2_func = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_func_2 : `FUNC_WIDTH'h0;
// 4
    assign alu_enq_0_imm = alu_0_req ? dsp_bke_imm_0 :
                            (~alu_0_req & alu_1_req) ? dsp_bke_imm_1 :
                            (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_imm_2 : 32'h0;      

    assign alu_enq_1_imm = (alu_0_req & alu_1_req) ? dsp_bke_imm_1 :
                            ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_imm_2 : 32'h0;

    
    assign alu_enq_2_imm = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_imm_2 : 32'h0;
// 5
    assign alu_enq_0_rdVld = alu_0_req ? dsp_bke_rdVld_0 :
                              (~alu_0_req & alu_1_req) ? dsp_bke_rdVld_1 :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_rdVld_2 : 1'b0;
    assign alu_enq_1_rdVld = (alu_0_req & alu_1_req) ? dsp_bke_rdVld_1 :
                              ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_rdVld_2 : 1'b0;


    assign alu_enq_2_rdVld = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_rdVld_2 : 1'b0;
// 6
    assign alu_enq_0_prd = alu_0_req ? dsp_bke_prd_0 :
                            (~alu_0_req & alu_1_req) ? dsp_bke_prd_1 :
                            (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'h0;

    assign alu_enq_1_prd = (alu_0_req & alu_1_req) ? dsp_bke_prd_1 :
                            ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'h0;

    assign alu_enq_2_prd = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'h0;

    // 7
    assign alu_enq_0_rjVld = alu_0_req ? dsp_bke_rjVld_0 :
                              (~alu_0_req & alu_1_req) ? dsp_bke_rjVld_1 :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_rjVld_2 : 1'b0;

    assign alu_enq_1_rjVld = (alu_0_req & alu_1_req) ? dsp_bke_rjVld_1 :
                              ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_rjVld_2 : 1'b0;

    assign alu_enq_2_rjVld = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_rjVld_2 : 1'b0;

    // 8
    assign alu_enq_0_rjRdy = alu_0_req ? prj_0_ready :
                              (~alu_0_req & alu_1_req) ? prj_1_ready :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? prj_2_ready : 1'b0;

    assign alu_enq_1_rjRdy = (alu_0_req & alu_1_req) ? prj_1_ready :
                              ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? prj_2_ready : 1'b0;

    assign alu_enq_2_rjRdy = (alu_0_req & alu_1_req & alu_2_req) ? prj_2_ready : 1'b0;
  // 9
    assign alu_enq_0_rjlpv = alu_0_req ? prj_0_lpv :
                              (~alu_0_req & alu_1_req) ? prj_1_lpv :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? prj_2_lpv : 3'b0;

    assign alu_enq_1_rjlpv = (alu_0_req & alu_1_req) ? prj_1_lpv :
                              ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? prj_2_lpv : 3'b0;

    assign alu_enq_2_rjlpv = (alu_0_req & alu_1_req & alu_2_req) ? prj_2_lpv : 3'b0;
  // 10
    assign alu_enq_0_prj = alu_0_req ? dsp_bke_prj_0 :
                              (~alu_0_req & alu_1_req) ? dsp_bke_prj_1 :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'h0;
    assign alu_enq_1_prj = (alu_0_req & alu_1_req) ? dsp_bke_prj_1 :
                            ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'h0;
    assign alu_enq_2_prj = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'h0;

  // 11
    assign alu_enq_0_rkVld = alu_0_req ? dsp_bke_rkVld_0 :
                              (~alu_0_req & alu_1_req) ? dsp_bke_rkVld_1 :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_rkVld_2 : 1'b0;
    assign alu_enq_1_rkVld = (alu_0_req & alu_1_req) ? dsp_bke_rkVld_1 :
                              ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_rkVld_2 : 1'b0;
    assign alu_enq_2_rkVld = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_rkVld_2 : 1'b0;

    // 12
    assign alu_enq_0_rkRdy = alu_0_req ? prk_0_ready :
                              (~alu_0_req & alu_1_req) ? prk_1_ready :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? prk_2_ready : 1'b0;
    assign alu_enq_1_rkRdy = (alu_0_req & alu_1_req) ? prk_1_ready :
                              ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? prk_2_ready : 1'b0;
    assign alu_enq_2_rkRdy = (alu_0_req & alu_1_req & alu_2_req) ? prk_2_ready : 1'b0;

    // 13
    assign alu_enq_0_rklpv = alu_0_req ? prk_0_lpv :
                              (~alu_0_req & alu_1_req) ? prk_1_lpv :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? prk_2_lpv : 3'b0;
    assign alu_enq_1_rklpv = (alu_0_req & alu_1_req) ? prk_1_lpv :
                              ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? prk_2_lpv : 3'b0;
    assign alu_enq_2_rklpv = (alu_0_req & alu_1_req & alu_2_req) ? prk_2_lpv : 3'b0;
    // 14
    assign alu_enq_0_prk = alu_0_req ? dsp_bke_prk_0 :
                              (~alu_0_req & alu_1_req) ? dsp_bke_prk_1 :
                              (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'h0;

    assign alu_enq_1_prk = (alu_0_req & alu_1_req) ? dsp_bke_prk_1 :
                            ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'h0;
    assign alu_enq_2_prk = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'h0;
    // 15
    assign alu_enq_0_robIdx_offset = alu_0_req ? dsp_bke_robIdx_offset_0 :
                                      (~alu_0_req & alu_1_req) ? dsp_bke_robIdx_offset_1 :
                                      (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_robIdx_offset_2 : 14'h0;
    assign alu_enq_1_robIdx_offset = (alu_0_req & alu_1_req) ? dsp_bke_robIdx_offset_1 :
                                      ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_robIdx_offset_2 : 14'h0;
    assign alu_enq_2_robIdx_offset = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_robIdx_offset_2 : 14'h0;

    // 16
    assign alu_enq_0_robIdx_qidx = alu_0_req ? dsp_bke_robIdx_qidx_0 :
                                    (~alu_0_req & alu_1_req) ? dsp_bke_robIdx_qidx_1 :
                                    (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b000;
    assign alu_enq_1_robIdx_qidx = (alu_0_req & alu_1_req) ? dsp_bke_robIdx_qidx_1 :
                                    ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b000;
    assign alu_enq_2_robIdx_qidx = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b000;

    // 17
    assign alu_enq_0_robIdx_high = alu_0_req ? dsp_bke_robIdx_high_0 :
                                  (~alu_0_req & alu_1_req) ? dsp_bke_robIdx_high_1 :
                                  (~alu_0_req & ~alu_1_req & alu_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;
    assign alu_enq_1_robIdx_high = (alu_0_req & alu_1_req) ? dsp_bke_robIdx_high_1 :
                                  ((alu_0_req & ~alu_1_req | ~alu_0_req & alu_1_req) & alu_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;
    assign alu_enq_2_robIdx_high = (alu_0_req & alu_1_req & alu_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;
                          

    // alu deq signals
    logic alu_deq_0_valid;
    logic alu_deq_1_valid;
    logic alu_deq_2_valid;

    logic [31:0] alu_deq_0_pc;
    logic [31:0] alu_deq_1_pc;
    logic [31:0] alu_deq_2_pc;

    logic [21:0] alu_deq_0_op;
    logic [21:0] alu_deq_1_op;
    logic [21:0] alu_deq_2_op;

    logic [`FUNC_WIDTH-1:0] alu_deq_0_func;
    logic [`FUNC_WIDTH-1:0] alu_deq_1_func;
    logic [`FUNC_WIDTH-1:0] alu_deq_2_func;

    logic [31:0] alu_deq_0_imm;
    logic [31:0] alu_deq_1_imm;
    logic [31:0] alu_deq_2_imm;

    logic alu_deq_0_rdVld;
    logic alu_deq_1_rdVld;
    logic alu_deq_2_rdVld;

    logic [`Preg_FL_Width-1:0] alu_deq_0_prd;
    logic [`Preg_FL_Width-1:0] alu_deq_1_prd;
    logic [`Preg_FL_Width-1:0] alu_deq_2_prd;

    logic [`Preg_FL_Width-1:0] alu_deq_0_prj;
    logic [`Preg_FL_Width-1:0] alu_deq_1_prj;
    logic [`Preg_FL_Width-1:0] alu_deq_2_prj;

    logic [`Preg_FL_Width-1:0] alu_deq_0_prk;
    logic [`Preg_FL_Width-1:0] alu_deq_1_prk;
    logic [`Preg_FL_Width-1:0] alu_deq_2_prk;

    logic [2:0] alu_deq_0_prjlpv;
    logic [2:0] alu_deq_1_prjlpv;
    logic [2:0] alu_deq_2_prjlpv;

    logic [2:0] alu_deq_0_prklpv;
    logic [2:0] alu_deq_1_prklpv;
    logic [2:0] alu_deq_2_prklpv;

    logic [13:0] alu_deq_0_robIdx_offset;
    logic [13:0] alu_deq_1_robIdx_offset;
    logic [13:0] alu_deq_2_robIdx_offset;

    logic [2:0] alu_deq_0_robIdx_qidx;
    logic [2:0] alu_deq_1_robIdx_qidx;
    logic [2:0] alu_deq_2_robIdx_qidx;

    // alu regfile signals
    logic [`Preg_FL_Width-1:0] rf_prj_0;
    logic [`Preg_FL_Width-1:0] rf_prj_1;
    logic [`Preg_FL_Width-1:0] rf_prj_2;
    logic [`Preg_FL_Width-1:0] rf_prk_0;
    logic [`Preg_FL_Width-1:0] rf_prk_1;
    logic [`Preg_FL_Width-1:0] rf_prk_2;
    logic [31:0] rf_prjdata_0;
    logic [31:0] rf_prjdata_1;
    logic [31:0] rf_prjdata_2;
    logic [31:0] rf_prkdata_0;
    logic [31:0] rf_prkdata_1;
    logic [31:0] rf_prkdata_2;
    logic [`Preg_FL_Width-1:0] rf_prd_0;
    logic [`Preg_FL_Width-1:0] rf_prd_1;
    logic [`Preg_FL_Width-1:0] rf_prd_2;
    logic rf_rdVld_0;
    logic rf_rdVld_1;
    logic rf_rdVld_2;

    logic [31:0] rf_prddata_0;
    logic [31:0] rf_prddata_1;
    logic [31:0] rf_prddata_2;

    // alu forwarding signals
    logic [`Preg_FL_Width-1:0] fwd_prj_0;
    logic [`Preg_FL_Width-1:0] fwd_prj_1;
    logic [`Preg_FL_Width-1:0] fwd_prj_2;
    logic [`Preg_FL_Width-1:0] fwd_prk_0;
    logic [`Preg_FL_Width-1:0] fwd_prk_1;
    logic [`Preg_FL_Width-1:0] fwd_prk_2;
    logic [31:0] fwd_prjdata_0;
    logic [31:0] fwd_prjdata_1;
    logic [31:0] fwd_prjdata_2;
    logic [31:0] fwd_prkdata_0;
    logic [31:0] fwd_prkdata_1;
    logic [31:0] fwd_prkdata_2;
    logic [`Preg_FL_Width-1:0] fwd_prd_0;
    logic [`Preg_FL_Width-1:0] fwd_prd_1;
    logic [`Preg_FL_Width-1:0] fwd_prd_2;
    logic fwd_rdVld_0;
    logic fwd_rdVld_1;
    logic fwd_rdVld_2;
    logic [31:0] fwd_prddata_0;
    logic [31:0] fwd_prddata_1;
    logic [31:0] fwd_prddata_2;

    IssueQueue  IssueQueue_inst (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_0),


    .alu_enq_ready(alu_ready),
    .alu_enq_0_valid(alu_enq_0_valid),
    .alu_enq_0_pc(alu_enq_0_pc),
    .alu_enq_0_op(alu_enq_0_op),
    .alu_enq_0_func(alu_enq_0_func),
    .alu_enq_0_imm(alu_enq_0_imm),
    .alu_enq_0_rdVld(alu_enq_0_rdVld),
    .alu_enq_0_prd(alu_enq_0_prd),
    .alu_enq_0_rjVld(alu_enq_0_rjVld),
    .alu_enq_0_rjRdy(alu_enq_0_rjRdy),
    .alu_enq_0_rjlpv(alu_enq_0_rjlpv),
    .alu_enq_0_prj(alu_enq_0_prj),
    .alu_enq_0_rkVld(alu_enq_0_rkVld),
    .alu_enq_0_rkRdy(alu_enq_0_rkRdy),
    .alu_enq_0_rklpv(alu_enq_0_rklpv),
    .alu_enq_0_prk(alu_enq_0_prk),
    .alu_enq_0_robIdx_offset(alu_enq_0_robIdx_offset),
    .alu_enq_0_robIdx_qidx(alu_enq_0_robIdx_qidx),
    .alu_enq_0_robIdx_high(alu_enq_0_robIdx_high),
    // .alu_enq_0_bdbIdx_offset(alu_enq_0_bdbIdx_offset),
    // .alu_enq_0_bdbIdx_qidx(alu_enq_0_bdbIdx_qidx),

    .alu_enq_1_valid(alu_enq_1_valid),
    .alu_enq_1_pc(alu_enq_1_pc),
    .alu_enq_1_op(alu_enq_1_op),
    .alu_enq_1_func(alu_enq_1_func),
    .alu_enq_1_imm(alu_enq_1_imm),
    .alu_enq_1_rdVld(alu_enq_1_rdVld),
    .alu_enq_1_prd(alu_enq_1_prd),
    .alu_enq_1_rjVld(alu_enq_1_rjVld),
    .alu_enq_1_rjRdy(alu_enq_1_rjRdy),
    .alu_enq_1_rjlpv(alu_enq_1_rjlpv),
    .alu_enq_1_prj(alu_enq_1_prj),
    .alu_enq_1_rkVld(alu_enq_1_rkVld),
    .alu_enq_1_rkRdy(alu_enq_1_rkRdy),
    .alu_enq_1_rklpv(alu_enq_1_rklpv),
    .alu_enq_1_prk(alu_enq_1_prk),
    .alu_enq_1_robIdx_offset(alu_enq_1_robIdx_offset),
    .alu_enq_1_robIdx_qidx(alu_enq_1_robIdx_qidx),
    .alu_enq_1_robIdx_high(alu_enq_1_robIdx_high),
    // .alu_enq_1_bdbIdx_offset(alu_enq_1_bdbIdx_offset),
    // .alu_enq_1_bdbIdx_qidx(alu_enq_1_bdbIdx_qidx),

    .alu_enq_2_valid(alu_enq_2_valid),
    .alu_enq_2_pc(alu_enq_2_pc),
    .alu_enq_2_op(alu_enq_2_op),
    .alu_enq_2_func(alu_enq_2_func),
    .alu_enq_2_imm(alu_enq_2_imm),
    .alu_enq_2_rdVld(alu_enq_2_rdVld),
    .alu_enq_2_prd(alu_enq_2_prd),
    .alu_enq_2_rjVld(alu_enq_2_rjVld),
    .alu_enq_2_rjRdy(alu_enq_2_rjRdy),
    .alu_enq_2_rjlpv(alu_enq_2_rjlpv),
    .alu_enq_2_prj(alu_enq_2_prj),
    .alu_enq_2_rkVld(alu_enq_2_rkVld),
    .alu_enq_2_rkRdy(alu_enq_2_rkRdy),
    .alu_enq_2_rklpv(alu_enq_2_rklpv),
    .alu_enq_2_prk(alu_enq_2_prk),
    .alu_enq_2_robIdx_offset(alu_enq_2_robIdx_offset),
    .alu_enq_2_robIdx_qidx(alu_enq_2_robIdx_qidx),
    .alu_enq_2_robIdx_high(alu_enq_2_robIdx_high),
    // .alu_enq_2_bdbIdx_offset(alu_enq_2_bdbIdx_offset),
    // .alu_enq_2_bdbIdx_qidx(alu_enq_2_bdbIdx_qidx),

    .alu_deq_0_valid(alu_deq_0_valid),
    .alu_deq_0_pc(alu_deq_0_pc),
    .alu_deq_0_op(alu_deq_0_op),
    .alu_deq_0_func(alu_deq_0_func),
    .alu_deq_0_imm(alu_deq_0_imm),
    .alu_deq_0_rdVld(alu_deq_0_rdVld),
    .alu_deq_0_prd(alu_deq_0_prd),
    .alu_deq_0_prj(alu_deq_0_prj),
    .alu_deq_0_prk(alu_deq_0_prk),
    .alu_deq_0_prjlpv(alu_deq_0_prjlpv),
    .alu_deq_0_prklpv(alu_deq_0_prklpv),
    .alu_deq_0_robIdx_offset(alu_deq_0_robIdx_offset),
    .alu_deq_0_robIdx_qidx(alu_deq_0_robIdx_qidx),
    // .alu_deq_0_bdbIdx_offset(alu_deq_0_bdbIdx_offset),
    // .alu_deq_0_bdbIdx_qidx(alu_deq_0_bdbIdx_qidx),

    .alu_deq_1_valid(alu_deq_1_valid),
    .alu_deq_1_pc(alu_deq_1_pc),
    .alu_deq_1_op(alu_deq_1_op),
    .alu_deq_1_func(alu_deq_1_func),
    .alu_deq_1_imm(alu_deq_1_imm),
    .alu_deq_1_rdVld(alu_deq_1_rdVld),
    .alu_deq_1_prd(alu_deq_1_prd),
    .alu_deq_1_prj(alu_deq_1_prj),
    .alu_deq_1_prk(alu_deq_1_prk),
    .alu_deq_1_prjlpv(alu_deq_1_prjlpv),
    .alu_deq_1_prklpv(alu_deq_1_prklpv),
    .alu_deq_1_robIdx_offset(alu_deq_1_robIdx_offset),
    .alu_deq_1_robIdx_qidx(alu_deq_1_robIdx_qidx),
    // .alu_deq_1_bdbIdx_offset(alu_deq_1_bdbIdx_offset),
    // .alu_deq_1_bdbIdx_qidx(alu_deq_1_bdbIdx_qidx),

    .alu_deq_2_valid(alu_deq_2_valid),
    .alu_deq_2_pc(alu_deq_2_pc),
    .alu_deq_2_op(alu_deq_2_op),
    .alu_deq_2_func(alu_deq_2_func),
    .alu_deq_2_imm(alu_deq_2_imm),
    .alu_deq_2_rdVld(alu_deq_2_rdVld),
    .alu_deq_2_prd(alu_deq_2_prd),
    .alu_deq_2_prj(alu_deq_2_prj),
    .alu_deq_2_prk(alu_deq_2_prk),
    .alu_deq_2_prjlpv(alu_deq_2_prjlpv),
    .alu_deq_2_prklpv(alu_deq_2_prklpv),
    .alu_deq_2_robIdx_offset(alu_deq_2_robIdx_offset),
    .alu_deq_2_robIdx_qidx(alu_deq_2_robIdx_qidx),
    // .alu_deq_2_bdbIdx_offset(alu_deq_2_bdbIdx_offset),
    // .alu_deq_2_bdbIdx_qidx(alu_deq_2_bdbIdx_qidx),
    
    .wakebus_0_prd(wakebus_0_prd),
    .wakebus_0_lpv(wakebus_0_lpv),
    .wakebus_1_prd(wakebus_1_prd),
    .wakebus_1_lpv(wakebus_1_lpv),
    .wakebus_2_prd(wakebus_2_prd),
    .wakebus_2_lpv(wakebus_2_lpv),
    .wakebus_3_prd(wakebus_3_prd),
    .wakebus_3_lpv(wakebus_3_lpv),
    .wakebus_4_prd(wakebus_4_prd),
    .wakebus_5_prd(wakebus_5_prd)
  );

  ArithPipeline  ArithPipeline_inst_0 (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_0),

    .inst_valid(alu_deq_0_valid),
    .pc(alu_deq_0_pc),
    .prj(alu_deq_0_prj),
    .prk(alu_deq_0_prk),
    .prd(alu_deq_0_prd),
    .rdVld(alu_deq_0_rdVld),
    .op(alu_deq_0_op),
    .imm(alu_deq_0_imm),
    .func(alu_deq_0_func),
    .robIdx_offset(alu_deq_0_robIdx_offset),
    .robIdx_qidx(alu_deq_0_robIdx_qidx),
    .prjlpv(alu_deq_0_prjlpv),
    .prklpv(alu_deq_0_prklpv),


    .rf_prj(rf_prj_0),
    .rf_prk(rf_prk_0),
    .rf_prjdata(rf_prjdata_0),
    .rf_prkdata(rf_prkdata_0),
    .rf_prd(rf_prd_0),
    .rf_rdVld(rf_rdVld_0),
    .rf_prddata(rf_prddata_0),

    .cpucfg_addr(cpucfg_addr0),
    .cpucfg_data(cpucfg_data0),


    .cmt_robIdx_offset(cmt_robIdx_offset_0),
    .cmt_robIdx_qidx(cmt_robIdx_qidx_0),
    .cmt_wen(cmt_wen_0),
    .cmt_wdata_complete(cmt_wdata_complete_0),
    .cmt_wdata_nxtCmtEn(cmt_wdata_nxtCmtEn_0),

    .fwd_prd(fwd_prd_0),
    .fwd_prdVld(fwd_rdVld_0),
    .fwd_prddata(fwd_prddata_0),
    .fwd_prj(fwd_prj_0),
    .fwd_prk(fwd_prk_0),
    .fwd_prjdata(fwd_prjdata_0),
    .fwd_prkdata(fwd_prkdata_0)
  );

  ArithPipeline  ArithPipeline_inst_1 (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_1),

    .inst_valid(alu_deq_1_valid),
    .pc(alu_deq_1_pc),
    .prj(alu_deq_1_prj),
    .prk(alu_deq_1_prk),
    .prd(alu_deq_1_prd),
    .rdVld(alu_deq_1_rdVld),
    .op(alu_deq_1_op),
    .imm(alu_deq_1_imm),
    .func(alu_deq_1_func),
    .robIdx_offset(alu_deq_1_robIdx_offset),
    .robIdx_qidx(alu_deq_1_robIdx_qidx),
    .prjlpv(alu_deq_1_prjlpv),
    .prklpv(alu_deq_1_prklpv),

    .rf_prj(rf_prj_1),
    .rf_prk(rf_prk_1),
    .rf_prjdata(rf_prjdata_1),
    .rf_prkdata(rf_prkdata_1),
    .rf_prd(rf_prd_1),
    .rf_rdVld(rf_rdVld_1),
    .rf_prddata(rf_prddata_1),

    .cpucfg_addr(cpucfg_addr1),
    .cpucfg_data(cpucfg_data1),

    .cmt_robIdx_offset(cmt_robIdx_offset_1),
    .cmt_robIdx_qidx(cmt_robIdx_qidx_1),
    .cmt_wen(cmt_wen_1),
    .cmt_wdata_complete(cmt_wdata_complete_1),
    .cmt_wdata_nxtCmtEn(cmt_wdata_nxtCmtEn_1),

    .fwd_prd(fwd_prd_1),
    .fwd_prdVld(fwd_rdVld_1),
    .fwd_prddata(fwd_prddata_1),
    .fwd_prj(fwd_prj_1),
    .fwd_prk(fwd_prk_1),
    .fwd_prjdata(fwd_prjdata_1),
    .fwd_prkdata(fwd_prkdata_1)
  );

  ArithPipeline  ArithPipeline_inst_2 (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_2),

    .inst_valid(alu_deq_2_valid),
    .pc(alu_deq_2_pc),
    .prj(alu_deq_2_prj),
    .prk(alu_deq_2_prk),
    .prd(alu_deq_2_prd),
    .rdVld(alu_deq_2_rdVld),
    .op(alu_deq_2_op),
    .imm(alu_deq_2_imm),
    .func(alu_deq_2_func),
    .robIdx_offset(alu_deq_2_robIdx_offset),
    .robIdx_qidx(alu_deq_2_robIdx_qidx),
    .prjlpv(alu_deq_2_prjlpv),
    .prklpv(alu_deq_2_prklpv),

    .rf_prj(rf_prj_2),
    .rf_prk(rf_prk_2),
    .rf_prjdata(rf_prjdata_2),
    .rf_prkdata(rf_prkdata_2),
    .rf_prd(rf_prd_2),
    .rf_rdVld(rf_rdVld_2),
    .rf_prddata(rf_prddata_2),

    .cpucfg_addr(cpucfg_addr2),
    .cpucfg_data(cpucfg_data2),
  
    .cmt_robIdx_offset(cmt_robIdx_offset_2),
    .cmt_robIdx_qidx(cmt_robIdx_qidx_2),
    .cmt_wen(cmt_wen_2),
    .cmt_wdata_complete(cmt_wdata_complete_2),
    .cmt_wdata_nxtCmtEn(cmt_wdata_nxtCmtEn_2),


    .fwd_prd(fwd_prd_2),
    .fwd_prdVld(fwd_rdVld_2),
    .fwd_prddata(fwd_prddata_2),
    .fwd_prj(fwd_prj_2),
    .fwd_prk(fwd_prk_2),
    .fwd_prjdata(fwd_prjdata_2),
    .fwd_prkdata(fwd_prkdata_2)
  );

  // 1 + 18
  logic br_enq_0_valid;
  logic br_enq_1_valid;
  logic br_enq_2_valid;

//  1
  logic [31:0] br_enq_0_pc;
  logic [31:0] br_enq_1_pc;
  logic [31:0] br_enq_2_pc;
// 2
  logic [21:0] br_enq_0_op;
  logic [21:0] br_enq_1_op;
  logic [21:0] br_enq_2_op;
// 3
  logic [31:0] br_enq_0_imm;
  logic [31:0] br_enq_1_imm;
  logic [31:0] br_enq_2_imm;
// 4
  logic [`Preg_FL_Width-1:0] br_enq_0_prj;
  logic [`Preg_FL_Width-1:0] br_enq_1_prj;
  logic [`Preg_FL_Width-1:0] br_enq_2_prj;
// 5
  logic [`Preg_FL_Width-1:0] br_enq_0_prk;
  logic [`Preg_FL_Width-1:0] br_enq_1_prk;
  logic [`Preg_FL_Width-1:0] br_enq_2_prk;
// 6
  logic [`Preg_FL_Width-1:0] br_enq_0_prd;
  logic [`Preg_FL_Width-1:0] br_enq_1_prd;
  logic [`Preg_FL_Width-1:0] br_enq_2_prd;
// 7
  logic br_enq_0_rdVld;
  logic br_enq_1_rdVld;
  logic br_enq_2_rdVld;
// 8
  logic br_enq_0_rjVld;
  logic br_enq_1_rjVld;
  logic br_enq_2_rjVld;

  logic br_enq_0_rkVld;
  logic br_enq_1_rkVld;
  logic br_enq_2_rkVld;
// 9
  logic [2:0] br_enq_0_prjlpv;
  logic [2:0] br_enq_1_prjlpv;
  logic [2:0] br_enq_2_prjlpv;
// 10
  logic [2:0] br_enq_0_prklpv;
  logic [2:0] br_enq_1_prklpv;
  logic [2:0] br_enq_2_prklpv;
// 14
  logic [13:0] br_enq_0_robIdx_offset;
  logic [13:0] br_enq_1_robIdx_offset;
  logic [13:0] br_enq_2_robIdx_offset;
// 15
  logic [2:0] br_enq_0_robIdx_qidx;
  logic [2:0] br_enq_1_robIdx_qidx;
  logic [2:0] br_enq_2_robIdx_qidx;
// 16
  logic br_enq_0_robIdx_high;
  logic br_enq_1_robIdx_high;
  logic br_enq_2_robIdx_high;
// 17
  logic [5:0] br_enq_0_bdb_offset;
  logic [5:0] br_enq_1_bdb_offset;
  logic [5:0] br_enq_2_bdb_offset;
// 18
  logic [2:0] br_enq_0_bdb_qidx;
  logic [2:0] br_enq_1_bdb_qidx;
  logic [2:0] br_enq_2_bdb_qidx;


logic br_enq_0_rjRdy;
logic br_enq_1_rjRdy;
logic br_enq_2_rjRdy;

logic br_enq_0_rkRdy;
logic br_enq_1_rkRdy;
logic br_enq_2_rkRdy;
  // 0
  assign br_enq_0_valid = branch_0_req | branch_1_req | branch_2_req;
  assign br_enq_1_valid = (branch_2_req & branch_1_req) | (branch_2_req & branch_0_req) | (branch_1_req & branch_0_req);
  assign br_enq_2_valid = branch_0_req & branch_1_req & branch_2_req;
  // 1
  assign br_enq_0_pc = branch_0_req ? dsp_bke_pc_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_pc_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_pc_2 : 32'b0;
  assign br_enq_1_pc = (branch_0_req & branch_1_req) ? dsp_bke_pc_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_pc_2 : 32'b0;  
  assign br_enq_2_pc = branch_0_req & branch_1_req & branch_2_req ? dsp_bke_pc_2 : 32'b0;


// 2
  assign br_enq_0_op = branch_0_req ? dsp_bke_op_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_op_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_op_2 : 22'b0;
  assign br_enq_1_op = (branch_0_req & branch_1_req) ? dsp_bke_op_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_op_2 : 22'b0;
  assign br_enq_2_op = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_op_2 : 22'b0;

  // 3
  assign br_enq_0_imm = branch_0_req ? dsp_bke_imm_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_imm_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_imm_2 : 32'b0;
  assign br_enq_1_imm = (branch_0_req & branch_1_req) ? dsp_bke_imm_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_imm_2 : 32'b0;
  assign br_enq_2_imm = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_imm_2 : 32'b0;

  // 4 
  assign br_enq_0_prj = branch_0_req ? dsp_bke_prj_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_prj_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;
  assign br_enq_1_prj = (branch_0_req & branch_1_req) ? dsp_bke_prj_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;
  assign br_enq_2_prj = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;

  // 5 
  assign br_enq_0_prk = branch_0_req ? dsp_bke_prk_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_prk_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;
  assign br_enq_1_prk = (branch_0_req & branch_1_req) ? dsp_bke_prk_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;
  assign br_enq_2_prk = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;

  // 6
  assign br_enq_0_prd = branch_0_req ? dsp_bke_prd_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_prd_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0;
  assign br_enq_1_prd = (branch_0_req & branch_1_req) ? dsp_bke_prd_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0;
  assign br_enq_2_prd = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0;

  // 7
  assign br_enq_0_rdVld = branch_0_req ? dsp_bke_rdVld_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_rdVld_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_rdVld_2 : 1'b0;
  assign br_enq_1_rdVld = (branch_0_req & branch_1_req) ? dsp_bke_rdVld_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_rdVld_2 : 1'b0;
  assign br_enq_2_rdVld = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_rdVld_2 : 1'b0;

  // 8 
  assign br_enq_0_rjVld = branch_0_req ? dsp_bke_rjVld_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_rjVld_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_rjVld_2 : 1'b0;
  assign br_enq_1_rjVld = (branch_0_req & branch_1_req) ? dsp_bke_rjVld_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_rjVld_2 : 1'b0;
  assign br_enq_2_rjVld = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_rjVld_2 : 1'b0;

  // 9
  assign br_enq_0_rjRdy = branch_0_req ? prj_0_ready :
                        (branch_1_req & ~branch_0_req) ? prj_1_ready :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? prj_2_ready : 1'b0;
  assign br_enq_1_rjRdy = (branch_0_req & branch_1_req) ? prj_1_ready :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? prj_2_ready : 1'b0;
  assign br_enq_2_rjRdy = (branch_0_req & branch_1_req & branch_2_req) ? prj_2_ready : 1'b0;

  // 10 
  assign br_enq_0_rkVld = branch_0_req ? dsp_bke_rkVld_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_rkVld_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_rkVld_2 : 1'b0;

  assign br_enq_1_rkVld = (branch_0_req & branch_1_req) ? dsp_bke_rkVld_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_rkVld_2 : 1'b0;
  assign br_enq_2_rkVld = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_rkVld_2 : 1'b0;

  // 11 
  assign br_enq_0_rkRdy = branch_0_req ? prk_0_ready :
                        (branch_1_req & ~branch_0_req) ? prk_1_ready :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? prk_2_ready : 1'b0;
  assign br_enq_1_rkRdy = (branch_0_req & branch_1_req) ? prk_1_ready :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? prk_2_ready : 1'b0;
  assign br_enq_2_rkRdy = (branch_0_req & branch_1_req & branch_2_req) ? prk_2_ready : 1'b0;

  // 12
  assign br_enq_0_prjlpv = branch_0_req ? prj_0_lpv :
                        (branch_1_req & ~branch_0_req) ? prj_1_lpv :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? prj_2_lpv : 3'b0;
  assign br_enq_1_prjlpv = (branch_0_req & branch_1_req) ? prj_1_lpv :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? prj_2_lpv : 3'b0;
  assign br_enq_2_prjlpv = (branch_0_req & branch_1_req & branch_2_req) ? prj_2_lpv : 3'b0;
  // 13
  assign br_enq_0_prklpv = branch_0_req ? prk_0_lpv :
                        (branch_1_req & ~branch_0_req) ? prk_1_lpv :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? prk_2_lpv : 3'b0;
  assign br_enq_1_prklpv = (branch_0_req & branch_1_req) ? prk_1_lpv :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? prk_2_lpv : 3'b0;
  assign br_enq_2_prklpv = (branch_0_req & branch_1_req & branch_2_req) ? prk_2_lpv : 3'b0;
  // 14
  assign br_enq_0_robIdx_offset = branch_0_req ? dsp_bke_robIdx_offset_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_robIdx_offset_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_robIdx_offset_2 : 14'b0;
  assign br_enq_1_robIdx_offset = (branch_0_req & branch_1_req) ? dsp_bke_robIdx_offset_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_robIdx_offset_2 : 14'b0;
  assign br_enq_2_robIdx_offset = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_robIdx_offset_2 : 14'b0;

  // 15
  assign br_enq_0_robIdx_qidx = branch_0_req ? dsp_bke_robIdx_qidx_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_robIdx_qidx_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;
  assign br_enq_1_robIdx_qidx = (branch_0_req & branch_1_req) ? dsp_bke_robIdx_qidx_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;
  assign br_enq_2_robIdx_qidx = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;

  // 16
  assign br_enq_0_robIdx_high = branch_0_req ? dsp_bke_robIdx_high_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_robIdx_high_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_robIdx_high_2 : 1'b0;
  assign br_enq_1_robIdx_high = (branch_0_req & branch_1_req) ? dsp_bke_robIdx_high_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;
  assign br_enq_2_robIdx_high = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;
  // 17
  assign br_enq_0_bdb_offset = branch_0_req ? dsp_bke_bdbIdx_offset_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_bdbIdx_offset_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_bdbIdx_offset_2 : 6'b0;
  assign br_enq_1_bdb_offset = (branch_0_req & branch_1_req) ? dsp_bke_bdbIdx_offset_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_bdbIdx_offset_2 : 6'b0;
  assign br_enq_2_bdb_offset = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_bdbIdx_offset_2 : 6'b0;
  // 18
  assign br_enq_0_bdb_qidx = branch_0_req ? dsp_bke_bdbIdx_qidx_0 :
                        (branch_1_req & ~branch_0_req) ? dsp_bke_bdbIdx_qidx_1 :
                        (branch_2_req & ~branch_1_req & ~branch_0_req) ? dsp_bke_bdbIdx_qidx_2 : 3'b0;
  assign br_enq_1_bdb_qidx = (branch_0_req & branch_1_req) ? dsp_bke_bdbIdx_qidx_1 :
                        ((branch_0_req & ~branch_1_req | ~branch_0_req & branch_1_req) & branch_2_req) ? dsp_bke_bdbIdx_qidx_2 : 3'b0;
  assign br_enq_2_bdb_qidx = (branch_0_req & branch_1_req & branch_2_req) ? dsp_bke_bdbIdx_qidx_2 : 3'b0;

  // branch deq signals 16
  logic br_deq_valid;
  logic [31:0] br_deq_pc;
  logic [21:0] br_deq_op;
  logic [31:0] br_deq_imm;
  logic [`Preg_FL_Width-1:0] br_deq_prj;
  logic [`Preg_FL_Width-1:0] br_deq_prk;
  logic [`Preg_FL_Width-1:0] br_deq_prd;
  logic br_deq_rdVld;
  logic br_deq_rjVld;
  logic br_deq_rkVld;
  logic [2:0] br_deq_prjlpv;
  logic [2:0] br_deq_prklpv;
  logic [13:0] br_deq_robIdx_offset;
  logic [2:0] br_deq_robIdx_qidx;
  logic [5:0] br_deq_bdbIdx_offset;
  logic [2:0] br_deq_bdb_qidx;

  // regfile signals
  logic [`Preg_FL_Width-1:0] rf_prj_3;
  logic [`Preg_FL_Width-1:0] rf_prk_3;
  logic [31:0] rf_prjdata_3;
  logic [31:0] rf_prkdata_3;
  logic [`Preg_FL_Width-1:0] rf_prd_3;
  logic rf_rdVld_3;
  logic [31:0] rf_prddata_3;

  

  // forwarding signals 
  logic [`Preg_FL_Width-1:0] fwd_prj_3;
  logic [`Preg_FL_Width-1:0] fwd_prk_3;
  logic [`Preg_FL_Width-1:0] fwd_prd_3;
  logic [31:0] fwd_prddata_3;
  logic fwd_rdVld_3;
  logic [31:0] fwd_prjdata_3;
  logic [31:0] fwd_prkdata_3;

  BranchPipeline  BranchPipeline_inst (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_3),

    .inst_valid(br_deq_valid),
    .prj(br_deq_prj),
    .prk(br_deq_prk),
    .prd(br_deq_prd),
    .rdVld(br_deq_rdVld),
    .rjVld(br_deq_rjVld),
    .rkVld(br_deq_rkVld),
    .pc(br_deq_pc),
    .op(br_deq_op),
    .imm(br_deq_imm),
    .robIdx_offset(br_deq_robIdx_offset),
    .robIdx_qidx(br_deq_robIdx_qidx),
    .bdbIdx_offset(br_deq_bdbIdx_offset),
    .bdbIdx_qidx(br_deq_bdb_qidx),
    .prjlpv(br_deq_prjlpv),
    .prklpv(br_deq_prklpv),


    .rf_prj(rf_prj_3),
    .rf_prk(rf_prk_3),
    .rf_prjData(rf_prjdata_3),
    .rf_prkData(rf_prkdata_3),
    .rf_prd(rf_prd_3),
    .rf_rdVld(rf_rdVld_3),
    .rf_prdData(rf_prddata_3),


    .cmt_rob_widx_offset(cmt_robIdx_offset_3),
    .cmt_rob_widx_qidx(cmt_robIdx_qidx_3),
    .cmt_rob_wen(cmt_wen_3),
    .cmt_rob_wdata_complete(cmt_wdata_complete_3),
    .cmt_rob_wdata_nxtCmtEn(cmt_wdata_nxtCmtEn_3),
    .cmt_bdb_widx_offset(cmt_bdb_widx_offset_3),
    .cmt_bdb_widx_qidx(cmt_bdb_widx_qidx_3),
    .cmt_bdb_wen(cmt_bdb_wen_3),
    .cmt_bdb_wdata_offset(cmt_bdb_wdata_offset_3),
    .cmt_bdb_wdata_jumpEn(cmt_bdb_wdata_jumpEn_3),
    .cmt_bdb_wdata_predFail(cmt_bdb_wdata_predFail_3),

    .rf_bdb_ridx_offset(rf_bdb_ridx_offset),
    .rf_bdb_ridx_qidx(rf_bdb_ridx_qidx),
    .rf_bdb_rdata_offset(rf_bdb_rdata_offset),

    .fwd_prj(fwd_prj_3),
    .fwd_prk(fwd_prk_3),
    .fwd_prd(fwd_prd_3),
    .fwd_prdData(fwd_prddata_3),
    .fwd_rdVld(fwd_rdVld_3),
    .fwd_prjData(fwd_prjdata_3),
    .fwd_prkData(fwd_prkdata_3)
  );

  IssueQueue_br  IssueQueue_br_inst (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_3),

    .enq_ready(branch_ready),
    .io_enq_0_valid(br_enq_0_valid),
    .io_enq_0_pc(br_enq_0_pc),
    .io_enq_0_op(br_enq_0_op),
    .io_enq_0_imm(br_enq_0_imm),
    .io_enq_0_prj(br_enq_0_prj),
    .io_enq_0_prk(br_enq_0_prk),
    .io_enq_0_prd(br_enq_0_prd),
    .io_enq_0_rdVld(br_enq_0_rdVld),
    .io_enq_0_rjVld(br_enq_0_rjVld),
    .io_enq_0_rkVld(br_enq_0_rkVld),
    .io_enq_0_rjRdy(br_enq_0_rjRdy),
    .io_enq_0_rkRdy(br_enq_0_rkRdy),
    .io_enq_0_robIdx_offset(br_enq_0_robIdx_offset),
    .io_enq_0_robIdx_qidx(br_enq_0_robIdx_qidx),
    .io_enq_0_robIdx_high(br_enq_0_robIdx_high),
    .io_enq_0_bdb_offset(br_enq_0_bdb_offset),
    .io_enq_0_bdb_qidx(br_enq_0_bdb_qidx),
    .io_enq_0_prjlpv(br_enq_0_prjlpv),
    .io_enq_0_prklpv(br_enq_0_prklpv),


    .io_enq_1_valid(br_enq_1_valid),
    .io_enq_1_pc(br_enq_1_pc),
    .io_enq_1_op(br_enq_1_op),
    .io_enq_1_imm(br_enq_1_imm),
    .io_enq_1_prj(br_enq_1_prj),
    .io_enq_1_prk(br_enq_1_prk),
    .io_enq_1_prd(br_enq_1_prd),
    .io_enq_1_rdVld(br_enq_1_rdVld),
    .io_enq_1_rjVld(br_enq_1_rjVld),
    .io_enq_1_rkVld(br_enq_1_rkVld),
    .io_enq_1_rjRdy(br_enq_1_rjRdy),
    .io_enq_1_rkRdy(br_enq_1_rkRdy),
    .io_enq_1_robIdx_offset(br_enq_1_robIdx_offset),
    .io_enq_1_robIdx_qidx(br_enq_1_robIdx_qidx),
    .io_enq_1_robIdx_high(br_enq_1_robIdx_high),
    .io_enq_1_bdb_offset(br_enq_1_bdb_offset),
    .io_enq_1_bdb_qidx(br_enq_1_bdb_qidx),
    .io_enq_1_prjlpv(br_enq_1_prjlpv),
    .io_enq_1_prklpv(br_enq_1_prklpv),

    .io_enq_2_valid(br_enq_2_valid),
    .io_enq_2_pc(br_enq_2_pc),
    .io_enq_2_op(br_enq_2_op),
    .io_enq_2_imm(br_enq_2_imm),
    .io_enq_2_prj(br_enq_2_prj),
    .io_enq_2_prk(br_enq_2_prk),
    .io_enq_2_prd(br_enq_2_prd),
    .io_enq_2_rdVld(br_enq_2_rdVld),
    .io_enq_2_rjVld(br_enq_2_rjVld),
    .io_enq_2_rkVld(br_enq_2_rkVld),
    .io_enq_2_rjRdy(br_enq_2_rjRdy),
    .io_enq_2_rkRdy(br_enq_2_rkRdy),
    .io_enq_2_robIdx_offset(br_enq_2_robIdx_offset),
    .io_enq_2_robIdx_qidx(br_enq_2_robIdx_qidx),
    .io_enq_2_robIdx_high(br_enq_2_robIdx_high),
    .io_enq_2_bdb_offset(br_enq_2_bdb_offset),
    .io_enq_2_bdb_qidx(br_enq_2_bdb_qidx),
    .io_enq_2_prjlpv(br_enq_2_prjlpv),
    .io_enq_2_prklpv(br_enq_2_prklpv),


    .io_deq_0_valid(br_deq_valid),
    .io_deq_0_pc(br_deq_pc),
    .io_deq_0_op(br_deq_op),
    .io_deq_0_imm(br_deq_imm),
    .io_deq_0_prj(br_deq_prj),
    .io_deq_0_prk(br_deq_prk),
    .io_deq_0_prd(br_deq_prd),
    .io_deq_0_rdVld(br_deq_rdVld),
    .io_deq_0_rjVld(br_deq_rjVld),
    .io_deq_0_rkVld(br_deq_rkVld),
    .io_deq_0_robIdx_offset(br_deq_robIdx_offset),
    .io_deq_0_robIdx_qidx(br_deq_robIdx_qidx),
    .io_deq_0_bdb_offset(br_deq_bdbIdx_offset),
    .io_deq_0_bdb_qidx(br_deq_bdb_qidx),
    .io_deq_0_prjlpv(br_deq_prjlpv),
    .io_deq_0_prklpv(br_deq_prklpv),

    .wakebus_0_prd(wakebus_0_prd),
    .wakebus_0_lpv(wakebus_0_lpv),
    .wakebus_1_prd(wakebus_1_prd),
    .wakebus_1_lpv(wakebus_1_lpv),
    .wakebus_2_prd(wakebus_2_prd),
    .wakebus_2_lpv(wakebus_2_lpv),
    .wakebus_3_prd(wakebus_3_prd),
    .wakebus_3_lpv(wakebus_3_lpv),
    .wakebus_4_prd(wakebus_4_prd),
    .wakebus_5_prd(wakebus_5_prd)
  );

  // mul enqueue signals 17
  logic mul_enq_0_valid;
  logic mul_enq_1_valid;
  logic mul_enq_2_valid;
  // 1
  logic [31:0] mul_enq_0_pc;
  logic [31:0] mul_enq_1_pc;
  logic [31:0] mul_enq_2_pc;
  // 2
  logic [21:0] mul_enq_0_op;
  logic [21:0] mul_enq_1_op;
  logic [21:0] mul_enq_2_op;
  // 3
  logic [31:0] mul_enq_0_imm;
  logic [31:0] mul_enq_1_imm;
  logic [31:0] mul_enq_2_imm;
  // 4
  logic [`Preg_FL_Width-1:0] mul_enq_0_prj;
  logic [`Preg_FL_Width-1:0] mul_enq_1_prj;
  logic [`Preg_FL_Width-1:0] mul_enq_2_prj;
  // 5
  logic [`Preg_FL_Width-1:0] mul_enq_0_prk;
  logic [`Preg_FL_Width-1:0] mul_enq_1_prk;
  logic [`Preg_FL_Width-1:0] mul_enq_2_prk;
  // 6
  logic [`Preg_FL_Width-1:0] mul_enq_0_prd;
  logic [`Preg_FL_Width-1:0] mul_enq_1_prd;
  logic [`Preg_FL_Width-1:0] mul_enq_2_prd;
  // 7
  logic mul_enq_0_rdVld;
  logic mul_enq_1_rdVld;
  logic mul_enq_2_rdVld;
  // 8
  logic mul_enq_0_rjVld;
  logic mul_enq_1_rjVld;
  logic mul_enq_2_rjVld;
  // 9
  logic mul_enq_0_rkVld;
  logic mul_enq_1_rkVld;
  logic mul_enq_2_rkVld;
  // 10
  logic mul_enq_0_rjRdy;
  logic mul_enq_1_rjRdy;
  logic mul_enq_2_rjRdy;
  // 11
  logic mul_enq_0_rkRdy;
  logic mul_enq_1_rkRdy;
  logic mul_enq_2_rkRdy;
  // 12
  logic [13:0] mul_enq_0_robIdx_offset;
  logic [13:0] mul_enq_1_robIdx_offset;
  logic [13:0] mul_enq_2_robIdx_offset;
  // 13
  logic [2:0] mul_enq_0_robIdx_qidx;
  logic [2:0] mul_enq_1_robIdx_qidx;
  logic [2:0] mul_enq_2_robIdx_qidx;
  // 14
  logic mul_enq_0_robIdx_high;
  logic mul_enq_1_robIdx_high;
  logic mul_enq_2_robIdx_high;
  // 15
  logic [2:0] mul_enq_0_prjlpv;
  logic [2:0] mul_enq_1_prjlpv;
  logic [2:0] mul_enq_2_prjlpv;
  // 16
  logic [2:0] mul_enq_0_prklpv;
  logic [2:0] mul_enq_1_prklpv;
  logic [2:0] mul_enq_2_prklpv;

  // 1
  assign mul_enq_0_valid = mul_0_req | mul_1_req | mul_2_req;
  assign mul_enq_1_valid = (mul_2_req & mul_1_req) | (mul_2_req & mul_0_req) | (mul_1_req & mul_0_req);
  assign mul_enq_2_valid = mul_0_req & mul_1_req & mul_2_req;
  // 2
  assign mul_enq_0_pc = mul_0_req ? dsp_bke_pc_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_pc_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_pc_2 : 32'b0;
  assign mul_enq_1_pc = (mul_0_req & mul_1_req) ? dsp_bke_pc_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_pc_2 : 32'b0;
  assign mul_enq_2_pc = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_pc_2 : 32'b0;
  // 3
  assign mul_enq_0_op = mul_0_req ? dsp_bke_op_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_op_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_op_2 : 22'b0;
  assign mul_enq_1_op = (mul_0_req & mul_1_req) ? dsp_bke_op_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_op_2 : 22'b0;
  assign mul_enq_2_op = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_op_2 : 22'b0;
  // 4
  assign mul_enq_0_imm = mul_0_req ? dsp_bke_imm_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_imm_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_imm_2 : 32'b0;
  assign mul_enq_1_imm = (mul_0_req & mul_1_req) ? dsp_bke_imm_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_imm_2 : 32'b0;
  assign mul_enq_2_imm = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_imm_2 : 32'b0;

  // 5
  assign mul_enq_0_prj = mul_0_req ? dsp_bke_prj_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_prj_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;
  assign mul_enq_1_prj = (mul_0_req & mul_1_req) ? dsp_bke_prj_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;
  assign mul_enq_2_prj = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;

  // 6
  assign mul_enq_0_prk = mul_0_req ? dsp_bke_prk_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_prk_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;
  assign mul_enq_1_prk = (mul_0_req & mul_1_req) ? dsp_bke_prk_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;
  assign mul_enq_2_prk = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;

  // 7
  assign mul_enq_0_prd = mul_0_req ? dsp_bke_prd_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_prd_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0;
  assign mul_enq_1_prd = (mul_0_req & mul_1_req) ? dsp_bke_prd_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0;
  assign mul_enq_2_prd = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0;

  // 8
  assign mul_enq_0_rdVld = mul_0_req ? dsp_bke_rdVld_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_rdVld_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_rdVld_2 : 1'b0;
  assign mul_enq_1_rdVld = (mul_0_req & mul_1_req) ? dsp_bke_rdVld_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_rdVld_2 : 1'b0;
  assign mul_enq_2_rdVld = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_rdVld_2 : 1'b0;

  // 9
  assign mul_enq_0_rjVld = mul_0_req ? dsp_bke_rjVld_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_rjVld_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_rjVld_2 : 1'b0;
  assign mul_enq_1_rjVld = (mul_0_req & mul_1_req) ? dsp_bke_rjVld_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_rjVld_2 : 1'b0;
  assign mul_enq_2_rjVld = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_rjVld_2 : 1'b0;

  // 10
  assign mul_enq_0_rkVld = mul_0_req ? dsp_bke_rkVld_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_rkVld_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_rkVld_2 : 1'b0;
  assign mul_enq_1_rkVld = (mul_0_req & mul_1_req) ? dsp_bke_rkVld_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_rkVld_2 : 1'b0;
  assign mul_enq_2_rkVld = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_rkVld_2 : 1'b0;

  // 11
  assign mul_enq_0_rjRdy = mul_0_req ? prj_0_ready :
                        (mul_1_req & ~mul_0_req) ? prj_1_ready :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? prj_2_ready : 1'b0;
  assign mul_enq_1_rjRdy = (mul_0_req & mul_1_req) ? prj_1_ready :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? prj_2_ready : 1'b0;
  assign mul_enq_2_rjRdy = (mul_0_req & mul_1_req & mul_2_req) ? prj_2_ready : 1'b0;

  // 12
  assign mul_enq_0_rkRdy = mul_0_req ? prk_0_ready :
                        (mul_1_req & ~mul_0_req) ? prk_1_ready :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? prk_2_ready : 1'b0;
  assign mul_enq_1_rkRdy = (mul_0_req & mul_1_req) ? prk_1_ready :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? prk_2_ready : 1'b0;
  assign mul_enq_2_rkRdy = (mul_0_req & mul_1_req & mul_2_req) ? prk_2_ready : 1'b0;

  // 13
  assign mul_enq_0_robIdx_offset = mul_0_req ? dsp_bke_robIdx_offset_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_robIdx_offset_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_robIdx_offset_2 : 14'b0;
  assign mul_enq_1_robIdx_offset = (mul_0_req & mul_1_req) ? dsp_bke_robIdx_offset_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_robIdx_offset_2 : 14'b0;
  assign mul_enq_2_robIdx_offset = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_robIdx_offset_2 : 14'b0;

  // 14
  assign mul_enq_0_robIdx_qidx = mul_0_req ? dsp_bke_robIdx_qidx_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_robIdx_qidx_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;
  assign mul_enq_1_robIdx_qidx = (mul_0_req & mul_1_req) ? dsp_bke_robIdx_qidx_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;
  assign mul_enq_2_robIdx_qidx = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;

  // 15
  assign mul_enq_0_robIdx_high = mul_0_req ? dsp_bke_robIdx_high_0 :
                        (mul_1_req & ~mul_0_req) ? dsp_bke_robIdx_high_1 :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? dsp_bke_robIdx_high_2 : 1'b0;
  assign mul_enq_1_robIdx_high = (mul_0_req & mul_1_req) ? dsp_bke_robIdx_high_1 :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;
  assign mul_enq_2_robIdx_high = (mul_0_req & mul_1_req & mul_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;

  // 16
  assign mul_enq_0_prjlpv = mul_0_req ? prj_0_lpv:
                        (mul_1_req & ~mul_0_req) ? prj_1_lpv :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? prj_2_lpv : 3'b0;                                 
  assign mul_enq_1_prjlpv = (mul_0_req & mul_1_req) ? prj_1_lpv :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? prj_2_lpv : 3'b0;
  assign mul_enq_2_prjlpv = (mul_0_req & mul_1_req & mul_2_req) ? prj_2_lpv : 3'b0;
  // 17
  assign mul_enq_0_prklpv = mul_0_req ? prk_0_lpv:
                        (mul_1_req & ~mul_0_req) ? prk_1_lpv :
                        (mul_2_req & ~mul_1_req & ~mul_0_req) ? prk_2_lpv : 3'b0;
  assign mul_enq_1_prklpv = (mul_0_req & mul_1_req) ? prk_1_lpv :
                        ((mul_0_req & ~mul_1_req | ~mul_0_req & mul_1_req) & mul_2_req) ? prk_2_lpv : 3'b0;
  assign mul_enq_2_prklpv = (mul_0_req & mul_1_req & mul_2_req) ? prk_2_lpv : 3'b0;

  logic div_ready;
  logic mul_deq_valid;
  logic [31:0] mul_deq_pc;
  logic [21:0] mul_deq_op;
  logic [31:0] mul_deq_imm;
  logic [`Preg_FL_Width-1:0] mul_deq_prj;
  logic [`Preg_FL_Width-1:0] mul_deq_prk;
  logic [`Preg_FL_Width-1:0] mul_deq_prd;
  logic mul_deq_rdVld;
  logic mul_deq_rjVld;
  logic mul_deq_rkVld;
  logic [13:0] mul_deq_robIdx_offset;
  logic [2:0] mul_deq_robIdx_qidx;
  logic [2:0] mul_deq_prjlpv;
  logic [2:0] mul_deq_prklpv;

  //  regfile signals
  logic [`Preg_FL_Width-1:0] rf_prj_4;
  logic [`Preg_FL_Width-1:0] rf_prk_4;
  logic [31:0] rf_prjdata_4;
  logic [31:0] rf_prkdata_4;
  logic [`Preg_FL_Width-1:0] rf_prd_4;
  logic rf_rdVld_4;
  logic [31:0] rf_prddata_4;



  // mul forwarding signals
  logic [`Preg_FL_Width-1:0] fwd_prj_4;
  logic [`Preg_FL_Width-1:0] fwd_prk_4;
  logic [`Preg_FL_Width-1:0] fwd_prd_4;
  logic [31:0] fwd_prddata_4;
  logic fwd_rdVld_4;
  logic [31:0] fwd_prjdata_4;
  logic [31:0] fwd_prkdata_4;

  IssueQueue_mul  IssueQueue_mul_inst (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_4),

    .enq_ready(mul_ready),
    .io_enq_0_valid(mul_enq_0_valid),
    .io_enq_0_pc(mul_enq_0_pc),
    .io_enq_0_op(mul_enq_0_op),
    .io_enq_0_imm(mul_enq_0_imm),
    .io_enq_0_prj(mul_enq_0_prj),
    .io_enq_0_prk(mul_enq_0_prk),
    .io_enq_0_prd(mul_enq_0_prd),
    .io_enq_0_rdVld(mul_enq_0_rdVld),
    .io_enq_0_rjVld(mul_enq_0_rjVld),
    .io_enq_0_rkVld(mul_enq_0_rkVld),
    .io_enq_0_rjRdy(mul_enq_0_rjRdy),
    .io_enq_0_rkRdy(mul_enq_0_rkRdy),
    .io_enq_0_robIdx_offset(mul_enq_0_robIdx_offset),
    .io_enq_0_robIdx_qidx(mul_enq_0_robIdx_qidx),
    .io_enq_0_robIdx_high(mul_enq_0_robIdx_high),
    .io_enq_0_prjlpv(mul_enq_0_prjlpv),
    .io_enq_0_prklpv(mul_enq_0_prklpv),


    .io_enq_1_valid(mul_enq_1_valid),
    .io_enq_1_pc(mul_enq_1_pc),
    .io_enq_1_op(mul_enq_1_op),
    .io_enq_1_imm(mul_enq_1_imm),
    .io_enq_1_prj(mul_enq_1_prj),
    .io_enq_1_prk(mul_enq_1_prk),
    .io_enq_1_prd(mul_enq_1_prd),
    .io_enq_1_rdVld(mul_enq_1_rdVld),
    .io_enq_1_rjVld(mul_enq_1_rjVld),
    .io_enq_1_rkVld(mul_enq_1_rkVld),
    .io_enq_1_rjRdy(mul_enq_1_rjRdy),
    .io_enq_1_rkRdy(mul_enq_1_rkRdy),
    .io_enq_1_robIdx_offset(mul_enq_1_robIdx_offset),
    .io_enq_1_robIdx_qidx(mul_enq_1_robIdx_qidx),
    .io_enq_1_robIdx_high(mul_enq_1_robIdx_high),
    .io_enq_1_prjlpv(mul_enq_1_prjlpv),
    .io_enq_1_prklpv(mul_enq_1_prklpv),


    .io_enq_2_valid(mul_enq_2_valid),
    .io_enq_2_pc(mul_enq_2_pc),
    .io_enq_2_op(mul_enq_2_op),
    .io_enq_2_imm(mul_enq_2_imm),
    .io_enq_2_prj(mul_enq_2_prj),
    .io_enq_2_prk(mul_enq_2_prk),
    .io_enq_2_prd(mul_enq_2_prd),
    .io_enq_2_rdVld(mul_enq_2_rdVld),
    .io_enq_2_rjVld(mul_enq_2_rjVld),
    .io_enq_2_rkVld(mul_enq_2_rkVld),
    .io_enq_2_rjRdy(mul_enq_2_rjRdy),
    .io_enq_2_rkRdy(mul_enq_2_rkRdy),
    .io_enq_2_robIdx_offset(mul_enq_2_robIdx_offset),
    .io_enq_2_robIdx_qidx(mul_enq_2_robIdx_qidx),
    .io_enq_2_robIdx_high(mul_enq_2_robIdx_high),
    .io_enq_2_prjlpv(mul_enq_2_prjlpv),
    .io_enq_2_prklpv(mul_enq_2_prklpv),

    .div_ready(div_ready),
    .io_deq_0_valid(mul_deq_valid),
    .io_deq_0_pc(mul_deq_pc),
    .io_deq_0_op(mul_deq_op),
    .io_deq_0_imm(mul_deq_imm),
    .io_deq_0_prj(mul_deq_prj),
    .io_deq_0_prk(mul_deq_prk),
    .io_deq_0_prd(mul_deq_prd),
    .io_deq_0_rdVld(mul_deq_rdVld),
    .io_deq_0_rjVld(mul_deq_rjVld),
    .io_deq_0_rkVld(mul_deq_rkVld),
    .io_deq_0_robIdx_offset(mul_deq_robIdx_offset),
    .io_deq_0_robIdx_qidx(mul_deq_robIdx_qidx),
    .io_deq_0_prjlpv(mul_deq_prjlpv),
    .io_deq_0_prklpv(mul_deq_prklpv),

    .wakebus_0_prd(wakebus_0_prd),
    .wakebus_0_lpv(wakebus_0_lpv),
    .wakebus_1_prd(wakebus_1_prd),
    .wakebus_1_lpv(wakebus_1_lpv),
    .wakebus_2_prd(wakebus_2_prd),
    .wakebus_2_lpv(wakebus_2_lpv),
    .wakebus_3_prd(wakebus_3_prd),
    .wakebus_3_lpv(wakebus_3_lpv),
    .wakebus_4_prd(wakebus_4_prd),
    .wakebus_5_prd(wakebus_5_prd),
    .fulln(mul_fulln)
  );

  MuldivPipeline  MuldivPipeline_inst (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_4),

    .inst_valid(mul_deq_valid),
    .prj(mul_deq_prj),
    .prk(mul_deq_prk),
    .prd(mul_deq_prd),
    .pc(mul_deq_pc),
    .rdVld(mul_deq_rdVld),
    .rjVld(mul_deq_rjVld),
    .rkVld(mul_deq_rkVld),
    .op(mul_deq_op),
    .robIdx_offset(mul_deq_robIdx_offset),
    .robIdx_qidx(mul_deq_robIdx_qidx),
    .prjlpv(mul_deq_prjlpv),
    .prklpv(mul_deq_prklpv),

    .rf_prj(rf_prj_4),
    .rf_prk(rf_prk_4),
    .rf_prjData(rf_prjdata_4),
    .rf_prkData(rf_prkdata_4),
    .rf_prd(rf_prd_4),
    .rf_rdVld(rf_rdVld_4),
    .rf_prddata(rf_prddata_4),

    .cmt_rob_widx_offset(cmt_robIdx_offset_4),
    .cmt_rob_widx_qidx(cmt_robIdx_qidx_4),
    .cmt_rob_wen(cmt_wen_4),
    .cmt_rob_wdata_complete(cmt_wdata_complete_4),
    .cmt_rob_wdata_nxtCmtEn(cmt_wdata_nxtCmtEn_4),
    .cmt_pass(cmt_pass_mul),

    .fwd_prj(fwd_prj_4),
    .fwd_prk(fwd_prk_4),
    .fwd_prd(fwd_prd_4),
    .fwd_prdVld(fwd_rdVld_4),
    .fwd_prddata(fwd_prddata_4),
    .fwd_prjdata(fwd_prjdata_4),
    .fwd_prkdata(fwd_prkdata_4),
    .wakebus_4_prd(wakebus_4_prd),
    .div_ready(div_ready),
    .fulln(mul_fulln)
  );

  // ld_st enqueue signals 18
  // 1
  logic ld_st_enq_0_valid;
  logic ld_st_enq_1_valid;
  logic ld_st_enq_2_valid;

  // 2
  logic [31:0] ld_st_enq_0_pc;
  logic [31:0] ld_st_enq_1_pc;
  logic [31:0] ld_st_enq_2_pc;

  // 3
  logic [21:0] ld_st_enq_0_op;
  logic [21:0] ld_st_enq_1_op;
  logic [21:0] ld_st_enq_2_op;

  // 4
  logic [31:0] ld_st_enq_0_imm;
  logic [31:0] ld_st_enq_1_imm;
  logic [31:0] ld_st_enq_2_imm;

  // 5
  logic [`Preg_FL_Width-1:0] ld_st_enq_0_prj;
  logic [`Preg_FL_Width-1:0] ld_st_enq_1_prj;
  logic [`Preg_FL_Width-1:0] ld_st_enq_2_prj;

  // 6
  logic [`Preg_FL_Width-1:0] ld_st_enq_0_prk;
  logic [`Preg_FL_Width-1:0] ld_st_enq_1_prk;
  logic [`Preg_FL_Width-1:0] ld_st_enq_2_prk;

  // 7
  logic [`Preg_FL_Width-1:0] ld_st_enq_0_prd;
  logic [`Preg_FL_Width-1:0] ld_st_enq_1_prd;
  logic [`Preg_FL_Width-1:0] ld_st_enq_2_prd;

  // 8
  logic ld_st_enq_0_rdVld;
  logic ld_st_enq_1_rdVld;
  logic ld_st_enq_2_rdVld;

  // 9
  logic ld_st_enq_0_rjVld;
  logic ld_st_enq_1_rjVld;
  logic ld_st_enq_2_rjVld;

  // 10
  logic ld_st_enq_0_rkVld;
  logic ld_st_enq_1_rkVld;
  logic ld_st_enq_2_rkVld;

  // 11
  logic ld_st_enq_0_rjRdy;
  logic ld_st_enq_1_rjRdy;
  logic ld_st_enq_2_rjRdy;

  // 12
  logic ld_st_enq_0_rkRdy;
  logic ld_st_enq_1_rkRdy;
  logic ld_st_enq_2_rkRdy;

  // 13
  logic [13:0] ld_st_enq_0_robIdx_offset;
  logic [13:0] ld_st_enq_1_robIdx_offset;
  logic [13:0] ld_st_enq_2_robIdx_offset;

  // 14
  logic [2:0] ld_st_enq_0_robIdx_qidx;
  logic [2:0] ld_st_enq_1_robIdx_qidx;
  logic [2:0] ld_st_enq_2_robIdx_qidx;

  // 15
  logic ld_st_enq_0_robIdx_high;
  logic ld_st_enq_1_robIdx_high;
  logic ld_st_enq_2_robIdx_high;

  // 16
  logic [2:0] ld_st_enq_0_prjlpv;
  logic [2:0] ld_st_enq_1_prjlpv;
  logic [2:0] ld_st_enq_2_prjlpv;

  // 17
  logic [2:0] ld_st_enq_0_prklpv;
  logic [2:0] ld_st_enq_1_prklpv;
  logic [2:0] ld_st_enq_2_prklpv;

  // 18
  logic [`FUNC_WIDTH-1:0] ld_st_enq_0_func;
  logic [`FUNC_WIDTH-1:0] ld_st_enq_1_func;
  logic [`FUNC_WIDTH-1:0] ld_st_enq_2_func;

  assign ld_st_enq_0_valid = ld_st_0_req | ld_st_1_req | ld_st_2_req;
  assign ld_st_enq_1_valid = (ld_st_2_req & ld_st_1_req) | (ld_st_2_req & ld_st_0_req) | (ld_st_1_req & ld_st_0_req);
  assign ld_st_enq_2_valid = ld_st_0_req & ld_st_1_req & ld_st_2_req;

  assign ld_st_enq_0_pc = ld_st_0_req ? dsp_bke_pc_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_pc_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_pc_2 : 32'b0;
  assign ld_st_enq_1_pc = (ld_st_0_req & ld_st_1_req) ? dsp_bke_pc_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_pc_2 : 32'b0;
  assign ld_st_enq_2_pc = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_pc_2 : 32'b0;

  assign ld_st_enq_0_op = ld_st_0_req ? dsp_bke_op_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_op_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_op_2 : 22'b0;
  assign ld_st_enq_1_op = (ld_st_0_req & ld_st_1_req) ? dsp_bke_op_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_op_2 : 22'b0;  
  assign ld_st_enq_2_op = ld_st_0_req & ld_st_1_req & ld_st_2_req ? dsp_bke_op_2 : 22'b0; 


  assign ld_st_enq_0_imm = ld_st_0_req ? dsp_bke_imm_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_imm_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_imm_2 : 32'b0;
  assign ld_st_enq_1_imm = (ld_st_0_req & ld_st_1_req) ? dsp_bke_imm_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_imm_2 : 32'b0;
  assign ld_st_enq_2_imm = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_imm_2 : 32'b0;

  assign ld_st_enq_0_prj = ld_st_0_req ? dsp_bke_prj_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_prj_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;
  assign ld_st_enq_1_prj = (ld_st_0_req & ld_st_1_req) ? dsp_bke_prj_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;
  assign ld_st_enq_2_prj = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_prj_2 : `Preg_FL_Width'b0;

  assign ld_st_enq_0_prk = ld_st_0_req ? dsp_bke_prk_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_prk_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;
  assign ld_st_enq_1_prk = (ld_st_0_req & ld_st_1_req) ? dsp_bke_prk_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;
  assign ld_st_enq_2_prk = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_prk_2 : `Preg_FL_Width'b0;

  assign ld_st_enq_0_prd = ld_st_0_req ? dsp_bke_prd_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_prd_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0;
  assign ld_st_enq_1_prd = (ld_st_0_req & ld_st_1_req) ? dsp_bke_prd_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0; 
  assign ld_st_enq_2_prd = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_prd_2 : `Preg_FL_Width'b0;

  assign ld_st_enq_0_rdVld = ld_st_0_req ? dsp_bke_rdVld_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_rdVld_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_rdVld_2 : 1'b0;
  assign ld_st_enq_1_rdVld = (ld_st_0_req & ld_st_1_req) ? dsp_bke_rdVld_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_rdVld_2 : 1'b0;  
  assign ld_st_enq_2_rdVld = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_rdVld_2 : 1'b0;

  assign ld_st_enq_0_rjVld = ld_st_0_req ? dsp_bke_rjVld_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_rjVld_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_rjVld_2 : 1'b0;
  assign ld_st_enq_1_rjVld = (ld_st_0_req & ld_st_1_req) ? dsp_bke_rjVld_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_rjVld_2 : 1'b0;  
  assign ld_st_enq_2_rjVld = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_rjVld_2 : 1'b0;

  assign ld_st_enq_0_rkVld = ld_st_0_req ? dsp_bke_rkVld_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_rkVld_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_rkVld_2 : 1'b0;
  assign ld_st_enq_1_rkVld = (ld_st_0_req & ld_st_1_req) ? dsp_bke_rkVld_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_rkVld_2 : 1'b0;  
  assign ld_st_enq_2_rkVld = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_rkVld_2 : 1'b0;

  assign ld_st_enq_0_rjRdy = ld_st_0_req ? prj_0_ready :
                        (ld_st_1_req & ~ld_st_0_req) ? prj_1_ready :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? prj_2_ready : 1'b0;
  assign ld_st_enq_1_rjRdy = (ld_st_0_req & ld_st_1_req) ? prj_1_ready :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? prj_2_ready : 1'b0;
  assign ld_st_enq_2_rjRdy = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? prj_2_ready : 1'b0;

  assign ld_st_enq_0_rkRdy = ld_st_0_req ? prk_0_ready :
                        (ld_st_1_req & ~ld_st_0_req) ? prk_1_ready :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? prk_2_ready : 1'b0;
  assign ld_st_enq_1_rkRdy = (ld_st_0_req & ld_st_1_req) ? prk_1_ready :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? prk_2_ready : 1'b0;
  assign ld_st_enq_2_rkRdy = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? prk_2_ready : 1'b0;

  assign ld_st_enq_0_robIdx_offset = ld_st_0_req ? dsp_bke_robIdx_offset_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_robIdx_offset_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_robIdx_offset_2 : 14'b0;
  assign ld_st_enq_1_robIdx_offset = (ld_st_0_req & ld_st_1_req) ? dsp_bke_robIdx_offset_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_robIdx_offset_2 : 14'b0;
  assign ld_st_enq_2_robIdx_offset = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_robIdx_offset_2 : 14'b0;

  assign ld_st_enq_0_robIdx_qidx = ld_st_0_req ? dsp_bke_robIdx_qidx_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_robIdx_qidx_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;
  assign ld_st_enq_1_robIdx_qidx = (ld_st_0_req & ld_st_1_req) ? dsp_bke_robIdx_qidx_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;
  assign ld_st_enq_2_robIdx_qidx = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_robIdx_qidx_2 : 3'b0;

  assign ld_st_enq_0_robIdx_high = ld_st_0_req ? dsp_bke_robIdx_high_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_robIdx_high_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_robIdx_high_2 : 1'b0;
  assign ld_st_enq_1_robIdx_high = (ld_st_0_req & ld_st_1_req) ? dsp_bke_robIdx_high_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;
  assign ld_st_enq_2_robIdx_high = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_robIdx_high_2 : 1'b0;

  assign ld_st_enq_0_prjlpv = ld_st_0_req ? prj_0_lpv :
                        (ld_st_1_req & ~ld_st_0_req) ? prj_1_lpv :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? prj_2_lpv : 3'b0;
  assign ld_st_enq_1_prjlpv = (ld_st_0_req & ld_st_1_req) ? prj_1_lpv :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? prj_2_lpv : 3'b0;
  assign ld_st_enq_2_prjlpv = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? prj_2_lpv : 3'b0;

  assign ld_st_enq_0_prklpv = ld_st_0_req ? prk_0_lpv :
                        (ld_st_1_req & ~ld_st_0_req) ? prk_1_lpv :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? prk_2_lpv : 3'b0;
  assign ld_st_enq_1_prklpv = (ld_st_0_req & ld_st_1_req) ? prk_1_lpv :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? prk_2_lpv : 3'b0;
  assign ld_st_enq_2_prklpv = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? prk_2_lpv : 3'b0; 

  assign ld_st_enq_0_func = ld_st_0_req ? dsp_bke_func_0 :
                        (ld_st_1_req & ~ld_st_0_req) ? dsp_bke_func_1 :
                        (ld_st_2_req & ~ld_st_1_req & ~ld_st_0_req) ? dsp_bke_func_2 : `FUNC_WIDTH'b0;
  assign ld_st_enq_1_func = (ld_st_0_req & ld_st_1_req) ? dsp_bke_func_1 :
                        ((ld_st_0_req & ~ld_st_1_req | ~ld_st_0_req & ld_st_1_req) & ld_st_2_req) ? dsp_bke_func_2 : `FUNC_WIDTH'b0; 
  assign ld_st_enq_2_func = (ld_st_0_req & ld_st_1_req & ld_st_2_req) ? dsp_bke_func_2 : `FUNC_WIDTH'b0;



  // 14
  logic mem_deq_valid;
  logic [`Preg_FL_Width-1:0] mem_deq_prj;
  logic [`Preg_FL_Width-1:0] mem_deq_prk;
  logic [`Preg_FL_Width-1:0] mem_deq_prd;
  logic [31:0] mem_deq_pc;
  logic [21:0] mem_deq_op;
  logic [31:0] mem_deq_imm;
  logic [`FUNC_WIDTH-1:0] mem_deq_func;
  logic mem_deq_rdVld;
  logic [13:0] mem_deq_robIdx_offset;
  logic [2:0] mem_deq_robIdx_qidx;
  logic [2:0] mem_deq_prjlpv;
  logic [2:0] mem_deq_prklpv;
  logic [8:0] iq_id;
  logic islatest;
  logic rply_valid;
  logic rply_iq;
  logic [8:0] rply_id;

  // regfile signals
  logic [`Preg_FL_Width-1:0] rf_prj_5;
  logic [`Preg_FL_Width-1:0] rf_prk_5;
  logic [31:0] rf_prjdata_5;
  logic [31:0] rf_prkdata_5;
  logic [`Preg_FL_Width-1:0] rf_prd_5;
  logic rf_rdVld_5;
  logic [31:0] rf_prddata_5;


  // ld_st forwarding signals
  logic [`Preg_FL_Width-1:0] fwd_prj_5;
  logic [`Preg_FL_Width-1:0] fwd_prk_5;
  logic [`Preg_FL_Width-1:0] fwd_prd_5;
  logic [31:0] fwd_prddata_5;
  logic fwd_rdVld_5;
  logic [31:0] fwd_prjdata_5;
  logic [31:0] fwd_prkdata_5;

  IssueQueue_mem  IssueQueue_mem_inst (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_5),

    .enq_ready(ld_st_ready),
    .io_enq_0_valid(ld_st_enq_0_valid),
    .io_enq_0_prj(ld_st_enq_0_prj),
    .io_enq_0_prk(ld_st_enq_0_prk),
    .io_enq_0_prd(ld_st_enq_0_prd),
    .io_enq_0_pc(ld_st_enq_0_pc),
    .io_enq_0_op(ld_st_enq_0_op),
    .io_enq_0_func(ld_st_enq_0_func),
    .io_enq_0_imm(ld_st_enq_0_imm),
    .io_enq_0_rdVld(ld_st_enq_0_rdVld),
    .io_enq_0_rjVld(ld_st_enq_0_rjVld),
    .io_enq_0_rkVld(ld_st_enq_0_rkVld),
    .io_enq_0_rjRdy(ld_st_enq_0_rjRdy),
    .io_enq_0_rkRdy(ld_st_enq_0_rkRdy),
    .io_enq_0_robIdx_offset(ld_st_enq_0_robIdx_offset),
    .io_enq_0_robIdx_qidx(ld_st_enq_0_robIdx_qidx),
    .io_enq_0_high(ld_st_enq_0_robIdx_high),
    .io_enq_0_prjlpv(ld_st_enq_0_prjlpv),
    .io_enq_0_prklpv(ld_st_enq_0_prklpv),


    .io_enq_1_valid(ld_st_enq_1_valid),
    .io_enq_1_prj(ld_st_enq_1_prj),
    .io_enq_1_prk(ld_st_enq_1_prk),
    .io_enq_1_prd(ld_st_enq_1_prd),
    .io_enq_1_pc(ld_st_enq_1_pc),
    .io_enq_1_op(ld_st_enq_1_op),
    .io_enq_1_func(ld_st_enq_1_func),
    .io_enq_1_imm(ld_st_enq_1_imm),
    .io_enq_1_rdVld(ld_st_enq_1_rdVld),
    .io_enq_1_rjVld(ld_st_enq_1_rjVld),
    .io_enq_1_rkVld(ld_st_enq_1_rkVld),
    .io_enq_1_rjRdy(ld_st_enq_1_rjRdy),
    .io_enq_1_rkRdy(ld_st_enq_1_rkRdy),
    .io_enq_1_robIdx_offset(ld_st_enq_1_robIdx_offset),
    .io_enq_1_robIdx_qidx(ld_st_enq_1_robIdx_qidx),
    .io_enq_1_high(ld_st_enq_1_robIdx_high),
    .io_enq_1_prjlpv(ld_st_enq_1_prjlpv),
    .io_enq_1_prklpv(ld_st_enq_1_prklpv),

    .io_enq_2_valid(ld_st_enq_2_valid),
    .io_enq_2_prj(ld_st_enq_2_prj),
    .io_enq_2_prk(ld_st_enq_2_prk),
    .io_enq_2_prd(ld_st_enq_2_prd),
    .io_enq_2_pc(ld_st_enq_2_pc),
    .io_enq_2_op(ld_st_enq_2_op),
    .io_enq_2_func(ld_st_enq_2_func),
    .io_enq_2_imm(ld_st_enq_2_imm),
    .io_enq_2_rdVld(ld_st_enq_2_rdVld),
    .io_enq_2_rjVld(ld_st_enq_2_rjVld),
    .io_enq_2_rkVld(ld_st_enq_2_rkVld),
    .io_enq_2_rjRdy(ld_st_enq_2_rjRdy),
    .io_enq_2_rkRdy(ld_st_enq_2_rkRdy),
    .io_enq_2_robIdx_offset(ld_st_enq_2_robIdx_offset),
    .io_enq_2_robIdx_qidx(ld_st_enq_2_robIdx_qidx),
    .io_enq_2_high(ld_st_enq_2_robIdx_high),
    .io_enq_2_prjlpv(ld_st_enq_2_prjlpv),
    .io_enq_2_prklpv(ld_st_enq_2_prklpv),

    .fulln(fulln),
    .miss(dcache_miss_0),
    // .stfulln(stfulln),


    .deq_valid(mem_deq_valid),
    .deq_prj(mem_deq_prj),
    .deq_prk(mem_deq_prk),
    .deq_prd(mem_deq_prd),
    .deq_pc(mem_deq_pc),
    .deq_op(mem_deq_op),
    .deq_func(mem_deq_func),
    .deq_imm(mem_deq_imm),
    .deq_rdVld(mem_deq_rdVld),
    .deq_robIdx_offset(mem_deq_robIdx_offset),
    .deq_robIdx_qidx(mem_deq_robIdx_qidx),
    .deq_prjlpv(mem_deq_prjlpv),
    .deq_prklpv(mem_deq_prklpv),
    .iq_id(iq_id),
    .deq_islatest(islatest),

    .wakebus_0_prd(wakebus_0_prd),
    .wakebus_0_lpv(wakebus_0_lpv),
    .wakebus_1_prd(wakebus_1_prd),
    .wakebus_1_lpv(wakebus_1_lpv),
    .wakebus_2_prd(wakebus_2_prd),
    .wakebus_2_lpv(wakebus_2_lpv),
    .wakebus_3_prd(wakebus_3_prd),
    .wakebus_3_lpv(wakebus_3_lpv),
    .wakebus_4_prd(wakebus_4_prd),
    .wakebus_5_prd(wakebus_5_prd),
    .rply_valid(rply_valid),
    .rply(rply_iq),
    .rply_id(rply_id)
  );

  LSPipeline  LSPipeline_inst (
    .clock(clock),
    .reset(reset),
    .flush(bke_flush_5),

    .inst_valid(mem_deq_valid),
    .io_pc(mem_deq_pc),
    .io_prj(mem_deq_prj),
    .io_prk(mem_deq_prk),
    .io_prd(mem_deq_prd),
    .io_rdVld(mem_deq_rdVld),
    .io_op(mem_deq_op),
    .io_func(mem_deq_func),
    .io_imm(mem_deq_imm),
    .io_robIdx_offset(mem_deq_robIdx_offset),
    .io_robIdx_qidx(mem_deq_robIdx_qidx),
    .io_prjlpv(mem_deq_prjlpv),
    .io_prklpv(mem_deq_prklpv),
    .islatest(islatest),
    .io_id(iq_id),

    .io_rf_rd_prj(rf_prj_5),
    .io_rf_rd_prk(rf_prk_5),
    .io_rf_rd_prjData(rf_prjdata_5),
    .io_rf_rd_prkData(rf_prkdata_5),
    .io_rf_wr_prd(rf_prd_5),
    .io_rf_wr_prdVld(rf_rdVld_5),
    .io_rf_wr_prdData(rf_prddata_5),


    .io_cmt_robIdx_offset(cmt_robIdx_offset_5),
    .io_cmt_robIdx_qidx(cmt_robIdx_qidx_5),
    .io_cmt_except(cmt_except_5),
    .io_cmt_wen(cmt_wen_5),
    .io_cmt_wdata_complete(cmt_wdata_complete_5),
    .io_cmt_wdata_nxtCmtEn(cmt_wdata_nxtCmtEn_5),
    .io_cmt_pass(cmt_pass_ls),
    // TODO:1. vaddr端口output,可以加if define
    `ifdef DIFFTEST_EN
    .cmt_vaddr(cmt_vaddr_5),
    `endif

    .fwd_prd(fwd_prd_5),
    .fwd_prj(fwd_prj_5),
    .fwd_prk(fwd_prk_5),
    .fwd_prjData(fwd_prjdata_5),
    .fwd_prkData(fwd_prkdata_5),
    .fwd_prdData(fwd_prddata_5),
    .fwd_wen(fwd_rdVld_5),

    .wakebus_5_prd(wakebus_5_prd),

    .rply_valid_iq(rply_valid),
    .rply_iq(rply_iq),
    .rply_id(rply_id),
    // .stfulln(stfulln),
    .rdata_valid(rdata_valid),
    .st_finish(st_finish),
    .rply(rply),
    .mem_rdata(rdata),
    .mem_except(mem_except),
    .miss(dcache_miss_1),
    .vaddr(vaddr),
    .mem_valid(mem_valid),
    .mem_wdata(wdata),
    .mem_op(mem_op),
    .mem_func(mem_func),
    .mem_robIdx_offset(mem_robIdx_offset),
    .mem_robIdx_qidx(mem_robIdx_qidx),
    .mem_islatest(mem_islatest),
    .fulln(fulln),
    .cmt_badv_5(cmt_badv_5)
    `ifdef DIFFTEST_EN
    ,
    .badv_in(badv_in)
    `endif
    // .cmt_badv_wen(cmt_badv_wen),
    
    // .badv_enable(badv_enable)
  );

  regfile  regfile_inst (
    .clk(clock),
    .rst(reset),

    .rd_prj_0(rf_prj_0),
    .rd_prk_0(rf_prk_0),
    .rd_prjData_0(rf_prjdata_0),
    .rd_prkData_0(rf_prkdata_0),
    .wr_prd_0(rf_prd_0),
    .wr_prdData_0(rf_prddata_0),
    .wr_prd_vld_0(rf_rdVld_0),

    .rd_prj_1(rf_prj_1),
    .rd_prk_1(rf_prk_1),
    .rd_prjData_1(rf_prjdata_1),
    .rd_prkData_1(rf_prkdata_1),
    .wr_prd_1(rf_prd_1),
    .wr_prdData_1(rf_prddata_1),
    .wr_prd_vld_1(rf_rdVld_1),
    
    .rd_prj_2(rf_prj_2),
    .rd_prk_2(rf_prk_2),
    .rd_prjData_2(rf_prjdata_2),
    .rd_prkData_2(rf_prkdata_2),
    .wr_prd_2(rf_prd_2),
    .wr_prdData_2(rf_prddata_2),
    .wr_prd_vld_2(rf_rdVld_2),
    
    .rd_prj_3(rf_prj_3),
    .rd_prk_3(rf_prk_3),
    .rd_prjData_3(rf_prjdata_3),
    .rd_prkData_3(rf_prkdata_3),
    .wr_prd_3(rf_prd_3),
    .wr_prdData_3(rf_prddata_3),
    .wr_prd_vld_3(rf_rdVld_3),

    .rd_prj_4(rf_prj_4),
    .rd_prk_4(rf_prk_4),
    .rd_prjData_4(rf_prjdata_4),
    .rd_prkData_4(rf_prkdata_4),
    .wr_prd_4(rf_prd_4),
    .wr_prdData_4(rf_prddata_4),
    .wr_prd_vld_4(rf_rdVld_4),

    .rd_prj_5(rf_prj_5),
    .rd_prk_5(rf_prk_5),
    .rd_prjData_5(rf_prjdata_5),
    .rd_prkData_5(rf_prkdata_5),
    .wr_prd_5(rf_prd_5),
    .wr_prdData_5(rf_prddata_5),
    .wr_prd_vld_5(rf_rdVld_5),

    .rd_prj_6(cmt_rf_prj_6),
    .rd_prk_6(cmt_rf_prk_6),
    .rd_prjData_6(cmt_rf_prjdata_6),
    .rd_prkData_6(cmt_rf_prkdata_6),
    .wr_prd_6(cmt_rf_prd_6),
    .wr_prdData_6(cmt_rf_prddata_6),
    .wr_prd_vld_6(cmt_rf_rdVld_6),

    .debug0_rf_num(debug0_rf_num),
    .debug0_rf_data(debug0_rf_data),
    .debug1_rf_num(debug1_rf_num),
    .debug1_rf_data(debug1_rf_data)

    `ifdef DIFFTEST_EN
    ,
    .pregs(pregs)
    `endif
  );

  forward  forward_inst (
    .prd0(fwd_prd_0),
    .valid0(fwd_rdVld_0),
    .forward_data0(fwd_prddata_0),

    .prd1(fwd_prd_1),
    .valid1(fwd_rdVld_1),
    .forward_data1(fwd_prddata_1),

    .prd2(fwd_prd_2),
    .valid2(fwd_rdVld_2),
    .forward_data2(fwd_prddata_2),

    .prd3(fwd_prd_3),
    .valid3(fwd_rdVld_3),
    .forward_data3(fwd_prddata_3),

    .prd4(fwd_prd_4),
    .valid4(fwd_rdVld_4),
    .forward_data4(fwd_prddata_4),

    .prd5(fwd_prd_5),
    .valid5(fwd_rdVld_5),
    .forward_data5(fwd_prddata_5),

    .prj0(fwd_prj_0),
    .prj1(fwd_prj_1),
    .prj2(fwd_prj_2),
    .prj3(fwd_prj_3),
    .prj4(fwd_prj_4),
    .prj5(fwd_prj_5),
    .prk0(fwd_prk_0),
    .prk1(fwd_prk_1),
    .prk2(fwd_prk_2),
    .prk3(fwd_prk_3),
    .prk4(fwd_prk_4),
    .prk5(fwd_prk_5),

    .rj_forward_data0(fwd_prjdata_0),
    .rj_forward_data1(fwd_prjdata_1),
    .rj_forward_data2(fwd_prjdata_2),
    .rj_forward_data3(fwd_prjdata_3),
    .rj_forward_data4(fwd_prjdata_4),
    .rj_forward_data5(fwd_prjdata_5),
    .rk_forward_data0(fwd_prkdata_0),
    .rk_forward_data1(fwd_prkdata_1),
    .rk_forward_data2(fwd_prkdata_2),
    .rk_forward_data3(fwd_prkdata_3),
    .rk_forward_data4(fwd_prkdata_4),
    .rk_forward_data5(fwd_prkdata_5)
  );
endmodule
