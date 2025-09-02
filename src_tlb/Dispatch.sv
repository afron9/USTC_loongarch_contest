`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/03 20:51:04
// Design Name: 
// Module Name: Dispatch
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

module Dispatch(
    input logic clock,
    input logic reset,
    input logic flush,
    
//signals related to rnm & decoding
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

// signals related to Issue Queue

    input logic  alu_ready,
    input logic  mul_ready,
    input logic  branch_ready,
    input logic  ld_st_ready,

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

    output logic dsp_bke_rkVld_0,
    output logic dsp_bke_rkVld_1,
    output logic dsp_bke_rkVld_2,

    output logic [`Preg_FL_Width-1:0] dsp_bke_prk_0,
    output logic [`Preg_FL_Width-1:0] dsp_bke_prk_1,
    output logic [`Preg_FL_Width-1:0] dsp_bke_prk_2,

    output logic [`Preg_FL_Width-1:0] dsp_bke_prd_0,
    output logic [`Preg_FL_Width-1:0] dsp_bke_prd_1,
    output logic [`Preg_FL_Width-1:0] dsp_bke_prd_2,


// signals related to ROB
    
    input logic  ROB_stall,
    input logic BDB_stall,
    output logic cmt_0_valid,
    output logic cmt_1_valid,
    output logic cmt_2_valid,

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
    output logic [31:0] dsp_cmt_inst_2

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


    logic [21:0] op_reg_0;
    logic [21:0] op_reg_1;
    logic [21:0] op_reg_2;
    logic [21:0] op_true_0;
    logic [21:0] op_true_1;
    logic [21:0] op_true_2;

    logic valid_true_0;
    logic valid_true_1;
    logic valid_true_2;
    logic IQ_stall;
    logic dis_stall;



    assign cmt_0_valid = valid_true_0 & ~dis_stall;
    assign cmt_1_valid = valid_true_1 & ~dis_stall;
    assign cmt_2_valid = valid_true_2 & ~dis_stall;
    


    logic alu_not_stall;
    logic mul_not_stall;
    logic branch_not_stall;
    logic ld_st_not_stall;
    logic [`PKG_WIDTH-1:0] inst_pkg_0;
    logic [`PKG_WIDTH-1:0] inst_pkg_1;
    logic [`PKG_WIDTH-1:0] inst_pkg_2;
    logic [`PKG_WIDTH-1:0] inst_pkg_reg_0;
    logic [`PKG_WIDTH-1:0] inst_pkg_reg_1;
    logic [`PKG_WIDTH-1:0] inst_pkg_reg_2;
    logic inst_valid_reg_0;
    logic inst_valid_reg_1;
    logic inst_valid_reg_2;
    logic [`PKG_WIDTH-1:0] io_inst_pkg_0;
    logic [`PKG_WIDTH-1:0] io_inst_pkg_1;
    logic [`PKG_WIDTH-1:0] io_inst_pkg_2;

    assign dsp_bke_imm_0 = io_inst_pkg_0[31:0];
    assign dsp_bke_imm_1 = io_inst_pkg_1[31:0];
    assign dsp_bke_imm_2 = io_inst_pkg_2[31:0];
    assign dsp_cmt_imm_0 = io_inst_pkg_0[31:0];
    assign dsp_cmt_imm_1 = io_inst_pkg_1[31:0];
    assign dsp_cmt_imm_2 = io_inst_pkg_2[31:0];

    assign dsp_cmt_pprd_0 = io_inst_pkg_0[38:32];
    assign dsp_cmt_pprd_1 = io_inst_pkg_1[38:32];
    assign dsp_cmt_pprd_2 = io_inst_pkg_2[38:32];

    assign dsp_bke_prd_0 = io_inst_pkg_0[45:39];
    assign dsp_bke_prd_1 = io_inst_pkg_1[45:39];
    assign dsp_bke_prd_2 = io_inst_pkg_2[45:39];
    assign dsp_cmt_prd_0 = io_inst_pkg_0[45:39];
    assign dsp_cmt_prd_1 = io_inst_pkg_1[45:39];
    assign dsp_cmt_prd_2 = io_inst_pkg_2[45:39];

    assign dsp_cmt_rd_0 = io_inst_pkg_0[50:46];
    assign dsp_cmt_rd_1 = io_inst_pkg_1[50:46];
    assign dsp_cmt_rd_2 = io_inst_pkg_2[50:46];

    assign dsp_bke_prk_0 = io_inst_pkg_0[57:51];
    assign dsp_bke_prk_1 = io_inst_pkg_1[57:51];
    assign dsp_bke_prk_2 = io_inst_pkg_2[57:51];
    assign dsp_cmt_prk_0 = io_inst_pkg_0[57:51];
    assign dsp_cmt_prk_1 = io_inst_pkg_1[57:51];
    assign dsp_cmt_prk_2 = io_inst_pkg_2[57:51];

    assign dsp_bke_prj_0 = io_inst_pkg_0[64:58];
    assign dsp_bke_prj_1 = io_inst_pkg_1[64:58];
    assign dsp_bke_prj_2 = io_inst_pkg_2[64:58];
    assign dsp_cmt_prj_0 = io_inst_pkg_0[64:58];
    assign dsp_cmt_prj_1 = io_inst_pkg_1[64:58];
    assign dsp_cmt_prj_2 = io_inst_pkg_2[64:58];

    assign dsp_bke_rdVld_0 = io_inst_pkg_0[65];
    assign dsp_bke_rdVld_1 = io_inst_pkg_1[65];
    assign dsp_bke_rdVld_2 = io_inst_pkg_2[65];
    assign dsp_cmt_rdVld_0 = io_inst_pkg_0[65];
    assign dsp_cmt_rdVld_1 = io_inst_pkg_1[65];
    assign dsp_cmt_rdVld_2 = io_inst_pkg_2[65];

    assign dsp_bke_rjVld_0 = io_inst_pkg_0[67];
    assign dsp_bke_rjVld_1 = io_inst_pkg_1[67];
    assign dsp_bke_rjVld_2 = io_inst_pkg_2[67];

    assign dsp_bke_rkVld_0 = io_inst_pkg_0[66];
    assign dsp_bke_rkVld_1 = io_inst_pkg_1[66];
    assign dsp_bke_rkVld_2 = io_inst_pkg_2[66];

    assign dsp_bke_func_0 = io_inst_pkg_0[72:68];
    assign dsp_bke_func_1 = io_inst_pkg_1[72:68];
    assign dsp_bke_func_2 = io_inst_pkg_2[72:68];
    assign dsp_cmt_func_0 = io_inst_pkg_0[72:68];
    assign dsp_cmt_func_1 = io_inst_pkg_1[72:68];
    assign dsp_cmt_func_2 = io_inst_pkg_2[72:68];

    assign dsp_bke_op_0 = io_inst_pkg_0[94:73];
    assign dsp_bke_op_1 = io_inst_pkg_1[94:73];
    assign dsp_bke_op_2 = io_inst_pkg_2[94:73];
    assign dsp_cmt_op_0 = io_inst_pkg_0[94:73];
    assign dsp_cmt_op_1 = io_inst_pkg_1[94:73];
    assign dsp_cmt_op_2 = io_inst_pkg_2[94:73];

    assign dsp_bke_pc_0 = io_inst_pkg_0[126:95];
    assign dsp_bke_pc_1 = io_inst_pkg_1[126:95];
    assign dsp_bke_pc_2 = io_inst_pkg_2[126:95];
    assign dsp_cmt_pc_0 = io_inst_pkg_0[126:95];
    assign dsp_cmt_pc_1 = io_inst_pkg_1[126:95];
    assign dsp_cmt_pc_2 = io_inst_pkg_2[126:95];

    assign dsp_cmt_except_0 = io_inst_pkg_0[133:127];
    assign dsp_cmt_except_1 = io_inst_pkg_1[133:127];
    assign dsp_cmt_except_2 = io_inst_pkg_2[133:127];

    assign dsp_cmt_bdb_offset_0 = io_inst_pkg_0[165:134];
    assign dsp_cmt_bdb_offset_1 = io_inst_pkg_1[165:134];
    assign dsp_cmt_bdb_offset_2 = io_inst_pkg_2[165:134];

    assign dsp_cmt_badv_0 = io_inst_pkg_0[197:166];
    assign dsp_cmt_badv_1 = io_inst_pkg_1[197:166];
    assign dsp_cmt_badv_2 = io_inst_pkg_2[197:166];

    assign dsp_cmt_inst_0 = io_inst_pkg_0[229:198];
    assign dsp_cmt_inst_1 = io_inst_pkg_1[229:198];
    assign dsp_cmt_inst_2 = io_inst_pkg_2[229:198];

    assign dsp_cmt_predType_0 = io_inst_pkg_0[231:230];
    assign dsp_cmt_predType_1 = io_inst_pkg_1[231:230];
    assign dsp_cmt_predType_2 = io_inst_pkg_2[231:230];






    // if dis_stall_reg is 1, the dispatch stage will not issue new instructions, but will keep the previous instructions
    assign valid_true_0 = (~dis_stall_reg & inst_valid_0 | dis_stall_reg & inst_valid_reg_0);
    assign valid_true_1 = (~dis_stall_reg & inst_valid_1 | dis_stall_reg & inst_valid_reg_1);
    assign valid_true_2 = (~dis_stall_reg & inst_valid_2 | dis_stall_reg & inst_valid_reg_2);

    assign op_reg_0 = inst_pkg_reg_0[94: 73];
    assign op_reg_1 = inst_pkg_reg_1[94: 73];
    assign op_reg_2 = inst_pkg_reg_2[94: 73];

    assign op_true_0 = ({22{~dis_stall_reg}} & io_op_0 | {22{dis_stall_reg}} & op_reg_0);
    assign op_true_1 = ({22{~dis_stall_reg}} & io_op_1 | {22{dis_stall_reg}} & op_reg_1);
    assign op_true_2 = ({22{~dis_stall_reg}} & io_op_2 | {22{dis_stall_reg}} & op_reg_2);
    assign dis_stall = ROB_stall | IQ_stall | BDB_stall;

    // assign inst_pkg_0 = { io_inst_0, io_badv_0,io_bdb_offset_0, io_except_0, io_pc_0, io_op_0, io_func_0, io_rjVld_0, io_rkVld_0, io_rdVld_0, io_prj_0, io_prk_0, io_rd_0, io_preg_0, io_Opreg_0, io_imm_0};
    // assign inst_pkg_1 = { io_inst_1, io_badv_1, io_bdb_offset_1, io_except_1, io_pc_1, io_op_1, io_func_1, io_rjVld_1, io_rkVld_1, io_rdVld_1, io_prj_1, io_prk_1, io_rd_1, io_preg_1, io_Opreg_1, io_imm_1};
    // assign inst_pkg_2 = { io_inst_2, io_badv_2, io_bdb_offset_2, io_except_2, io_pc_2, io_op_2, io_func_2, io_rjVld_2, io_rkVld_2, io_rdVld_2, io_prj_2, io_prk_2, io_rd_2, io_preg_2, io_Opreg_2, io_imm_2};

    assign inst_pkg_0 = { io_jumpType_0, io_inst_0, io_badv_0, io_jumpTgt_0, io_except_0, io_pc_0, io_op_0, io_func_0, io_rjVld_0, io_rkVld_0, io_rdVld_0, io_prj_0, io_prk_0, io_rd_0, io_preg_0, io_Opreg_0, io_imm_0};
    assign inst_pkg_1 = { io_jumpType_1, io_inst_1, io_badv_1, io_jumpTgt_1, io_except_1, io_pc_1, io_op_1, io_func_1, io_rjVld_1, io_rkVld_1, io_rdVld_1, io_prj_1, io_prk_1, io_rd_1, io_preg_1, io_Opreg_1, io_imm_1};
    assign inst_pkg_2 = { io_jumpType_2, io_inst_2, io_badv_2, io_jumpTgt_2, io_except_2, io_pc_2, io_op_2, io_func_2, io_rjVld_2, io_rkVld_2, io_rdVld_2, io_prj_2, io_prk_2, io_rd_2, io_preg_2, io_Opreg_2, io_imm_2};

    assign io_inst_pkg_0 = {`PKG_WIDTH{~dis_stall & ~dis_stall_reg}} & inst_pkg_0  | {`PKG_WIDTH{~dis_stall & dis_stall_reg}} & inst_pkg_reg_0;
    assign io_inst_pkg_1 = {`PKG_WIDTH{~dis_stall & ~dis_stall_reg}} & inst_pkg_1  | {`PKG_WIDTH{~dis_stall & dis_stall_reg}} & inst_pkg_reg_1;
    assign io_inst_pkg_2 = {`PKG_WIDTH{~dis_stall & ~dis_stall_reg}} & inst_pkg_2  | {`PKG_WIDTH{~dis_stall & dis_stall_reg}} & inst_pkg_reg_2;
    
     // requests to issue queue
    // assign alu_0_req =  valid_true_0 & (op_true_0[14] | op_true_0[15]) & ~(ROB_stall | BDB_stall) /*& branch_ready & mul_ready & ld_st_ready*/;
    // assign alu_1_req = valid_true_1 & (op_true_1[14] | op_true_1[15]) & ~(ROB_stall | BDB_stall) /*& branch_ready & mul_ready & ld_st_ready*/;
    // assign alu_2_req = valid_true_2 & (op_true_2[14] | op_true_2[15]) & ~(ROB_stall | BDB_stall) /*& branch_ready & mul_ready & ld_st_ready*/;
    // assign mul_0_req = valid_true_0 & (op_true_0[16] | (op_true_0[17] & ~op_true_0[20])) & ~(ROB_stall | BDB_stall) /*& alu_ready & branch_ready & ld_st_ready*/;
    // assign mul_1_req = valid_true_1 & (op_true_1[16] | (op_true_1[17] & ~op_true_1[20])) & ~(ROB_stall | BDB_stall) /*& alu_ready & branch_ready & ld_st_ready*/;
    // assign mul_2_req = valid_true_2 & (op_true_2[16] | (op_true_2[17] & ~op_true_2[20])) & ~(ROB_stall | BDB_stall) /*& alu_ready & branch_ready & ld_st_ready*/;
    // assign branch_0_req = valid_true_0 & op_true_0[18] & ~(ROB_stall | BDB_stall) /*& alu_ready & mul_ready & ld_st_ready*/;
    // assign branch_1_req = valid_true_1 & op_true_1[18] & ~(ROB_stall | BDB_stall) /*& alu_ready & mul_ready & ld_st_ready*/;
    // assign branch_2_req = valid_true_2 & op_true_2[18] & ~(ROB_stall | BDB_stall) /*& alu_ready & mul_ready & ld_st_ready*/;
    // assign ld_st_0_req = valid_true_0 & (op_true_0[19] | op_true_0[20]) & ~(ROB_stall | BDB_stall) /*& alu_ready & mul_ready & branch_ready*/;
    // assign ld_st_1_req = valid_true_1 & (op_true_1[19] | op_true_1[20]) & ~(ROB_stall | BDB_stall) /*& alu_ready & mul_ready & branch_ready*/;
    // assign ld_st_2_req = valid_true_2 & (op_true_2[19] | op_true_2[20]) & ~(ROB_stall | BDB_stall) /*& alu_ready & mul_ready & branch_ready*/;

    assign alu_0_req =  valid_true_0 & (op_true_0[14] | op_true_0[15] | op_true_0[21]) & ~(dis_stall) ;
    assign alu_1_req = valid_true_1 & (op_true_1[14] | op_true_1[15] | op_true_1[21]) & ~(dis_stall) ;
    assign alu_2_req = valid_true_2 & (op_true_2[14] | op_true_2[15] | op_true_2[21]) & ~(dis_stall) ;
    assign mul_0_req = valid_true_0 & (op_true_0[16] | (op_true_0[17] & ~op_true_0[20])) & ~(dis_stall) ;
    assign mul_1_req = valid_true_1 & (op_true_1[16] | (op_true_1[17] & ~op_true_1[20])) & ~(dis_stall);
    assign mul_2_req = valid_true_2 & (op_true_2[16] | (op_true_2[17] & ~op_true_2[20])) & ~(dis_stall) ;
    assign branch_0_req = valid_true_0 & op_true_0[18] & ~(dis_stall);
    assign branch_1_req = valid_true_1 & op_true_1[18] & ~(dis_stall);
    assign branch_2_req = valid_true_2 & op_true_2[18] & ~(dis_stall);
    assign ld_st_0_req = valid_true_0 & (op_true_0[19] | op_true_0[20]) & ~(dis_stall);
    assign ld_st_1_req = valid_true_1 & (op_true_1[19] | op_true_1[20]) & ~(dis_stall);
    assign ld_st_2_req = valid_true_2 & (op_true_2[19] | op_true_2[20]) & ~(dis_stall);

    assign alu_not_stall = alu_ready ;
    assign mul_not_stall = mul_ready ;
    assign branch_not_stall = branch_ready ;
    assign ld_st_not_stall = ld_st_ready ;

    assign IQ_stall = ~(alu_not_stall & mul_not_stall & branch_not_stall & ld_st_not_stall);

 

    always @ (posedge clock) begin
        if(reset | flush) begin
            inst_pkg_reg_0 <= `PKG_WIDTH'b0;
            inst_pkg_reg_1 <= `PKG_WIDTH'b0;
            inst_pkg_reg_2 <= `PKG_WIDTH'b0;
            inst_valid_reg_0 <= 1'b0;
            inst_valid_reg_1 <= 1'b0;
            inst_valid_reg_2 <= 1'b0;
        end
        else if(dis_stall & ~dis_stall_reg) begin
            inst_pkg_reg_0 <= inst_pkg_0;
            inst_pkg_reg_1 <= inst_pkg_1;
            inst_pkg_reg_2 <= inst_pkg_2;
            inst_valid_reg_0 <= inst_valid_0;
            inst_valid_reg_1 <= inst_valid_1;
            inst_valid_reg_2 <= inst_valid_2;
        end
        else begin
            inst_pkg_reg_0 <= inst_pkg_reg_0;
            inst_pkg_reg_1 <= inst_pkg_reg_1;
            inst_pkg_reg_2 <= inst_pkg_reg_2;
            inst_valid_reg_0 <= inst_valid_reg_0;
            inst_valid_reg_1 <= inst_valid_reg_1;
            inst_valid_reg_2 <= inst_valid_reg_2;
        end
    end

    always @ (posedge clock) begin
        if(reset) begin
            dis_stall_reg <= 1'b0;
        end
        else if(flush) begin
            dis_stall_reg <= 1'b0;
        end
        else begin
            dis_stall_reg <= dis_stall;
        end
    end

   


endmodule
