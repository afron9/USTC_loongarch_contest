`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/11 00:35:43
// Design Name: 
// Module Name: Dispatcher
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
module Dispatcher(
  // general signals
  input logic clock,
  input logic reset,
  input logic flush,

  // front-end signals
  input logic inst_valid_0,
  input logic inst_valid_1,
  input logic inst_valid_2,

  input logic [31:0] io_pc_0,
  input logic [31:0] io_pc_1,
  input logic [31:0] io_pc_2,

  input logic [21:0] io_op_0,
  input logic [21:0] io_op_1,
  input logic [21:0] io_op_2,

  input logic [`FUNC_WIDTH-1:0] io_func_0,
  input logic [`FUNC_WIDTH-1:0] io_func_1,
  input logic [`FUNC_WIDTH-1:0] io_func_2,

  input logic [31:0] io_imm_0,
  input logic [31:0] io_imm_1,
  input logic [31:0] io_imm_2,

  input logic io_rdVld_0,
  input logic io_rdVld_1,
  input logic io_rdVld_2,

  input logic [4:0] io_rd_0,
  input logic [4:0] io_rd_1,
  input logic [4:0] io_rd_2,

  input logic [`Preg_FL_Width-1:0] io_preg_0,
  input logic [`Preg_FL_Width-1:0] io_preg_1,
  input logic [`Preg_FL_Width-1:0] io_preg_2,

  input logic [`Preg_FL_Width-1:0] io_Opreg_0,
  input logic [`Preg_FL_Width-1:0] io_Opreg_1,
  input logic [`Preg_FL_Width-1:0] io_Opreg_2,

  input logic io_rjVld_0,
  input logic io_rjVld_1,
  input logic io_rjVld_2,
  
  output logic dis_stall_reg,
  input logic [`Preg_FL_Width-1:0] io_prj_0,
  input logic [`Preg_FL_Width-1:0] io_prj_1,
  input logic [`Preg_FL_Width-1:0] io_prj_2,
  input logic io_rkVld_0,
  input logic io_rkVld_1,
  input logic io_rkVld_2,
  input logic [`Preg_FL_Width-1:0] io_prk_0,
  input logic [`Preg_FL_Width-1:0] io_prk_1, 
  input logic [`Preg_FL_Width-1:0] io_prk_2,
  input logic [`EXCEPT_WIDTH-1:0] io_except_0,
  input logic [`EXCEPT_WIDTH-1:0] io_except_1,
  input logic [`EXCEPT_WIDTH-1:0] io_except_2,
  input logic [31:0] io_bdb_offset_0,
  input logic [31:0] io_bdb_offset_1,
  input logic [31:0] io_bdb_offset_2,

  input logic [31:0] io_badv_0,
  input logic [31:0] io_badv_1,
  input logic [31:0] io_badv_2,

  input logic [31:0] io_inst_0,
  input logic [31:0] io_inst_1,
  input logic [31:0] io_inst_2,

  // back-end signals
  input logic alu_ready,
  input logic mul_ready,
  input logic branch_ready,
  input logic ld_st_ready,

  output logic alu_0_req,
  output logic alu_1_req,
  output logic alu_2_req,
  output logic mul_0_req,
  output logic mul_1_req,
  output logic mul_2_req,
  output logic branch_0_req,
  output logic branch_1_req,
  output logic branch_2_req,
  output logic ld_st_0_req,
  output logic ld_st_1_req,
  output logic ld_st_2_req,

  output logic [31:0] dsp_bke_pc_0,
  output logic [31:0] dsp_bke_pc_1,
  output logic [31:0] dsp_bke_pc_2,

  output logic [21:0] dsp_bke_op_0,
  output logic [21:0] dsp_bke_op_1,
  output logic [21:0] dsp_bke_op_2,

  output logic [`FUNC_WIDTH-1:0] dsp_bke_func_0,
  output logic [`FUNC_WIDTH-1:0] dsp_bke_func_1,
  output logic [`FUNC_WIDTH-1:0] dsp_bke_func_2,

  output logic [31:0] dsp_bke_imm_0,
  output logic [31:0] dsp_bke_imm_1,
  output logic [31:0] dsp_bke_imm_2,

  output logic dsp_bke_rjVld_0,
  output logic dsp_bke_rjVld_1,
  output logic dsp_bke_rjVld_2,

  output logic dsp_bke_rdVld_0,
  output logic dsp_bke_rdVld_1,
  output logic dsp_bke_rdVld_2,

  output logic [`Preg_FL_Width-1:0] dsp_bke_prj_0,
  output logic [`Preg_FL_Width-1:0] dsp_bke_prj_1,
  output logic [`Preg_FL_Width-1:0] dsp_bke_prj_2,

  output logic [`Preg_FL_Width-1:0] dsp_bke_prk_0,
  output logic [`Preg_FL_Width-1:0] dsp_bke_prk_1,
  output logic [`Preg_FL_Width-1:0] dsp_bke_prk_2,

  output logic dsp_bke_rkVld_0,
  output logic dsp_bke_rkVld_1,
  output logic dsp_bke_rkVld_2,

  output logic [`Preg_FL_Width-1:0] dsp_bke_prd_0,
  output logic [`Preg_FL_Width-1:0] dsp_bke_prd_1,
  output logic [`Preg_FL_Width-1:0] dsp_bke_prd_2,
  


  // commit signals
  input logic ROB_stall,
  input logic BDB_stall,
  output logic cmt_0_valid,
  output logic cmt_1_valid,
  output logic cmt_2_valid,

  output logic cmt_bdb_0_valid,
  output logic cmt_bdb_1_valid,
  output logic cmt_bdb_2_valid,

  output logic [31:0] dsp_cmt_pc_0,
  output logic [31:0] dsp_cmt_pc_1,
  output logic [31:0] dsp_cmt_pc_2,

  output logic [21:0] dsp_cmt_op_0,
  output logic [21:0] dsp_cmt_op_1,
  output logic [21:0] dsp_cmt_op_2,

  output logic [`FUNC_WIDTH-1:0] dsp_cmt_func_0,
  output logic [`FUNC_WIDTH-1:0] dsp_cmt_func_1,
  output logic [`FUNC_WIDTH-1:0] dsp_cmt_func_2,

  output logic [31:0] dsp_cmt_imm_0,
  output logic [31:0] dsp_cmt_imm_1,
  output logic [31:0] dsp_cmt_imm_2,

  output logic dsp_cmt_rdVld_0,
  output logic dsp_cmt_rdVld_1,
  output logic dsp_cmt_rdVld_2,

  output logic [`Preg_FL_Width-1:0] dsp_cmt_prj_0,
  output logic [`Preg_FL_Width-1:0] dsp_cmt_prj_1,
  output logic [`Preg_FL_Width-1:0] dsp_cmt_prj_2,

  output logic [`Preg_FL_Width-1:0] dsp_cmt_prk_0,
  output logic [`Preg_FL_Width-1:0] dsp_cmt_prk_1,
  output logic [`Preg_FL_Width-1:0] dsp_cmt_prk_2,

  output logic [`Preg_FL_Width-1:0] dsp_cmt_prd_0,
  output logic [`Preg_FL_Width-1:0] dsp_cmt_prd_1,
  output logic [`Preg_FL_Width-1:0] dsp_cmt_prd_2,

  output logic [`EXCEPT_WIDTH-1:0] dsp_cmt_except_0,
  output logic [`EXCEPT_WIDTH-1:0] dsp_cmt_except_1,
  output logic [`EXCEPT_WIDTH-1:0] dsp_cmt_except_2,

  output logic [31:0] dsp_cmt_bdb_offset_0,
  output logic [31:0] dsp_cmt_bdb_offset_1,
  output logic [31:0] dsp_cmt_bdb_offset_2,

  output logic [`Preg_FL_Width-1:0] dsp_cmt_pprd_0,
  output logic [`Preg_FL_Width-1:0] dsp_cmt_pprd_1,
  output logic [`Preg_FL_Width-1:0] dsp_cmt_pprd_2,

  output logic [4:0] dsp_cmt_rd_0,
  output logic [4:0] dsp_cmt_rd_1,
  output logic [4:0] dsp_cmt_rd_2,

  output logic [31:0] dsp_cmt_badv_0,
  output logic [31:0] dsp_cmt_badv_1,
  output logic [31:0] dsp_cmt_badv_2,

  output logic [31:0] dsp_cmt_inst_0,
  output logic [31:0] dsp_cmt_inst_1,
  output logic [31:0] dsp_cmt_inst_2,

  // signals related to wakeup
  input logic [`Preg_FL_Width-1:0] wakeBus_0_prd,
  input logic [2:0] wakeBus_0_lpv,
  input logic [`Preg_FL_Width-1:0] wakeBus_1_prd,
  input logic [2:0] wakeBus_1_lpv,
  input logic [`Preg_FL_Width-1:0] wakeBus_2_prd,
  input logic [2:0] wakeBus_2_lpv,
  input logic [`Preg_FL_Width-1:0] wakeBus_3_prd,
  input logic [2:0] wakeBus_3_lpv,
  input logic [`Preg_FL_Width-1:0] wakeBus_4_prd,
  input logic [2:0] wakeBus_4_lpv,
  input logic [`Preg_FL_Width-1:0] wakeBus_5_prd,
  input logic [2:0] wakeBus_5_lpv,
  output logic prj_0_ready,
  output logic [2:0] prj_0_lpv,
  output logic prj_1_ready,
  output logic [2:0] prj_1_lpv,
  output logic prj_2_ready,
  output logic [2:0] prj_2_lpv,
  output logic prk_0_ready,
  output logic [2:0] prk_0_lpv,
  output logic prk_1_ready,
  output logic [2:0] prk_1_lpv,
  output logic prk_2_ready,
  output logic [2:0] prk_2_lpv

  ,
    input logic [1:0] io_jumpType_0,
    input logic [1:0] io_jumpType_1,
    input logic [1:0] io_jumpType_2,
    input logic [31:0] io_jumpTgt_0,
    input logic [31:0] io_jumpTgt_1,
    input logic [31:0] io_jumpTgt_2,

    output logic [1:0] dsp_cmt_predType_0,
    output logic [1:0] dsp_cmt_predType_1,
    output logic [1:0] dsp_cmt_predType_2
  



    );
    logic info_0_prd_valid;
    logic info_1_prd_valid;
    logic info_2_prd_valid;

    assign info_0_prd_valid = cmt_0_valid & dsp_bke_rdVld_0;
    assign info_1_prd_valid = cmt_1_valid & dsp_bke_rdVld_1;
    assign info_2_prd_valid = cmt_2_valid & dsp_bke_rdVld_2;

    assign cmt_bdb_0_valid = cmt_0_valid & dsp_bke_op_0[18];
    assign cmt_bdb_1_valid = cmt_1_valid & dsp_bke_op_1[18];
    assign cmt_bdb_2_valid = cmt_2_valid & dsp_bke_op_2[18];


    Dispatch  Dispatch_inst (
    // genneral signals
    .clock(clock),
    .reset(reset),
    .flush(flush),
    .inst_valid_0(inst_valid_0),
    .inst_valid_1(inst_valid_1),
    .inst_valid_2(inst_valid_2),
    .io_pc_0(io_pc_0),
    .io_pc_1(io_pc_1),
    .io_pc_2(io_pc_2),
    .io_op_0(io_op_0),
    .io_op_1(io_op_1),
    .io_op_2(io_op_2),
    .io_func_0(io_func_0),
    .io_func_1(io_func_1),
    .io_func_2(io_func_2),
    .io_imm_0(io_imm_0),
    .io_imm_1(io_imm_1),
    .io_imm_2(io_imm_2),
    .io_rdVld_0(io_rdVld_0),
    .io_rdVld_1(io_rdVld_1),
    .io_rdVld_2(io_rdVld_2),
    .io_rd_0(io_rd_0),
    .io_rd_1(io_rd_1),
    .io_rd_2(io_rd_2),
    .io_preg_0(io_preg_0),
    .io_preg_1(io_preg_1),
    .io_preg_2(io_preg_2),
    .io_Opreg_0(io_Opreg_0),
    .io_Opreg_1(io_Opreg_1),
    .io_Opreg_2(io_Opreg_2),
    .io_rjVld_0(io_rjVld_0),
    .io_rjVld_1(io_rjVld_1),
    .io_rjVld_2(io_rjVld_2),
    .dis_stall_reg(dis_stall_reg),
    .io_prj_0(io_prj_0),
    .io_prj_1(io_prj_1),
    .io_prj_2(io_prj_2),
    .io_rkVld_0(io_rkVld_0),
    .io_rkVld_1(io_rkVld_1),
    .io_rkVld_2(io_rkVld_2),
    .io_prk_0(io_prk_0),
    .io_prk_1(io_prk_1),
    .io_prk_2(io_prk_2),
    .io_except_0(io_except_0),
    .io_except_1(io_except_1),
    .io_except_2(io_except_2),
    .io_bdb_offset_0(io_bdb_offset_0),
    .io_bdb_offset_1(io_bdb_offset_1),
    .io_bdb_offset_2(io_bdb_offset_2),
    .io_badv_0(io_badv_0),
    .io_badv_1(io_badv_1),
    .io_badv_2(io_badv_2),
    .io_inst_0(io_inst_0),
    .io_inst_1(io_inst_1),
    .io_inst_2(io_inst_2),

    // back-end signals
    .alu_ready(alu_ready),
    .mul_ready(mul_ready),
    .branch_ready(branch_ready),
    .ld_st_ready(ld_st_ready),

    .alu_0_req(alu_0_req),
    .alu_1_req(alu_1_req),
    .alu_2_req(alu_2_req),
    .mul_0_req(mul_0_req),
    .mul_1_req(mul_1_req),
    .mul_2_req(mul_2_req),
    .branch_0_req(branch_0_req),
    .branch_1_req(branch_1_req),
    .branch_2_req(branch_2_req),
    .ld_st_0_req(ld_st_0_req),
    .ld_st_1_req(ld_st_1_req),
    .ld_st_2_req(ld_st_2_req),

    .dsp_bke_pc_0(dsp_bke_pc_0),
    .dsp_bke_pc_1(dsp_bke_pc_1),
    .dsp_bke_pc_2(dsp_bke_pc_2),

    .dsp_bke_op_0(dsp_bke_op_0),
    .dsp_bke_op_1(dsp_bke_op_1),
    .dsp_bke_op_2(dsp_bke_op_2),

    .dsp_bke_func_0(dsp_bke_func_0),
    .dsp_bke_func_1(dsp_bke_func_1),
    .dsp_bke_func_2(dsp_bke_func_2),

    .dsp_bke_imm_0(dsp_bke_imm_0),
    .dsp_bke_imm_1(dsp_bke_imm_1),
    .dsp_bke_imm_2(dsp_bke_imm_2),

    .dsp_bke_rjVld_0(dsp_bke_rjVld_0),
    .dsp_bke_rjVld_1(dsp_bke_rjVld_1),
    .dsp_bke_rjVld_2(dsp_bke_rjVld_2),

    .dsp_bke_rdVld_0(dsp_bke_rdVld_0),
    .dsp_bke_rdVld_1(dsp_bke_rdVld_1),
    .dsp_bke_rdVld_2(dsp_bke_rdVld_2),

    .dsp_bke_prj_0(dsp_bke_prj_0),
    .dsp_bke_prj_1(dsp_bke_prj_1),
    .dsp_bke_prj_2(dsp_bke_prj_2),

    .dsp_bke_rkVld_0(dsp_bke_rkVld_0),
    .dsp_bke_rkVld_1(dsp_bke_rkVld_1),
    .dsp_bke_rkVld_2(dsp_bke_rkVld_2),

    .dsp_bke_prk_0(dsp_bke_prk_0),
    .dsp_bke_prk_1(dsp_bke_prk_1),
    .dsp_bke_prk_2(dsp_bke_prk_2),

    .dsp_bke_prd_0(dsp_bke_prd_0),
    .dsp_bke_prd_1(dsp_bke_prd_1),
    .dsp_bke_prd_2(dsp_bke_prd_2),

    // commit signals
    .ROB_stall(ROB_stall),
    .BDB_stall(BDB_stall),
    .cmt_0_valid(cmt_0_valid),
    .cmt_1_valid(cmt_1_valid),
    .cmt_2_valid(cmt_2_valid),

    .dsp_cmt_pc_0(dsp_cmt_pc_0),
    .dsp_cmt_pc_1(dsp_cmt_pc_1),
    .dsp_cmt_pc_2(dsp_cmt_pc_2),

    .dsp_cmt_op_0(dsp_cmt_op_0),
    .dsp_cmt_op_1(dsp_cmt_op_1),
    .dsp_cmt_op_2(dsp_cmt_op_2),

    .dsp_cmt_func_0(dsp_cmt_func_0),
    .dsp_cmt_func_1(dsp_cmt_func_1),
    .dsp_cmt_func_2(dsp_cmt_func_2),

    .dsp_cmt_imm_0(dsp_cmt_imm_0),
    .dsp_cmt_imm_1(dsp_cmt_imm_1),
    .dsp_cmt_imm_2(dsp_cmt_imm_2),

    .dsp_cmt_rdVld_0(dsp_cmt_rdVld_0),
    .dsp_cmt_rdVld_1(dsp_cmt_rdVld_1),
    .dsp_cmt_rdVld_2(dsp_cmt_rdVld_2),

    .dsp_cmt_prj_0(dsp_cmt_prj_0),
    .dsp_cmt_prj_1(dsp_cmt_prj_1),
    .dsp_cmt_prj_2(dsp_cmt_prj_2),

    .dsp_cmt_prk_0(dsp_cmt_prk_0),
    .dsp_cmt_prk_1(dsp_cmt_prk_1),
    .dsp_cmt_prk_2(dsp_cmt_prk_2),

    .dsp_cmt_prd_0(dsp_cmt_prd_0),
    .dsp_cmt_prd_1(dsp_cmt_prd_1),
    .dsp_cmt_prd_2(dsp_cmt_prd_2),

    .dsp_cmt_except_0(dsp_cmt_except_0),
    .dsp_cmt_except_1(dsp_cmt_except_1),
    .dsp_cmt_except_2(dsp_cmt_except_2),

    .dsp_cmt_bdb_offset_0(dsp_cmt_bdb_offset_0),
    .dsp_cmt_bdb_offset_1(dsp_cmt_bdb_offset_1),
    .dsp_cmt_bdb_offset_2(dsp_cmt_bdb_offset_2),

    .dsp_cmt_pprd_0(dsp_cmt_pprd_0),
    .dsp_cmt_pprd_1(dsp_cmt_pprd_1),
    .dsp_cmt_pprd_2(dsp_cmt_pprd_2),

    .dsp_cmt_rd_0(dsp_cmt_rd_0),
    .dsp_cmt_rd_1(dsp_cmt_rd_1),
    .dsp_cmt_rd_2(dsp_cmt_rd_2),

    .dsp_cmt_badv_0(dsp_cmt_badv_0),
    .dsp_cmt_badv_1(dsp_cmt_badv_1),
    .dsp_cmt_badv_2(dsp_cmt_badv_2),

    .dsp_cmt_inst_0(dsp_cmt_inst_0),
    .dsp_cmt_inst_1(dsp_cmt_inst_1),
    .dsp_cmt_inst_2(dsp_cmt_inst_2),

    .io_jumpType_0(io_jumpType_0),
    .io_jumpType_1(io_jumpType_1),
    .io_jumpType_2(io_jumpType_2),
    .io_jumpTgt_0(io_jumpTgt_0),
    .io_jumpTgt_1(io_jumpTgt_1),
    .io_jumpTgt_2(io_jumpTgt_2),

    .dsp_cmt_predType_0(dsp_cmt_predType_0),
    .dsp_cmt_predType_1(dsp_cmt_predType_1),
    .dsp_cmt_predType_2(dsp_cmt_predType_2)
  );

  ReadyBoard  ReadyBoard_inst (
    .clk(clock),
    .rst(reset),
    .info_0_prd_valid(info_0_prd_valid),
    .info_1_prd_valid(info_1_prd_valid),
    .info_2_prd_valid(info_2_prd_valid),

    .info_0_prj(dsp_cmt_prj_0),
    .info_0_prk(dsp_cmt_prk_0),
    .info_0_prd(dsp_cmt_prd_0),
    .info_1_prj(dsp_cmt_prj_1),
    .info_1_prk(dsp_cmt_prk_1),
    .info_1_prd(dsp_cmt_prd_1),
    .info_2_prj(dsp_cmt_prj_2),
    .info_2_prk(dsp_cmt_prk_2),
    .info_2_prd(dsp_cmt_prd_2),

    .wakeBus_0_prd(wakeBus_0_prd),
    .wakeBus_0_lpv(wakeBus_0_lpv),
    .wakeBus_1_prd(wakeBus_1_prd),
    .wakeBus_1_lpv(wakeBus_1_lpv),
    .wakeBus_2_prd(wakeBus_2_prd),
    .wakeBus_2_lpv(wakeBus_2_lpv),
    .wakeBus_3_prd(wakeBus_3_prd),
    .wakeBus_3_lpv(wakeBus_3_lpv),
    .wakeBus_4_prd(wakeBus_4_prd),
    .wakeBus_4_lpv(wakeBus_4_lpv),
    .wakeBus_5_prd(wakeBus_5_prd),
    .wakeBus_5_lpv(wakeBus_5_lpv),

    .prj_0_ready(prj_0_ready),
    .prj_0_lpv(prj_0_lpv),
    .prj_1_ready(prj_1_ready),
    .prj_1_lpv(prj_1_lpv),
    .prj_2_ready(prj_2_ready),
    .prj_2_lpv(prj_2_lpv),
    .prk_0_ready(prk_0_ready),
    .prk_0_lpv(prk_0_lpv),
    .prk_1_ready(prk_1_ready),
    .prk_1_lpv(prk_1_lpv),
    .prk_2_ready(prk_2_ready),
    .prk_2_lpv(prk_2_lpv),
    .flush(flush)
  );
endmodule
