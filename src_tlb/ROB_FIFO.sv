`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/04 16:45:35
// Design Name: 
// Module Name: ROB_FIFO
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

module ROB_FIFO(
input  logic     clock,
input  logic     reset,
output logic     io_enq_ready,         //not full
input  logic     io_enq_valid,         //request

input   logic [`EXCEPT_WIDTH-1:0] io_enq_bits_excep,
input   logic  [31:0] io_enq_bits_pc,
input logic [21:0] io_enq_bits_op,
input logic [`FUNC_WIDTH-1:0] io_enq_bits_func,
input logic io_enq_bits_rdVld,
input logic [4:0] io_enq_bits_rd,
input logic [`Preg_FL_Width-1:0] io_enq_bits_preg,
input logic [`Preg_FL_Width-1:0] io_enq_bits_Opreg,
input logic [31:0] io_enq_imm,
input logic [`Preg_FL_Width-1:0] io_enq_bits_prj,
input logic [`Preg_FL_Width-1:0] io_enq_bits_prk,
input logic [31:0] io_enq_bits_inst, // instruction
input logic [31:0]io_enq_bits_badv, // badv instruction
// input logic [31:0]io_enq_bits_paddr,

// enq address
output logic [13:0] io_enqIdx,
output logic io_enqHigh,

input logic io_deq_ready,
output logic io_deq_valid,
output logic [4:0] io_deq_bits_rd,
output logic [`Preg_FL_Width-1:0] io_deq_bits_prd,
output logic [`Preg_FL_Width-1:0] io_deq_bits_pprd,
output logic [31:0] io_deq_bits_pc,
output logic [`EXCEPT_WIDTH-1:0] io_deq_bits_excep,
output logic [21:0] io_deq_bits_op,
output logic [`FUNC_WIDTH-1:0] io_deq_bits_func,
output logic io_deq_bits_rdVld,
output logic [31:0] io_deq_bits_imm,
output logic io_deq_bits_complete,
output logic io_deq_bits_nxtCmtEn,
output logic [13:0] hptr,
output logic [`Preg_FL_Width-1:0] io_deq_bits_prj,
output logic [`Preg_FL_Width-1:0] io_deq_bits_prk,
output logic [31:0] io_deq_bits_inst, // instruction
output logic [31:0] io_deq_bits_badv, // badv instruction
// output logic [31:0] io_deq_bits_paddr,

// 14位，读PC
// input [13:0] io_ridx_0,
// input [13:0] io_ridx_1,
// input [13:0] io_ridx_2,
// output [31:0] io_rdata_0_pc,
// output [31:0] io_rdata_1_pc,
// output [31:0] io_rdata_2_pc,

// 写使能，写完成和next_enable
input [13:0] io_widx_0,
input [13:0] io_widx_1,
input [13:0] io_widx_2,
input [13:0] io_widx_3,
input [13:0] io_widx_4,
input [13:0] io_widx_5,

input io_wen_cmt,
input io_wen_0,
input io_wen_1,
input io_wen_2,
input io_wen_3,
input io_wen_4,
input io_wen_5,

input io_wdata_cmt_complete,
input io_wdata_cmt_nxtCmtEn,
input io_wdata_0_complete,
input io_wdata_0_nxtCmtEn,
input io_wdata_1_complete,
input io_wdata_1_nxtCmtEn,
input io_wdata_2_complete,
input io_wdata_2_nxtCmtEn,
input io_wdata_3_complete,
input io_wdata_3_nxtCmtEn,
input io_wdata_4_complete,
input io_wdata_4_nxtCmtEn,
input io_wdata_5_complete,
input io_wdata_5_nxtCmtEn,
input [`EXCEPT_WIDTH-1:0] io_wdata_5_excep,
input io_flush,
output logic eptyn,
input logic [31:0] io_wdata_5_badv, // badv instruction
// input logic [31:0] io_wdata_5_paddr,
// input logic bke_rob_wen_badv, // badv instruction
input logic cmt_pass_mul,
input logic cmt_pass_ls
`ifdef DIFFTEST_EN
,
// TODO:1. 添加vaddr写端口,input
input logic [31:0] io_wdata_5_vaddr
`endif

    );

 logic [`EXCEPT_WIDTH-1:0] q_0_excep;
 logic  [31:0] q_0_pc;
 logic [21:0] q_0_op;
 logic [`FUNC_WIDTH-1:0] q_0_func;
 logic q_0_rdVld;
 logic [4:0] q_0_rd;
 logic [`Preg_FL_Width-1:0] q_0_preg;
 logic [`Preg_FL_Width-1:0] q_0_Opreg;
 logic q_0_complete;
 logic q_0_nxtCmtEn;
 logic [31:0] q_0_imm;
 logic [`Preg_FL_Width-1:0] q_0_prj;
 logic [`Preg_FL_Width-1:0] q_0_prk;
 logic [31:0] q_0_inst; // instruction
    logic [31:0] q_0_badv; // badv instruction
    // logic [31:0] q_0_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_1_excep;
 logic  [31:0] q_1_pc;
 logic [21:0] q_1_op;
 logic [`FUNC_WIDTH-1:0] q_1_func;
 logic q_1_rdVld;
 logic [4:0] q_1_rd;
 logic [`Preg_FL_Width-1:0] q_1_preg;
 logic [`Preg_FL_Width-1:0] q_1_Opreg;
 logic q_1_complete;
 logic q_1_nxtCmtEn;
 logic [31:0] q_1_imm;
 logic [`Preg_FL_Width-1:0] q_1_prj;
 logic [`Preg_FL_Width-1:0] q_1_prk;
    logic [31:0] q_1_inst; // instruction
    logic [31:0] q_1_badv; // badv instruction
    // logic [31:0] q_1_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_2_excep;
 logic  [31:0] q_2_pc;
 logic [21:0] q_2_op;
 logic [`FUNC_WIDTH-1:0] q_2_func;
 logic q_2_rdVld;
 logic [4:0] q_2_rd;
 logic [`Preg_FL_Width-1:0] q_2_preg;
 logic [`Preg_FL_Width-1:0] q_2_Opreg;
 logic q_2_complete;
 logic q_2_nxtCmtEn;
 logic [31:0] q_2_imm;
 logic [`Preg_FL_Width-1:0] q_2_prj;
 logic [`Preg_FL_Width-1:0] q_2_prk;
    logic [31:0] q_2_inst; // instruction
        logic [31:0] q_2_badv; // badv instruction
        // logic [31:0] q_2_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_3_excep;
 logic  [31:0] q_3_pc;
 logic [21:0] q_3_op;
 logic [`FUNC_WIDTH-1:0] q_3_func;
 logic q_3_rdVld;
 logic [4:0] q_3_rd;
 logic [`Preg_FL_Width-1:0] q_3_preg;
 logic [`Preg_FL_Width-1:0] q_3_Opreg;
 logic q_3_complete;
 logic q_3_nxtCmtEn;
 logic [31:0] q_3_imm;
 logic [`Preg_FL_Width-1:0] q_3_prj;
 logic [`Preg_FL_Width-1:0] q_3_prk;
    logic [31:0] q_3_inst; // instruction
        logic [31:0] q_3_badv; // badv instruction
        // logic [31:0] q_3_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_4_excep;
 logic  [31:0] q_4_pc;
 logic [21:0] q_4_op;
 logic [`FUNC_WIDTH-1:0] q_4_func;
 logic q_4_rdVld;
 logic [4:0] q_4_rd;
 logic [`Preg_FL_Width-1:0] q_4_preg;
 logic [`Preg_FL_Width-1:0] q_4_Opreg;
 logic q_4_complete;
 logic q_4_nxtCmtEn;
 logic [31:0] q_4_imm;
    logic [`Preg_FL_Width-1:0] q_4_prj;
    logic [`Preg_FL_Width-1:0] q_4_prk;
    logic [31:0] q_4_inst; // instruction
    logic [31:0] q_4_badv; // badv instruction
    // logic [31:0] q_4_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_5_excep;
 logic  [31:0] q_5_pc;
 logic [21:0] q_5_op;
 logic [`FUNC_WIDTH-1:0] q_5_func;
 logic q_5_rdVld;
 logic [4:0] q_5_rd;
 logic [`Preg_FL_Width-1:0] q_5_preg;
 logic [`Preg_FL_Width-1:0] q_5_Opreg;
 logic q_5_complete;
 logic q_5_nxtCmtEn;
 logic [31:0] q_5_imm;
    logic [`Preg_FL_Width-1:0] q_5_prj;
    logic [`Preg_FL_Width-1:0] q_5_prk;
    logic [31:0] q_5_inst; // instruction
    logic [31:0] q_5_badv; // badv instruction
    // logic [31:0] q_5_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_6_excep;
 logic  [31:0] q_6_pc;
 logic [21:0] q_6_op;
 logic [`FUNC_WIDTH-1:0] q_6_func;
 logic q_6_rdVld;
 logic [4:0] q_6_rd;
 logic [`Preg_FL_Width-1:0] q_6_preg;
 logic [`Preg_FL_Width-1:0] q_6_Opreg;
 logic q_6_complete;
 logic q_6_nxtCmtEn;
 logic [31:0] q_6_imm;
    logic [`Preg_FL_Width-1:0] q_6_prj;
    logic [`Preg_FL_Width-1:0] q_6_prk;
    logic [31:0] q_6_inst; // instruction
    logic [31:0] q_6_badv; // badv instruction
    // logic [31:0] q_6_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_7_excep;
 logic  [31:0] q_7_pc;
 logic [21:0] q_7_op;
 logic [`FUNC_WIDTH-1:0] q_7_func;
 logic q_7_rdVld;
 logic [4:0] q_7_rd;
 logic [`Preg_FL_Width-1:0] q_7_preg;
 logic [`Preg_FL_Width-1:0] q_7_Opreg;
 logic q_7_complete;
 logic q_7_nxtCmtEn;
 logic [31:0] q_7_imm;
    logic [`Preg_FL_Width-1:0] q_7_prj;
    logic [`Preg_FL_Width-1:0] q_7_prk;
    logic [31:0] q_7_inst; // instruction
    logic [31:0] q_7_badv; // badv instruction
    // logic [31:0] q_7_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_8_excep;
 logic  [31:0] q_8_pc;
 logic [21:0] q_8_op;
 logic [`FUNC_WIDTH-1:0] q_8_func;
 logic q_8_rdVld;
 logic [4:0] q_8_rd;
 logic [`Preg_FL_Width-1:0] q_8_preg;
 logic [`Preg_FL_Width-1:0] q_8_Opreg;
 logic q_8_complete;
 logic q_8_nxtCmtEn;
 logic [31:0] q_8_imm;
    logic [`Preg_FL_Width-1:0] q_8_prj;
    logic [`Preg_FL_Width-1:0] q_8_prk;
    logic [31:0] q_8_inst; // instruction
    logic [31:0] q_8_badv; // badv instruction
    // logic [31:0] q_8_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_9_excep;
 logic  [31:0] q_9_pc;
 logic [21:0] q_9_op;
 logic [`FUNC_WIDTH-1:0] q_9_func;
 logic q_9_rdVld;
 logic [4:0] q_9_rd;
 logic [`Preg_FL_Width-1:0] q_9_preg;
 logic [`Preg_FL_Width-1:0] q_9_Opreg;
 logic q_9_complete;
 logic q_9_nxtCmtEn;
 logic [31:0] q_9_imm;
 logic [`Preg_FL_Width-1:0] q_9_prj;
 logic [`Preg_FL_Width-1:0] q_9_prk;
    logic [31:0] q_9_inst; // instruction
    logic [31:0] q_9_badv; // badv instruction
    // logic [31:0] q_9_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_10_excep;
 logic  [31:0] q_10_pc;
 logic [21:0] q_10_op;
 logic [`FUNC_WIDTH-1:0] q_10_func;
 logic q_10_rdVld;
 logic [4:0] q_10_rd;
 logic [`Preg_FL_Width-1:0] q_10_preg;
 logic [`Preg_FL_Width-1:0] q_10_Opreg;
 logic q_10_complete;
 logic q_10_nxtCmtEn;
 logic [31:0] q_10_imm;
 logic [`Preg_FL_Width-1:0] q_10_prj;
 logic [`Preg_FL_Width-1:0] q_10_prk;
    logic [31:0] q_10_inst; // instruction
    logic [31:0] q_10_badv; // badv instruction
    // logic [31:0] q_10_paddr;


 logic [`EXCEPT_WIDTH-1:0] q_11_excep;
 logic  [31:0] q_11_pc;
 logic [21:0] q_11_op;
 logic [`FUNC_WIDTH-1:0] q_11_func;
 logic q_11_rdVld;
 logic [4:0] q_11_rd;
 logic [`Preg_FL_Width-1:0] q_11_preg;
 logic [`Preg_FL_Width-1:0] q_11_Opreg;
 logic q_11_complete;
 logic q_11_nxtCmtEn;
 logic [31:0] q_11_imm;
    logic [`Preg_FL_Width-1:0] q_11_prj;
    logic [`Preg_FL_Width-1:0] q_11_prk;
    logic [31:0] q_11_inst; // instruction
    logic [31:0] q_11_badv; // badv instruction
    // logic [31:0] q_11_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_12_excep;
 logic  [31:0] q_12_pc;
 logic [21:0] q_12_op;
 logic [`FUNC_WIDTH-1:0] q_12_func;
 logic q_12_rdVld;
 logic [4:0] q_12_rd;
 logic [`Preg_FL_Width-1:0] q_12_preg;
 logic [`Preg_FL_Width-1:0] q_12_Opreg;
 logic q_12_complete;
 logic q_12_nxtCmtEn;
 logic [31:0] q_12_imm;
    logic [`Preg_FL_Width-1:0] q_12_prj;
    logic [`Preg_FL_Width-1:0] q_12_prk;
    logic [31:0] q_12_inst; // instruction
    logic [31:0] q_12_badv; // badv instruction
    // logic [31:0] q_12_paddr;

 logic [`EXCEPT_WIDTH-1:0] q_13_excep;
 logic  [31:0] q_13_pc;
 logic [21:0] q_13_op;
 logic [`FUNC_WIDTH-1:0] q_13_func;
 logic q_13_rdVld;
 logic [4:0] q_13_rd;
 logic [`Preg_FL_Width-1:0] q_13_preg;
 logic [`Preg_FL_Width-1:0] q_13_Opreg;
 logic q_13_complete;
 logic q_13_nxtCmtEn;
 logic [31:0] q_13_imm;
    logic [`Preg_FL_Width-1:0] q_13_prj;
    logic [`Preg_FL_Width-1:0] q_13_prk;
    logic [31:0] q_13_inst; // instruction
    logic [31:0] q_13_badv; // badv instruction
    // logic [31:0] q_13_paddr;

 logic fulln;
//  logic eptyn;
 logic [13:0] tptr;
 logic hptrHigh;
 logic tptrHigh;

 /**
 logic [31:0] io_rdata_0_0 = io_ridx_0[0] ? q_0_pc : 32'h0;
 logic [31:0] io_rdata_0_1 = io_ridx_0[1] ? q_1_pc : 32'h0;
 logic [31:0] io_rdata_0_2 = io_ridx_0[2] ? q_2_pc : 32'h0;
 logic [31:0] io_rdata_0_3 = io_ridx_0[3] ? q_3_pc : 32'h0;
 logic [31:0] io_rdata_0_4 = io_ridx_0[4] ? q_4_pc : 32'h0;
 logic [31:0] io_rdata_0_5 = io_ridx_0[5] ? q_5_pc : 32'h0;
 logic [31:0] io_rdata_0_6 = io_ridx_0[6] ? q_6_pc : 32'h0;
 logic [31:0] io_rdata_0_7 = io_ridx_0[7] ? q_7_pc : 32'h0;
 logic [31:0] io_rdata_0_8 = io_ridx_0[8] ? q_8_pc : 32'h0;
 logic [31:0] io_rdata_0_9 = io_ridx_0[9] ? q_9_pc : 32'h0;
 logic [31:0] io_rdata_0_10 = io_ridx_0[10] ? q_10_pc :32'h0;
 logic [31:0] io_rdata_0_11 = io_ridx_0[11] ? q_11_pc : 32'h0;
 logic [31:0] io_rdata_0_12 = io_ridx_0[12] ? q_12_pc : 32'h0;
 logic [31:0] io_rdata_0_13 = io_ridx_0[13] ? q_13_pc : 32'h0;

 logic [31:0] io_rdata_1_0 =  io_ridx_1[0] ? q_0_pc : 32'h0;
 logic [31:0] io_rdata_1_1 = io_ridx_1[1] ? q_1_pc : 32'h0;
 logic [31:0] io_rdata_1_2 = io_ridx_1[2] ? q_2_pc : 32'h0;
 logic [31:0] io_rdata_1_3 = io_ridx_1[3] ? q_3_pc : 32'h0;
 logic [31:0] io_rdata_1_4 = io_ridx_1[4] ? q_4_pc : 32'h0;
 logic [31:0] io_rdata_1_5 = io_ridx_1[5] ? q_5_pc : 32'h0;
 logic [31:0] io_rdata_1_6 = io_ridx_1[6] ? q_6_pc : 32'h0;
 logic [31:0] io_rdata_1_7 = io_ridx_1[7] ? q_7_pc : 32'h0;
 logic [31:0] io_rdata_1_8 = io_ridx_1[8] ? q_8_pc : 32'h0;
 logic [31:0] io_rdata_1_9 = io_ridx_1[9] ? q_9_pc : 32'h0;
 logic [31:0] io_rdata_1_10 = io_ridx_1[10] ? q_10_pc : 32'h0;
 logic [31:0] io_rdata_1_11 = io_ridx_1[11] ? q_11_pc : 32'h0;
 logic [31:0] io_rdata_1_12 = io_ridx_1[12] ? q_12_pc : 32'h0;
 logic [31:0] io_rdata_1_13 = io_ridx_1[13] ? q_13_pc : 32'h0;

 logic [31:0] io_rdata_2_0 = io_ridx_2[0] ? q_0_pc : 32'h0;
 logic [31:0] io_rdata_2_1 = io_ridx_2[1] ? q_1_pc : 32'h0;
 logic [31:0] io_rdata_2_2 = io_ridx_2[2] ? q_2_pc : 32'h0;
 logic [31:0] io_rdata_2_3 = io_ridx_2[3] ? q_3_pc : 32'h0;
 logic [31:0] io_rdata_2_4 = io_ridx_2[4] ? q_4_pc : 32'h0;
 logic [31:0] io_rdata_2_5 = io_ridx_2[5] ? q_5_pc : 32'h0;
 logic [31:0] io_rdata_2_6 = io_ridx_2[6] ? q_6_pc : 32'h0;
 logic [31:0] io_rdata_2_7 = io_ridx_2[7] ? q_7_pc : 32'h0;
 logic [31:0] io_rdata_2_8 = io_ridx_2[8] ? q_8_pc : 32'h0;
 logic [31:0] io_rdata_2_9 = io_ridx_2[9] ? q_9_pc : 32'h0;
 logic [31:0] io_rdata_2_10 = io_ridx_2[10] ? q_10_pc : 32'h0;
 logic [31:0] io_rdata_2_11 = io_ridx_2[11] ? q_11_pc : 32'h0;
 logic [31:0] io_rdata_2_12 = io_ridx_2[12] ? q_12_pc : 32'h0;
 logic [31:0] io_rdata_2_13 = io_ridx_2[13] ? q_13_pc : 32'h0;
 **/

logic hptrNxt_y;
logic [13:0] hptrNxt_y_shift;
logic [13:0] hptrNxt;

assign  hptrNxt_y  = io_deq_ready & eptyn;
assign hptrNxt_y_shift = {hptr[12:0],hptr[13]};
assign hptrNxt = hptrNxt_y ? hptrNxt_y_shift : hptr;

logic tptrNxt_y;
logic [13:0] tptrNxt_y_shift;
logic [13:0] tptrNxt;
assign tptrNxt_y = io_enq_valid & fulln;
assign tptrNxt_y_shift = {tptr[12:0],tptr[13]};
assign tptrNxt = tptrNxt_y ? tptrNxt_y_shift : tptr;

 logic [31:0] deq_bits_pc_0;
 logic [31:0] deq_bits_pc_1;
 logic [31:0] deq_bits_pc_2;
 logic [31:0] deq_bits_pc_3;
 logic [31:0] deq_bits_pc_4;
 logic [31:0] deq_bits_pc_5;
 logic [31:0] deq_bits_pc_6;      
 logic [31:0] deq_bits_pc_7 ;
 logic [31:0] deq_bits_pc_8 ; 
 logic [31:0] deq_bits_pc_9 ;
 logic [31:0] deq_bits_pc_10 ;
 logic [31:0] deq_bits_pc_11 ;
 logic [31:0] deq_bits_pc_12;
 logic [31:0] deq_bits_pc_13;

 assign deq_bits_pc_0 = hptr[0] ? q_0_pc : 32'h0;
 assign deq_bits_pc_1 = hptr[1] ? q_1_pc : 32'h0;
 assign deq_bits_pc_2 = hptr[2] ? q_2_pc : 32'h0;
 assign deq_bits_pc_3 = hptr[3] ? q_3_pc : 32'h0;
 assign deq_bits_pc_4 = hptr[4] ? q_4_pc : 32'h0;
 assign deq_bits_pc_5 = hptr[5] ? q_5_pc : 32'h0;
 assign deq_bits_pc_6 = hptr[6] ? q_6_pc : 32'h0;
 assign deq_bits_pc_7 = hptr[7] ? q_7_pc : 32'h0;
assign deq_bits_pc_8 = hptr[8] ? q_8_pc : 32'h0;
 assign deq_bits_pc_9 = hptr[9] ? q_9_pc : 32'h0;
    assign deq_bits_pc_10 = hptr[10] ? q_10_pc : 32'h0;
    assign deq_bits_pc_11 = hptr[11] ? q_11_pc : 32'h0;
    assign deq_bits_pc_12 = hptr[12] ? q_12_pc : 32'h0;
    assign deq_bits_pc_13 = hptr[13] ? q_13_pc : 32'h0;

 logic [`Preg_FL_Width-1:0] deq_bits_pprd_0 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_1 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_2 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_3 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_4 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_5 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_6 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_7 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_8 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_9 ;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_10;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_11;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_12;
 logic [`Preg_FL_Width-1:0] deq_bits_pprd_13;

 assign deq_bits_pprd_0 = hptr[0] ? q_0_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_1 = hptr[1] ? q_1_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_2 = hptr[2] ? q_2_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_3 = hptr[3] ? q_3_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_4 = hptr[4] ? q_4_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_5 = hptr[5] ? q_5_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_6 = hptr[6] ? q_6_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_7 = hptr[7] ? q_7_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_8 = hptr[8] ? q_8_Opreg : `Preg_FL_Width'h0; 
 assign deq_bits_pprd_9 = hptr[9] ? q_9_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_10 = hptr[10] ? q_10_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_11 = hptr[11] ? q_11_Opreg : `Preg_FL_Width'h0;
 assign deq_bits_pprd_12 = hptr[12] ? q_12_Opreg : `Preg_FL_Width'h0; 
 assign deq_bits_pprd_13 = hptr[13] ? q_13_Opreg : `Preg_FL_Width'h0; 

 logic [`Preg_FL_Width-1:0] deq_bits_prd_0;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_1;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_2;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_3;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_4;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_5;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_6;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_7;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_8;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_9;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_10; 
 logic [`Preg_FL_Width-1:0] deq_bits_prd_11;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_12;
 logic [`Preg_FL_Width-1:0] deq_bits_prd_13;

assign deq_bits_prd_0 = hptr[0] ? q_0_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_1 = hptr[1] ? q_1_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_2 = hptr[2] ? q_2_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_3 = hptr[3] ? q_3_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_4 = hptr[4] ? q_4_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_5 = hptr[5] ? q_5_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_6 = hptr[6] ? q_6_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_7 = hptr[7] ? q_7_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_8 = hptr[8] ? q_8_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_9 = hptr[9] ? q_9_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_10 = hptr[10] ? q_10_preg : `Preg_FL_Width'h0;
 assign deq_bits_prd_11 = hptr[11] ? q_11_preg : `Preg_FL_Width'h0;
assign deq_bits_prd_12 = hptr[12] ? q_12_preg : `Preg_FL_Width'h0;
assign deq_bits_prd_13 = hptr[13] ? q_13_preg : `Preg_FL_Width'h0;

 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_0;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_1;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_2;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_3;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_4;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_5;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_6;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_7;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_8;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_9;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_10;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_11;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_12;
 logic [`EXCEPT_WIDTH-1:0] deq_bits_excep_13;

 assign deq_bits_excep_0 = hptr[0] ? q_0_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_1 = hptr[1] ? q_1_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_2 = hptr[2] ? q_2_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_3 = hptr[3] ? q_3_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_4 = hptr[4] ? q_4_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_5 = hptr[5] ? q_5_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_6 = hptr[6] ? q_6_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_7 = hptr[7] ? q_7_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_8 = hptr[8] ? q_8_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_9 = hptr[9] ? q_9_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_10 = hptr[10] ? q_10_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_11 = hptr[11] ? q_11_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_12 = hptr[12] ? q_12_excep : `EXCEPT_WIDTH'h0;
 assign deq_bits_excep_13 = hptr[13] ? q_13_excep : `EXCEPT_WIDTH'h0;

 logic [21:0] deq_bits_op_0;
 logic [21:0] deq_bits_op_1;
 logic [21:0] deq_bits_op_2;
 logic [21:0] deq_bits_op_3;
 logic [21:0] deq_bits_op_4;
 logic [21:0] deq_bits_op_5;
 logic [21:0] deq_bits_op_6;
 logic [21:0] deq_bits_op_7;
 logic [21:0] deq_bits_op_8;
 logic [21:0] deq_bits_op_9;
 logic [21:0] deq_bits_op_10;
 logic [21:0] deq_bits_op_11;
 logic [21:0] deq_bits_op_12;
 logic [21:0] deq_bits_op_13;

 assign deq_bits_op_0 = hptr[0] ? q_0_op : 22'h0;
 assign deq_bits_op_1 = hptr[1] ? q_1_op : 22'h0;
 assign deq_bits_op_2 = hptr[2] ? q_2_op : 22'h0;
 assign deq_bits_op_3 = hptr[3] ? q_3_op : 22'h0;
 assign deq_bits_op_4 = hptr[4] ? q_4_op : 22'h0;
 assign deq_bits_op_5 = hptr[5] ? q_5_op : 22'h0;
 assign deq_bits_op_6 = hptr[6] ? q_6_op : 22'h0;
 assign deq_bits_op_7 = hptr[7] ? q_7_op : 22'h0;
 assign deq_bits_op_8 = hptr[8] ? q_8_op : 22'h0;
 assign deq_bits_op_9 = hptr[9] ? q_9_op : 22'h0;
 assign deq_bits_op_10 = hptr[10] ? q_10_op : 22'h0;
 assign deq_bits_op_11 = hptr[11] ? q_11_op : 22'h0;
 assign deq_bits_op_12 = hptr[12] ? q_12_op : 22'h0;
 assign deq_bits_op_13 = hptr[13] ? q_13_op : 22'h0;
 
logic [`FUNC_WIDTH-1:0] deq_bits_func_0;
logic [`FUNC_WIDTH-1:0] deq_bits_func_1;
logic [`FUNC_WIDTH-1:0] deq_bits_func_2;
logic [`FUNC_WIDTH-1:0] deq_bits_func_3;
logic [`FUNC_WIDTH-1:0] deq_bits_func_4;
logic [`FUNC_WIDTH-1:0] deq_bits_func_5;
logic [`FUNC_WIDTH-1:0] deq_bits_func_6;
logic [`FUNC_WIDTH-1:0] deq_bits_func_7;
logic [`FUNC_WIDTH-1:0] deq_bits_func_8;
logic [`FUNC_WIDTH-1:0] deq_bits_func_9;
logic [`FUNC_WIDTH-1:0] deq_bits_func_10;
logic [`FUNC_WIDTH-1:0] deq_bits_func_11;
logic [`FUNC_WIDTH-1:0] deq_bits_func_12;
logic [`FUNC_WIDTH-1:0] deq_bits_func_13;

assign deq_bits_func_0 = hptr[0] ? q_0_func : `FUNC_WIDTH'h0;
assign deq_bits_func_1 = hptr[1] ? q_1_func : `FUNC_WIDTH'h0;
assign deq_bits_func_2 = hptr[2] ? q_2_func : `FUNC_WIDTH'h0;
assign deq_bits_func_3 = hptr[3] ? q_3_func : `FUNC_WIDTH'h0;
assign deq_bits_func_4 = hptr[4] ? q_4_func : `FUNC_WIDTH'h0;
assign deq_bits_func_5 = hptr[5] ? q_5_func : `FUNC_WIDTH'h0;
assign deq_bits_func_6 = hptr[6] ? q_6_func : `FUNC_WIDTH'h0;
assign deq_bits_func_7 = hptr[7] ? q_7_func : `FUNC_WIDTH'h0;
assign deq_bits_func_8 = hptr[8] ? q_8_func : `FUNC_WIDTH'h0;
assign deq_bits_func_9 = hptr[9] ? q_9_func : `FUNC_WIDTH'h0;
assign deq_bits_func_10 = hptr[10] ? q_10_func : `FUNC_WIDTH'h0;
assign deq_bits_func_11 = hptr[11] ? q_11_func : `FUNC_WIDTH'h0;
assign deq_bits_func_12 = hptr[12] ? q_12_func : `FUNC_WIDTH'h0;
assign deq_bits_func_13 = hptr[13] ? q_13_func : `FUNC_WIDTH'h0;

logic deq_bits_rdVld_0;
logic deq_bits_rdVld_1;
logic deq_bits_rdVld_2;
logic deq_bits_rdVld_3;
logic deq_bits_rdVld_4;
logic deq_bits_rdVld_5;
logic deq_bits_rdVld_6;
logic deq_bits_rdVld_7;
logic deq_bits_rdVld_8;
logic deq_bits_rdVld_9;
logic deq_bits_rdVld_10;
logic deq_bits_rdVld_11;
logic deq_bits_rdVld_12;
logic deq_bits_rdVld_13;

assign deq_bits_rdVld_0 = hptr[0] ? q_0_rdVld : 1'b0;
assign deq_bits_rdVld_1 = hptr[1] ? q_1_rdVld : 1'b0;
assign deq_bits_rdVld_2 = hptr[2] ? q_2_rdVld : 1'b0;
assign deq_bits_rdVld_3 = hptr[3] ? q_3_rdVld : 1'b0;
assign deq_bits_rdVld_4 = hptr[4] ? q_4_rdVld : 1'b0;
assign deq_bits_rdVld_5 = hptr[5] ? q_5_rdVld : 1'b0;
assign deq_bits_rdVld_6 = hptr[6] ? q_6_rdVld : 1'b0;
assign deq_bits_rdVld_7 = hptr[7] ? q_7_rdVld : 1'b0;
assign deq_bits_rdVld_8 = hptr[8] ? q_8_rdVld : 1'b0;
assign deq_bits_rdVld_9 = hptr[9] ? q_9_rdVld : 1'b0;
assign deq_bits_rdVld_10 = hptr[10] ? q_10_rdVld : 1'b0;
assign deq_bits_rdVld_11 = hptr[11] ? q_11_rdVld : 1'b0;
assign deq_bits_rdVld_12 = hptr[12] ? q_12_rdVld : 1'b0;
assign deq_bits_rdVld_13 = hptr[13] ? q_13_rdVld : 1'b0;

logic [4:0] deq_bits_rd_0;
logic [4:0] deq_bits_rd_1;
logic [4:0] deq_bits_rd_2;
logic [4:0] deq_bits_rd_3;
logic [4:0] deq_bits_rd_4;
logic [4:0] deq_bits_rd_5;
logic [4:0] deq_bits_rd_6;
logic [4:0] deq_bits_rd_7;
logic [4:0] deq_bits_rd_8;
logic [4:0] deq_bits_rd_9;
logic [4:0] deq_bits_rd_10;
logic [4:0] deq_bits_rd_11;
logic [4:0] deq_bits_rd_12;
logic [4:0] deq_bits_rd_13;

assign deq_bits_rd_0 = hptr[0] ? q_0_rd : 5'h0;
assign deq_bits_rd_1 = hptr[1] ? q_1_rd : 5'h0;
assign deq_bits_rd_2 = hptr[2] ? q_2_rd : 5'h0;
assign deq_bits_rd_3 = hptr[3] ? q_3_rd : 5'h0;
assign deq_bits_rd_4 = hptr[4] ? q_4_rd : 5'h0;
assign deq_bits_rd_5 = hptr[5] ? q_5_rd : 5'h0;
assign deq_bits_rd_6 = hptr[6] ? q_6_rd : 5'h0;
assign deq_bits_rd_7 = hptr[7] ? q_7_rd : 5'h0;
assign deq_bits_rd_8 = hptr[8] ? q_8_rd : 5'h0;
assign deq_bits_rd_9 = hptr[9] ? q_9_rd : 5'h0;
assign deq_bits_rd_10 = hptr[10] ? q_10_rd : 5'h0;
assign deq_bits_rd_11 = hptr[11] ? q_11_rd : 5'h0;
assign deq_bits_rd_12 = hptr[12] ? q_12_rd : 5'h0;
assign deq_bits_rd_13 = hptr[13] ? q_13_rd : 5'h0;

logic [31:0] deq_bits_imm_0;
logic [31:0] deq_bits_imm_1;
logic [31:0] deq_bits_imm_2;
logic [31:0] deq_bits_imm_3;
logic [31:0] deq_bits_imm_4;
logic [31:0] deq_bits_imm_5;
logic [31:0] deq_bits_imm_6;
logic [31:0] deq_bits_imm_7;
logic [31:0] deq_bits_imm_8;
logic [31:0] deq_bits_imm_9;
logic [31:0] deq_bits_imm_10;
logic [31:0] deq_bits_imm_11;
logic [31:0] deq_bits_imm_12;
logic [31:0] deq_bits_imm_13;

assign deq_bits_imm_0 = hptr[0] ? q_0_imm : 32'h0;
assign deq_bits_imm_1 = hptr[1] ? q_1_imm : 32'h0;
assign deq_bits_imm_2 = hptr[2] ? q_2_imm : 32'h0;
assign deq_bits_imm_3 = hptr[3] ? q_3_imm : 32'h0;
assign deq_bits_imm_4 = hptr[4] ? q_4_imm : 32'h0;
assign deq_bits_imm_5 = hptr[5] ? q_5_imm : 32'h0;
assign deq_bits_imm_6 = hptr[6] ? q_6_imm : 32'h0;
assign deq_bits_imm_7 = hptr[7] ? q_7_imm : 32'h0;
assign deq_bits_imm_8 = hptr[8] ? q_8_imm : 32'h0;
assign deq_bits_imm_9 = hptr[9] ? q_9_imm : 32'h0;
assign deq_bits_imm_10 = hptr[10] ? q_10_imm : 32'h0;
assign deq_bits_imm_11 = hptr[11] ? q_11_imm : 32'h0;
assign deq_bits_imm_12 = hptr[12] ? q_12_imm : 32'h0;
assign deq_bits_imm_13 = hptr[13] ? q_13_imm : 32'h0;

logic [`Preg_FL_Width-1:0] deq_bits_prj_0;
logic [`Preg_FL_Width-1:0] deq_bits_prj_1;
logic [`Preg_FL_Width-1:0] deq_bits_prj_2;
logic [`Preg_FL_Width-1:0] deq_bits_prj_3;
logic [`Preg_FL_Width-1:0] deq_bits_prj_4;
logic [`Preg_FL_Width-1:0] deq_bits_prj_5;
logic [`Preg_FL_Width-1:0] deq_bits_prj_6;
logic [`Preg_FL_Width-1:0] deq_bits_prj_7;
logic [`Preg_FL_Width-1:0] deq_bits_prj_8;
logic [`Preg_FL_Width-1:0] deq_bits_prj_9;
logic [`Preg_FL_Width-1:0] deq_bits_prj_10;
logic [`Preg_FL_Width-1:0] deq_bits_prj_11;
logic [`Preg_FL_Width-1:0] deq_bits_prj_12;
logic [`Preg_FL_Width-1:0] deq_bits_prj_13;
assign deq_bits_prj_0 = hptr[0] ? q_0_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_1 = hptr[1] ? q_1_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_2 = hptr[2] ? q_2_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_3 = hptr[3] ? q_3_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_4 = hptr[4] ? q_4_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_5 = hptr[5] ? q_5_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_6 = hptr[6] ? q_6_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_7 = hptr[7] ? q_7_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_8 = hptr[8] ? q_8_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_9 = hptr[9] ? q_9_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_10 = hptr[10] ? q_10_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_11 = hptr[11] ? q_11_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_12 = hptr[12] ? q_12_prj : `Preg_FL_Width'h0;
assign deq_bits_prj_13 = hptr[13] ? q_13_prj : `Preg_FL_Width'h0;

logic [`Preg_FL_Width-1:0] deq_bits_prk_0;
logic [`Preg_FL_Width-1:0] deq_bits_prk_1;
logic [`Preg_FL_Width-1:0] deq_bits_prk_2;
logic [`Preg_FL_Width-1:0] deq_bits_prk_3;
logic [`Preg_FL_Width-1:0] deq_bits_prk_4;
logic [`Preg_FL_Width-1:0] deq_bits_prk_5;
logic [`Preg_FL_Width-1:0] deq_bits_prk_6;
logic [`Preg_FL_Width-1:0] deq_bits_prk_7;
logic [`Preg_FL_Width-1:0] deq_bits_prk_8;
logic [`Preg_FL_Width-1:0] deq_bits_prk_9;
logic [`Preg_FL_Width-1:0] deq_bits_prk_10;
logic [`Preg_FL_Width-1:0] deq_bits_prk_11;
logic [`Preg_FL_Width-1:0] deq_bits_prk_12;
logic [`Preg_FL_Width-1:0] deq_bits_prk_13;
assign deq_bits_prk_0 = hptr[0] ? q_0_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_1 = hptr[1] ? q_1_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_2 = hptr[2] ? q_2_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_3 = hptr[3] ? q_3_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_4 = hptr[4] ? q_4_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_5 = hptr[5] ? q_5_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_6 = hptr[6] ? q_6_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_7 = hptr[7] ? q_7_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_8 = hptr[8] ? q_8_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_9 = hptr[9] ? q_9_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_10 = hptr[10] ? q_10_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_11 = hptr[11] ? q_11_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_12 = hptr[12] ? q_12_prk : `Preg_FL_Width'h0;
assign deq_bits_prk_13 = hptr[13] ? q_13_prk : `Preg_FL_Width'h0;

logic [31:0] deq_bits_inst_0;
logic [31:0] deq_bits_inst_1;
logic [31:0] deq_bits_inst_2;
logic [31:0] deq_bits_inst_3;
logic [31:0] deq_bits_inst_4;
logic [31:0] deq_bits_inst_5;
logic [31:0] deq_bits_inst_6;
logic [31:0] deq_bits_inst_7;
logic [31:0] deq_bits_inst_8;
logic [31:0] deq_bits_inst_9;
logic [31:0] deq_bits_inst_10;
logic [31:0] deq_bits_inst_11;
logic [31:0] deq_bits_inst_12;
logic [31:0] deq_bits_inst_13;
assign deq_bits_inst_0 = hptr[0] ? q_0_inst : 32'h0;
assign deq_bits_inst_1 = hptr[1] ? q_1_inst : 32'h0;
assign deq_bits_inst_2 = hptr[2] ? q_2_inst : 32'h0;
assign deq_bits_inst_3 = hptr[3] ? q_3_inst : 32'h0;
assign deq_bits_inst_4 = hptr[4] ? q_4_inst : 32'h0;
assign deq_bits_inst_5 = hptr[5] ? q_5_inst : 32'h0;
assign deq_bits_inst_6 = hptr[6] ? q_6_inst : 32'h0;
assign deq_bits_inst_7 = hptr[7] ? q_7_inst : 32'h0;
assign deq_bits_inst_8 = hptr[8] ? q_8_inst : 32'h0;
assign deq_bits_inst_9 = hptr[9] ? q_9_inst : 32'h0;
assign deq_bits_inst_10 = hptr[10] ? q_10_inst : 32'h0;
assign deq_bits_inst_11 = hptr[11] ? q_11_inst : 32'h0;
assign deq_bits_inst_12 = hptr[12] ? q_12_inst : 32'h0;
assign deq_bits_inst_13 = hptr[13] ? q_13_inst : 32'h0;

logic [31:0] deq_bits_badv_0;
logic [31:0] deq_bits_badv_1;
logic [31:0] deq_bits_badv_2;
logic [31:0] deq_bits_badv_3;
logic [31:0] deq_bits_badv_4;
logic [31:0] deq_bits_badv_5;
logic [31:0] deq_bits_badv_6;
logic [31:0] deq_bits_badv_7;
logic [31:0] deq_bits_badv_8;
logic [31:0] deq_bits_badv_9;
logic [31:0] deq_bits_badv_10;
logic [31:0] deq_bits_badv_11;
logic [31:0] deq_bits_badv_12;
logic [31:0] deq_bits_badv_13;
assign deq_bits_badv_0 = hptr[0] ? q_0_badv : 32'h0;
assign deq_bits_badv_1 = hptr[1] ? q_1_badv : 32'h0;
assign deq_bits_badv_2 = hptr[2] ? q_2_badv : 32'h0;
assign deq_bits_badv_3 = hptr[3] ? q_3_badv : 32'h0;
assign deq_bits_badv_4 = hptr[4] ? q_4_badv : 32'h0;
assign deq_bits_badv_5 = hptr[5] ? q_5_badv : 32'h0;
assign deq_bits_badv_6 = hptr[6] ? q_6_badv : 32'h0;
assign deq_bits_badv_7 = hptr[7] ? q_7_badv : 32'h0;
assign deq_bits_badv_8 = hptr[8] ? q_8_badv : 32'h0;
assign deq_bits_badv_9 = hptr[9] ? q_9_badv : 32'h0;
assign deq_bits_badv_10 = hptr[10] ? q_10_badv : 32'h0;
assign deq_bits_badv_11 = hptr[11] ? q_11_badv : 32'h0;
assign deq_bits_badv_12 = hptr[12] ? q_12_badv : 32'h0;
assign deq_bits_badv_13 = hptr[13] ? q_13_badv : 32'h0;

// logic [31:0] deq_bits_paddr_0;
// logic [31:0] deq_bits_paddr_1;
// logic [31:0] deq_bits_paddr_2;
// logic [31:0] deq_bits_paddr_3;
// logic [31:0] deq_bits_paddr_4;
// logic [31:0] deq_bits_paddr_5;
// logic [31:0] deq_bits_paddr_6;
// logic [31:0] deq_bits_paddr_7;
// logic [31:0] deq_bits_paddr_8;
// logic [31:0] deq_bits_paddr_9;
// logic [31:0] deq_bits_paddr_10;
// logic [31:0] deq_bits_paddr_11;
// logic [31:0] deq_bits_paddr_12;
// logic [31:0] deq_bits_paddr_13;
// assign deq_bits_paddr_0 = hptr[0] ? q_0_paddr : 32'h0;
// assign deq_bits_paddr_1 = hptr[1] ? q_1_paddr : 32'h0;
// assign deq_bits_paddr_2 = hptr[2] ? q_2_paddr : 32'h0;
// assign deq_bits_paddr_3 = hptr[3] ? q_3_paddr : 32'h0;
// assign deq_bits_paddr_4 = hptr[4] ? q_4_paddr : 32'h0;
// assign deq_bits_paddr_5 = hptr[5] ? q_5_paddr : 32'h0;
// assign deq_bits_paddr_6 = hptr[6] ? q_6_paddr : 32'h0;
// assign deq_bits_paddr_7 = hptr[7] ? q_7_paddr : 32'h0;
// assign deq_bits_paddr_8 = hptr[8] ? q_8_paddr : 32'h0;
// assign deq_bits_paddr_9 = hptr[9] ? q_9_paddr : 32'h0;
// assign deq_bits_paddr_10 = hptr[10] ? q_10_paddr : 32'h0;
// assign deq_bits_paddr_11 = hptr[11] ? q_11_paddr : 32'h0;
// assign deq_bits_paddr_12 = hptr[12] ? q_12_paddr : 32'h0;
// assign deq_bits_paddr_13 = hptr[13] ? q_13_paddr : 32'h0;


logic hptrHighNxt;
assign hptrHighNxt = (hptrNxt[0] & hptr[13]) ^ hptrHigh;

logic r_valid;
logic r_valid_0 ;
logic r_valid_1 ;
logic r_valid_2 ;
logic r_valid_3 ;
logic r_valid_4 ;
logic r_valid_5 ;   
logic r_valid_6 ;
logic r_valid_7 ;
logic r_valid_8 ;
logic r_valid_9 ;
logic r_valid_10;
logic r_valid_11;
logic r_valid_12;
logic r_valid_13;
logic r_valid_14;
assign r_valid  = tptr[0] & io_enq_valid & fulln;

assign r_valid_0 = tptr[1] & io_enq_valid & fulln;
assign r_valid_1 = tptr[2] & io_enq_valid & fulln;
assign r_valid_2 = tptr[3] & io_enq_valid & fulln;
assign r_valid_3 = tptr[4] & io_enq_valid & fulln;
assign r_valid_4 = tptr[5] & io_enq_valid & fulln;
assign r_valid_5 = tptr[6] & io_enq_valid & fulln;
assign r_valid_6 = tptr[7] & io_enq_valid & fulln;
assign r_valid_7 = tptr[8] & io_enq_valid & fulln;
assign r_valid_8 = tptr[9] & io_enq_valid & fulln;
assign r_valid_9 = tptr[10] & io_enq_valid & fulln;
assign r_valid_10 = tptr[11] & io_enq_valid & fulln;
assign r_valid_11 = tptr[12] & io_enq_valid & fulln;
assign r_valid_12 = tptr[13] & io_enq_valid & fulln;

assign r_valid_13 = io_enq_valid ? (hptrNxt & tptrNxt) == 14'h0 : io_deq_ready | fulln;

assign r_valid_14 = io_deq_ready ? (hptrNxt & tptrNxt) == 14'h0 : io_enq_valid | eptyn;

always @(posedge clock) begin
    if(reset) begin
        q_0_excep <= 7'b1111100;
        q_0_pc <= 32'h0;
        q_0_op <= 22'h0;
        q_0_func <= `FUNC_WIDTH'h0;
        q_0_rdVld <= 1'b0;
        q_0_rd <= 5'h0;
        q_0_preg <= `Preg_FL_Width'h0;
        q_0_Opreg <= `Preg_FL_Width'h0;
        q_0_complete <= 1'b0;
        q_0_nxtCmtEn <= 1'b0;
        q_0_imm <= 32'h0;
        q_0_prj <= `Preg_FL_Width'h0;
        q_0_prk <= `Preg_FL_Width'h0;
        q_0_badv <= 32'h0;
        // q_0_paddr <= 32'h0;
        q_0_inst <= 32'h0;
        q_1_excep <= 7'b1111100;
        q_1_pc <= 32'h0;
        q_1_op <= 22'h0;
        q_1_func <= `FUNC_WIDTH'h0;
        q_1_rdVld <= 1'b0;
        q_1_rd <= 5'h0;
        q_1_preg <= `Preg_FL_Width'h0;
        q_1_Opreg <= `Preg_FL_Width'h0;
        q_1_complete <= 1'b0;
        q_1_nxtCmtEn <= 1'b0;
        q_1_imm <= 32'h0;
        q_1_prj <= `Preg_FL_Width'h0;
        q_1_prk <= `Preg_FL_Width'h0;
        q_1_badv <= 32'h0;
        // q_1_paddr <= 32'h0;
        q_1_inst <= 32'h0;
        q_2_excep <= 7'b1111100;
        q_2_pc <= 32'h0;
        q_2_op <= 22'h0;
        q_2_func <= `FUNC_WIDTH'h0;
        q_2_rdVld <= 1'b0;
        q_2_rd <= 5'h0;
        q_2_preg <= `Preg_FL_Width'h0;
        q_2_Opreg <= `Preg_FL_Width'h0;
        q_2_complete <= 1'b0;
        q_2_nxtCmtEn <= 1'b0;
        q_2_imm <= 32'h0;
        q_2_prj <= `Preg_FL_Width'h0;
        q_2_prk <= `Preg_FL_Width'h0;
        q_2_badv <= 32'h0;
        // q_2_paddr <= 32'h0;
        q_2_inst <= 32'h0;
        q_3_excep <= 7'b1111100;
        q_3_pc <= 32'h0;
        q_3_op <= 22'h0;
        q_3_func <= `FUNC_WIDTH'h0;
        q_3_rdVld <= 1'b0;
        q_3_rd <= 5'h0;
        q_3_preg <= `Preg_FL_Width'h0;
        q_3_Opreg <= `Preg_FL_Width'h0;
        q_3_complete <= 1'b0;
        q_3_nxtCmtEn <= 1'b0;
        q_3_imm <= 32'h0;
        q_3_prj <= `Preg_FL_Width'h0;
        q_3_prk <= `Preg_FL_Width'h0;
        q_3_badv <= 32'h0;
        // q_3_paddr <= 32'h0;
        q_3_inst <= 32'h0;
        q_4_excep <= 7'b1111100;
        q_4_pc <= 32'h0;
        q_4_op <= 22'h0;
        q_4_func <= `FUNC_WIDTH'h0;
        q_4_rdVld <= 1'b0;
        q_4_rd <= 5'h0;
        q_4_preg <= `Preg_FL_Width'h0;
        q_4_Opreg <= `Preg_FL_Width'h0;
        q_4_complete <= 1'b0;
        q_4_nxtCmtEn <= 1'b0;
        q_4_imm <= 32'h0;
        q_4_prj <= `Preg_FL_Width'h0;
        q_4_prk <= `Preg_FL_Width'h0;
        q_4_badv <= 32'h0;
        // q_4_paddr <= 32'h0;
        q_4_inst <= 32'h0;
        q_5_excep <= 7'b1111100;
        q_5_pc <= 32'h0;
        q_5_op <= 22'h0;
        q_5_func <= `FUNC_WIDTH'h0;
        q_5_rdVld <= 1'b0;
        q_5_rd <= 5'h0;
        q_5_preg <= `Preg_FL_Width'h0;
        q_5_Opreg <= `Preg_FL_Width'h0;
        q_5_complete <= 1'b0;
        q_5_nxtCmtEn <= 1'b0;
        q_5_imm <= 32'h0;
        q_5_prj <= `Preg_FL_Width'h0;
        q_5_prk <= `Preg_FL_Width'h0;
        q_5_badv <= 32'h0;
        // q_5_paddr <= 32'h0;
        q_5_inst <= 32'h0;
        q_6_excep <= 7'b1111100;
        q_6_pc <= 32'h0;
        q_6_op <= 22'h0;
        q_6_func <= `FUNC_WIDTH'h0;
        q_6_rdVld <= 1'b0;
        q_6_rd <= 5'h0;
        q_6_preg <= `Preg_FL_Width'h0;
        q_6_Opreg <= `Preg_FL_Width'h0;
        q_6_complete <= 1'b0;
        q_6_nxtCmtEn <= 1'b0;
        q_6_imm <= 32'h0;
        q_6_prj <= `Preg_FL_Width'h0;
        q_6_prk <= `Preg_FL_Width'h0;
        q_6_badv <= 32'h0;
        // q_6_paddr <= 32'h0;
        q_6_inst <= 32'h0;
        q_7_excep <= 7'b1111100;
        q_7_pc <= 32'h0;
        q_7_op <= 22'h0;
        q_7_func <= `FUNC_WIDTH'h0;
        q_7_rdVld <= 1'b0;
        q_7_rd <= 5'h0;
        q_7_preg <= `Preg_FL_Width'h0;
        q_7_Opreg <= `Preg_FL_Width'h0;
        q_7_complete <= 1'b0;
        q_7_nxtCmtEn <= 1'b0;
        q_7_imm <= 32'h0;
        q_7_prj <= `Preg_FL_Width'h0;
        q_7_prk <= `Preg_FL_Width'h0;
        q_7_badv <= 32'h0;
        // q_7_paddr <= 32'h0;
        q_7_inst <= 32'h0;
        q_8_excep <= 7'b1111100;
        q_8_pc <= 32'h0;
        q_8_op <= 22'h0;
        q_8_func <= `FUNC_WIDTH'h0;
        q_8_rdVld <= 1'b0;
        q_8_rd <= 5'h0;
        q_8_preg <= `Preg_FL_Width'h0;
        q_8_Opreg <= `Preg_FL_Width'h0;
        q_8_complete <= 1'b0;
        q_8_nxtCmtEn <= 1'b0;
        q_8_imm <= 32'h0;
        q_8_prj <= `Preg_FL_Width'h0;
        q_8_prk <= `Preg_FL_Width'h0;
        q_8_badv <= 32'h0;
        // q_8_paddr <= 32'h0;
        q_8_inst <= 32'h0;
        q_9_excep <= 7'b1111100;
        q_9_pc <= 32'h0;
        q_9_op <= 22'h0;
        q_9_func <= `FUNC_WIDTH'h0;
        q_9_rdVld <= 1'b0;
        q_9_rd <= 5'h0;
        q_9_preg <= `Preg_FL_Width'h0;
        q_9_Opreg <= `Preg_FL_Width'h0;
        q_9_complete <= 1'b0;
        q_9_nxtCmtEn <= 1'b0;
        q_9_imm <= 32'h0;
        q_9_prj <= `Preg_FL_Width'h0;
        q_9_prk <= `Preg_FL_Width'h0;
        q_9_badv <= 32'h0;
        // q_9_paddr <= 32'h0;
        q_9_inst <= 32'h0;
        q_10_excep <= 7'b1111100;
        q_10_pc <= 32'h0;
        q_10_op <= 22'h0;
        q_10_func <= `FUNC_WIDTH'h0;
        q_10_rdVld <= 1'b0;
        q_10_rd <= 5'h0;
        q_10_preg <= `Preg_FL_Width'h0;
        q_10_Opreg <= `Preg_FL_Width'h0;
        q_10_complete <= 1'b0;
        q_10_nxtCmtEn <= 1'b0;
        q_10_imm <= 32'h0;
        q_10_prj <= `Preg_FL_Width'h0;
        q_10_prk <= `Preg_FL_Width'h0;
        q_10_badv <= 32'h0;
        // q_10_paddr <= 32'h0;
        q_10_inst <= 32'h0;
        q_11_excep <= 7'b1111100;
        q_11_pc <= 32'h0;   
        q_11_op <= 22'h0;
        q_11_func <= `FUNC_WIDTH'h0;
        q_11_rdVld <= 1'b0;
        q_11_rd <= 5'h0;
        q_11_preg <= `Preg_FL_Width'h0;
        q_11_Opreg <= `Preg_FL_Width'h0;
        q_11_complete <= 1'b0;
        q_11_nxtCmtEn <= 1'b0;
        q_11_imm <= 32'h0;
        q_11_prj <= `Preg_FL_Width'h0;
        q_11_prk <= `Preg_FL_Width'h0;
        q_11_badv <= 32'h0;
        // q_11_paddr <= 32'h0;
        q_11_inst <= 32'h0;
        q_12_excep <= 7'b1111100;
        q_12_pc <= 32'h0;
        q_12_op <= 22'h0;
        q_12_func <= `FUNC_WIDTH'h0;
        q_12_rdVld <= 1'b0;
        q_12_rd <= 5'h0;
        q_12_preg <= `Preg_FL_Width'h0;
        q_12_Opreg <= `Preg_FL_Width'h0;
        q_12_complete <= 1'b0;
        q_12_nxtCmtEn <= 1'b0;
        q_12_imm <= 32'h0;
        q_12_prj <= `Preg_FL_Width'h0;
        q_12_prk <= `Preg_FL_Width'h0;
        q_12_badv <= 32'h0;
        // q_12_paddr <= 32'h0;
        q_12_inst <= 32'h0;
        q_13_excep <= 7'b1111100;
        q_13_pc <= 32'h0;
        q_13_op <= 22'h0;
        q_13_func <= `FUNC_WIDTH'h0;
        q_13_rdVld <= 1'b0;
        q_13_rd <= 5'h0;
        q_13_preg <= `Preg_FL_Width'h0;
        q_13_Opreg <= `Preg_FL_Width'h0;
        q_13_complete <= 1'b0;
        q_13_nxtCmtEn <= 1'b0;
        q_13_imm <= 32'h0;
        q_13_prj <= `Preg_FL_Width'h0;
        q_13_prk <= `Preg_FL_Width'h0;
        q_13_badv <= 32'h0;
        // q_13_paddr <= 32'h0;
        q_13_inst <= 32'h0;
        fulln <= 1'b1;
        eptyn <= 1'b0;
        hptr <= 14'h1;
        tptr <= 14'h1;
        hptrHigh <= 1'b0;
        tptrHigh <= 1'b0;
        
    end else  begin
        if(r_valid) begin
            q_0_excep <= io_enq_bits_excep;
            q_0_pc <= io_enq_bits_pc;
            q_0_op <= io_enq_bits_op;
            q_0_func <= io_enq_bits_func;
            q_0_rdVld <= io_enq_bits_rdVld;
            q_0_rd <= io_enq_bits_rd;
            q_0_preg <= io_enq_bits_preg;
            q_0_Opreg <= io_enq_bits_Opreg;
            q_0_imm <= io_enq_imm;
            q_0_prj <= io_enq_bits_prj;
            q_0_prk <= io_enq_bits_prk;
            q_0_inst <= io_enq_bits_inst;
            q_0_badv <= io_enq_bits_badv;
            // q_0_paddr <= io_enq_bits_paddr;

        end
        else if(cmt_pass_mul & io_widx_4[0]) begin
            q_0_func <= {q_0_func[4:3],1'b1,q_0_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[0]) begin
            q_0_func <= {q_0_func[4:3],1'b1,q_0_func[1:0]};
        end
        
        // if(bke_rob_wen_badv & io_widx_5[0]) begin
        //     q_0_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[0]) begin
            q_0_complete <= io_wdata_cmt_complete;
            q_0_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[0]) begin
            // TODO: 2. 不需要bke_rob_wen_badv,每个q都要改；添加vaddr，把vaddr的值赋给q_0_imm;
            q_0_complete <= io_wdata_5_complete;
            q_0_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_0_excep <= io_wdata_5_excep;
            // q_0_paddr <= io_wdata_5_paddr;
            q_0_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_0_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[0]) begin
            q_0_complete <= io_wdata_4_complete;
            q_0_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[0]) begin
            q_0_complete <= io_wdata_3_complete;
            q_0_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[0]) begin
            q_0_complete <= io_wdata_2_complete;
            q_0_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[0]) begin
            q_0_complete <= io_wdata_1_complete;
            q_0_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[0]) begin
            q_0_complete <= io_wdata_0_complete;
            q_0_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_0_complete <= ~r_valid & q_0_complete;
        if(r_valid_0) begin
            q_1_excep <= io_enq_bits_excep;
            q_1_pc <= io_enq_bits_pc;
            q_1_op <= io_enq_bits_op;
            q_1_func <= io_enq_bits_func;
            q_1_rdVld <= io_enq_bits_rdVld;
            q_1_rd <= io_enq_bits_rd;
            q_1_preg <= io_enq_bits_preg;
            q_1_Opreg <= io_enq_bits_Opreg;
            q_1_imm <= io_enq_imm;
            q_1_prj <= io_enq_bits_prj;
            q_1_prk <= io_enq_bits_prk;
            q_1_inst <= io_enq_bits_inst;
            q_1_badv <= io_enq_bits_badv;
            // q_1_paddr <= io_enq_bits_paddr;
        end
        else if(cmt_pass_mul & io_widx_4[1]) begin
            q_1_func <= {q_1_func[4:3],1'b1,q_1_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[1]) begin
            q_1_func <= {q_1_func[4:3],1'b1,q_1_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[1]) begin
        //     q_1_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[1]) begin
            q_1_complete <= io_wdata_cmt_complete;
            q_1_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[1]) begin
            q_1_complete <= io_wdata_5_complete;
            q_1_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_1_excep <= io_wdata_5_excep;
            // q_1_paddr <= io_wdata_5_paddr;
            q_1_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_1_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[1]) begin
            q_1_complete <= io_wdata_4_complete;
            q_1_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[1]) begin
            q_1_complete <= io_wdata_3_complete;
            q_1_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[1]) begin
            q_1_complete <= io_wdata_2_complete;
            q_1_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[1]) begin
            q_1_complete <= io_wdata_1_complete;
            q_1_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[1]) begin
            q_1_complete <= io_wdata_0_complete;
            q_1_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_1_complete <= ~r_valid_0 & q_1_complete;
        if(r_valid_1) begin
            q_2_excep <= io_enq_bits_excep;
            q_2_pc <= io_enq_bits_pc;
            q_2_op <= io_enq_bits_op;
            q_2_func <= io_enq_bits_func;
            q_2_rdVld <= io_enq_bits_rdVld;     
            q_2_rd <= io_enq_bits_rd;
            q_2_preg <= io_enq_bits_preg;
            q_2_Opreg <= io_enq_bits_Opreg;
            q_2_imm <= io_enq_imm;
            q_2_prj <= io_enq_bits_prj;
            q_2_prk <= io_enq_bits_prk;
            q_2_inst <= io_enq_bits_inst;
            q_2_badv <= io_enq_bits_badv;
            // q_2_paddr <= io_enq_bits_paddr;
            end 
        else if(cmt_pass_mul & io_widx_4[2]) begin
            q_2_func <= {q_2_func[4:3],1'b1,q_2_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[2]) begin
            q_2_func <= {q_2_func[4:3],1'b1,q_2_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[2]) begin
        //     q_2_badv <= io_wdata_5_badv;
        // end

        if(io_wen_cmt & hptr[2]) begin
            q_2_complete <= io_wdata_cmt_complete;
            q_2_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[2]) begin
            q_2_complete <= io_wdata_5_complete;
            q_2_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_2_excep <= io_wdata_5_excep;
            // q_2_paddr <= io_wdata_5_paddr;
            q_2_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_2_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[2]) begin
            q_2_complete <= io_wdata_4_complete;
            q_2_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[2]) begin
            q_2_complete <= io_wdata_3_complete;
            q_2_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[2]) begin
            q_2_complete <= io_wdata_2_complete;
            q_2_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[2]) begin
            q_2_complete <= io_wdata_1_complete;
            q_2_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[2]) begin
            q_2_complete <= io_wdata_0_complete;
            q_2_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_2_complete <= ~r_valid_1 & q_2_complete;
        if(r_valid_2) begin
            q_3_excep <= io_enq_bits_excep;
            q_3_pc <= io_enq_bits_pc;
            q_3_op <= io_enq_bits_op;
            q_3_func <= io_enq_bits_func;
            q_3_rdVld <= io_enq_bits_rdVld; 
            q_3_rd <= io_enq_bits_rd;
            q_3_preg <= io_enq_bits_preg;
            q_3_Opreg <= io_enq_bits_Opreg;
            q_3_imm <= io_enq_imm;
            q_3_prj <= io_enq_bits_prj;
            q_3_prk <= io_enq_bits_prk;
            q_3_inst <= io_enq_bits_inst;
            q_3_badv <= io_enq_bits_badv;
            // q_3_paddr <= io_enq_bits_paddr;
    end
    else if(cmt_pass_mul & io_widx_4[3]) begin
            q_3_func <= {q_3_func[4:3],1'b1,q_3_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[3]) begin
            q_3_func <= {q_3_func[4:3],1'b1,q_3_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[3]) begin
        //     q_3_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[3]) begin
            q_3_complete <= io_wdata_cmt_complete;
            q_3_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[3]) begin
            q_3_complete <= io_wdata_5_complete;
            q_3_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_3_excep <= io_wdata_5_excep;
            // q_3_paddr <= io_wdata_5_paddr;
            q_3_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_3_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[3]) begin
            q_3_complete <= io_wdata_4_complete;
            q_3_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[3]) begin
            q_3_complete <= io_wdata_3_complete;
            q_3_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[3]) begin
            q_3_complete <= io_wdata_2_complete;
            q_3_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[3]) begin
            q_3_complete <= io_wdata_1_complete;
            q_3_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[3]) begin
            q_3_complete <= io_wdata_0_complete;
            q_3_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_3_complete <= ~r_valid_2 & q_3_complete;

        if(r_valid_3) begin
            q_4_excep <= io_enq_bits_excep;
            q_4_pc <= io_enq_bits_pc;
            q_4_op <= io_enq_bits_op;
            q_4_func <= io_enq_bits_func;
            q_4_rdVld <= io_enq_bits_rdVld; 
            q_4_rd <= io_enq_bits_rd;
            q_4_preg <= io_enq_bits_preg;
            q_4_Opreg <= io_enq_bits_Opreg;
            q_4_imm <= io_enq_imm;
            q_4_prj <= io_enq_bits_prj;
            q_4_prk <= io_enq_bits_prk;
            q_4_inst <= io_enq_bits_inst;
            q_4_badv <= io_enq_bits_badv;
            // q_4_paddr <= io_enq_bits_paddr;

        end
        else if(cmt_pass_mul & io_widx_4[4]) begin
            q_4_func <= {q_4_func[4:3],1'b1,q_4_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[4]) begin
            q_4_func <= {q_4_func[4:3],1'b1,q_4_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[4]) begin
        //     q_4_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[4]) begin
            q_4_complete <= io_wdata_cmt_complete;
            q_4_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[4]) begin
            q_4_complete <= io_wdata_5_complete;
            q_4_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_4_excep <= io_wdata_5_excep;
            // q_4_paddr <= io_wdata_5_paddr;
            q_4_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_4_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[4]) begin
            q_4_complete <= io_wdata_4_complete;
            q_4_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end 
        else if(io_wen_3 & io_widx_3[4]) begin
            q_4_complete <= io_wdata_3_complete;
            q_4_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[4]) begin
            q_4_complete <= io_wdata_2_complete;
            q_4_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[4]) begin
            q_4_complete <= io_wdata_1_complete;
            q_4_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[4]) begin
            q_4_complete <= io_wdata_0_complete;
            q_4_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_4_complete <= ~r_valid_3 & q_4_complete;
        if(r_valid_4) begin
            q_5_excep <= io_enq_bits_excep;
            q_5_pc <= io_enq_bits_pc;
            q_5_op <= io_enq_bits_op;
            q_5_func <= io_enq_bits_func;
            q_5_rdVld <= io_enq_bits_rdVld;
            q_5_rd <= io_enq_bits_rd;
            q_5_preg <= io_enq_bits_preg;
            q_5_Opreg <= io_enq_bits_Opreg;
            q_5_imm <= io_enq_imm;
            q_5_prj <= io_enq_bits_prj;
            q_5_prk <= io_enq_bits_prk;
            q_5_inst <= io_enq_bits_inst;
            q_5_badv <= io_enq_bits_badv;
            // q_5_paddr <= io_enq_bits_paddr;
    end
        else if(cmt_pass_mul & io_widx_4[5]) begin
            q_5_func <= {q_5_func[4:3],1'b1,q_5_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[5]) begin
            q_5_func <= {q_5_func[4:3],1'b1,q_5_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[5]) begin
        //     q_5_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[5]) begin
            q_5_complete <= io_wdata_cmt_complete;
            q_5_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[5]) begin
            q_5_complete <= io_wdata_5_complete;
            q_5_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_5_excep <= io_wdata_5_excep;
            // q_5_paddr <= io_wdata_5_paddr;
            q_5_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_5_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[5]) begin
            q_5_complete <= io_wdata_4_complete;
            q_5_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[5]) begin
            q_5_complete <= io_wdata_3_complete;
            q_5_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[5]) begin
            q_5_complete <= io_wdata_2_complete;
            q_5_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[5]) begin
            q_5_complete <= io_wdata_1_complete;
            q_5_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[5]) begin
            q_5_complete <= io_wdata_0_complete;
            q_5_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_5_complete <= ~r_valid_4 & q_5_complete;

        if(r_valid_5) begin
            q_6_excep <= io_enq_bits_excep;
            q_6_pc <= io_enq_bits_pc;
            q_6_op <= io_enq_bits_op;
            q_6_func <= io_enq_bits_func;
            q_6_rdVld <= io_enq_bits_rdVld; 
            q_6_rd <= io_enq_bits_rd;
            q_6_preg <= io_enq_bits_preg;
            q_6_Opreg <= io_enq_bits_Opreg;
            q_6_imm <= io_enq_imm;
            q_6_prj <= io_enq_bits_prj;
            q_6_prk <= io_enq_bits_prk;
            q_6_badv <= io_enq_bits_badv;
            q_6_inst <= io_enq_bits_inst;
                        // q_6_paddr <= io_enq_bits_paddr;
    end
        else if(cmt_pass_mul & io_widx_4[6]) begin
            q_6_func <= {q_6_func[4:3],1'b1,q_6_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[6]) begin
            q_6_func <= {q_6_func[4:3],1'b1,q_6_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[6]) begin
        //     q_6_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[6]) begin
            q_6_complete <= io_wdata_cmt_complete;
            q_6_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[6]) begin
            q_6_complete <= io_wdata_5_complete;
            q_6_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_6_excep <= io_wdata_5_excep;
            // q_6_paddr <= io_wdata_5_paddr;
            q_6_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_6_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[6]) begin
            q_6_complete <= io_wdata_4_complete;    
            q_6_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[6]) begin
            q_6_complete <= io_wdata_3_complete;
            q_6_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[6]) begin
            q_6_complete <= io_wdata_2_complete;
            q_6_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[6]) begin
            q_6_complete <= io_wdata_1_complete;
            q_6_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[6]) begin
            q_6_complete <= io_wdata_0_complete;
            q_6_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_6_complete <= ~r_valid_5 & q_6_complete;  
        if(r_valid_6) begin
            q_7_excep <= io_enq_bits_excep;
            q_7_pc <= io_enq_bits_pc;
            q_7_op <= io_enq_bits_op;
            q_7_func <= io_enq_bits_func;
            q_7_rdVld <= io_enq_bits_rdVld;
            q_7_rd <= io_enq_bits_rd;
            q_7_preg <= io_enq_bits_preg;
            q_7_Opreg <= io_enq_bits_Opreg;
            q_7_imm <= io_enq_imm;
            q_7_prj <= io_enq_bits_prj;
            q_7_prk <= io_enq_bits_prk;
            q_7_badv <= io_enq_bits_badv;
            q_7_inst <= io_enq_bits_inst;
            // q_7_paddr <= io_enq_bits_paddr;
    end
        else if(cmt_pass_mul & io_widx_4[7]) begin
            q_7_func <= {q_7_func[4:3],1'b1,q_7_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[7]) begin
            q_7_func <= {q_7_func[4:3],1'b1,q_7_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[7]) begin
        //     q_7_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[7]) begin
            q_7_complete <= io_wdata_cmt_complete;
            q_7_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[7]) begin
            q_7_complete <= io_wdata_5_complete;
            q_7_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_7_excep <= io_wdata_5_excep;
            // q_7_paddr <= io_wdata_5_paddr;
            q_7_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_7_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[7]) begin
            q_7_complete <= io_wdata_4_complete;
            q_7_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[7]) begin
            q_7_complete <= io_wdata_3_complete;
            q_7_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end 
        else if(io_wen_2 & io_widx_2[7]) begin
            q_7_complete <= io_wdata_2_complete;
            q_7_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[7]) begin
            q_7_complete <= io_wdata_1_complete;
            q_7_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[7]) begin
            q_7_complete <= io_wdata_0_complete;
            q_7_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_7_complete <= ~r_valid_6 & q_7_complete;
        if(r_valid_7) begin
            q_8_excep <= io_enq_bits_excep;
            q_8_pc <= io_enq_bits_pc;
            q_8_op <= io_enq_bits_op;
            q_8_func <= io_enq_bits_func;
            q_8_rdVld <= io_enq_bits_rdVld;
            q_8_rd <= io_enq_bits_rd;
            q_8_preg <= io_enq_bits_preg;
            q_8_Opreg <= io_enq_bits_Opreg;
            q_8_imm <= io_enq_imm;
            q_8_prj <= io_enq_bits_prj;
            q_8_prk <= io_enq_bits_prk;
            q_8_badv <= io_enq_bits_badv;
            q_8_inst <= io_enq_bits_inst;
            // q_8_paddr <= io_enq_bits_paddr;
    end
        else if(cmt_pass_mul & io_widx_4[8]) begin
            q_8_func <= {q_8_func[4:3],1'b1,q_8_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[8]) begin
            q_8_func <= {q_8_func[4:3],1'b1,q_8_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[8]) begin
        //     q_8_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[8]) begin
            q_8_complete <= io_wdata_cmt_complete;
            q_8_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[8]) begin
            q_8_complete <= io_wdata_5_complete;
            q_8_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_8_excep <= io_wdata_5_excep;
            // q_8_paddr <= io_wdata_5_paddr;
            q_8_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_8_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[8]) begin
            q_8_complete <= io_wdata_4_complete;
            q_8_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[8]) begin
            q_8_complete <= io_wdata_3_complete;
            q_8_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[8]) begin
            q_8_complete <= io_wdata_2_complete;
            q_8_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[8]) begin
            q_8_complete <= io_wdata_1_complete;
            q_8_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[8]) begin
            q_8_complete <= io_wdata_0_complete;
            q_8_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_8_complete <= ~r_valid_7 & q_8_complete;
        if(r_valid_8) begin
            q_9_excep <= io_enq_bits_excep;
            q_9_pc <= io_enq_bits_pc;
            q_9_op <= io_enq_bits_op;
            q_9_func <= io_enq_bits_func;
            q_9_rdVld <= io_enq_bits_rdVld;
            q_9_rd <= io_enq_bits_rd;
            q_9_preg <= io_enq_bits_preg;
            q_9_Opreg <= io_enq_bits_Opreg;
            q_9_imm <= io_enq_imm;
            q_9_prj <= io_enq_bits_prj;
            q_9_prk <= io_enq_bits_prk;
            q_9_badv <= io_enq_bits_badv;
            q_9_inst <= io_enq_bits_inst;
            // q_9_paddr <= io_enq_bits_paddr;
    end
        else if(cmt_pass_mul & io_widx_4[9]) begin
            q_9_func <= {q_9_func[4:3],1'b1,q_9_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[9]) begin
            q_9_func <= {q_9_func[4:3],1'b1,q_9_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[9]) begin
        //     q_9_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[9]) begin
            q_9_complete <= io_wdata_cmt_complete;
            q_9_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[9]) begin
            q_9_complete <= io_wdata_5_complete;
            q_9_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_9_excep <= io_wdata_5_excep;
            // q_9_paddr <= io_wdata_5_paddr;
            q_9_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_9_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[9]) begin
            q_9_complete <= io_wdata_4_complete;
            q_9_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[9]) begin
            q_9_complete <= io_wdata_3_complete;
            q_9_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[9]) begin
            q_9_complete <= io_wdata_2_complete;
            q_9_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[9]) begin
            q_9_complete <= io_wdata_1_complete;
            q_9_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[9]) begin
            q_9_complete <= io_wdata_0_complete;
            q_9_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_9_complete <= ~r_valid_8 & q_9_complete;
        if(r_valid_9) begin
            q_10_excep <= io_enq_bits_excep;
            q_10_pc <= io_enq_bits_pc;
            q_10_op <= io_enq_bits_op;
            q_10_func <= io_enq_bits_func;
            q_10_rdVld <= io_enq_bits_rdVld;
            q_10_rd <= io_enq_bits_rd;
            q_10_preg <= io_enq_bits_preg;
            q_10_Opreg <= io_enq_bits_Opreg;
            q_10_imm <= io_enq_imm;
            q_10_prj <= io_enq_bits_prj;
            q_10_prk <= io_enq_bits_prk;
            q_10_badv <= io_enq_bits_badv;
            q_10_inst <= io_enq_bits_inst;
            // q_10_paddr <= io_enq_bits_paddr;

    end
        else if(cmt_pass_mul & io_widx_4[10]) begin
            q_10_func <= {q_10_func[4:3],1'b1,q_10_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[10]) begin
            q_10_func <= {q_10_func[4:3],1'b1,q_10_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[10]) begin
        //     q_10_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[10]) begin
            q_10_complete <= io_wdata_cmt_complete;
            q_10_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[10]) begin
            q_10_complete <= io_wdata_5_complete;
            q_10_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_10_excep <= io_wdata_5_excep;
            // q_10_paddr <= io_wdata_5_paddr;
            q_10_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_10_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[10]) begin
            q_10_complete <= io_wdata_4_complete;
            q_10_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[10]) begin
            q_10_complete <= io_wdata_3_complete;
            q_10_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[10]) begin
            q_10_complete <= io_wdata_2_complete;
            q_10_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[10]) begin
            q_10_complete <= io_wdata_1_complete;
            q_10_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[10]) begin
            q_10_complete <= io_wdata_0_complete;
            q_10_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_10_complete <= ~r_valid_9 & q_10_complete;
        if(r_valid_10) begin
            q_11_excep <= io_enq_bits_excep;
            q_11_pc <= io_enq_bits_pc;
            q_11_op <= io_enq_bits_op;
            q_11_func <= io_enq_bits_func;
            q_11_rdVld <= io_enq_bits_rdVld;    
            q_11_rd <= io_enq_bits_rd;
            q_11_preg <= io_enq_bits_preg;
            q_11_Opreg <= io_enq_bits_Opreg;
            q_11_imm <= io_enq_imm;
            q_11_prj <= io_enq_bits_prj;
            q_11_prk <= io_enq_bits_prk;
            q_11_badv <= io_enq_bits_badv;
            q_11_inst <= io_enq_bits_inst;
            // q_11_paddr <= io_enq_bits_paddr;
    end
        else if(cmt_pass_mul & io_widx_4[11]) begin
            q_11_func <= {q_11_func[4:3],1'b1,q_11_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[11]) begin
            q_11_func <= {q_11_func[4:3],1'b1,q_11_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[11]) begin
        //     q_11_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[11]) begin
            q_11_complete <= io_wdata_cmt_complete;
            q_11_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[11]) begin
            q_11_complete <= io_wdata_5_complete;
            q_11_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_11_excep <= io_wdata_5_excep;
            // q_11_paddr <= io_wdata_5_paddr;
            q_11_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_11_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[11]) begin
            q_11_complete <= io_wdata_4_complete;
            q_11_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[11]) begin
            q_11_complete <= io_wdata_3_complete;
            q_11_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[11]) begin
            q_11_complete <= io_wdata_2_complete;
            q_11_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[11]) begin
            q_11_complete <= io_wdata_1_complete;
            q_11_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[11]) begin
            q_11_complete <= io_wdata_0_complete;
            q_11_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_11_complete <= ~r_valid_10 & q_11_complete;
        if(r_valid_11) begin
            q_12_excep <= io_enq_bits_excep;
            q_12_pc <= io_enq_bits_pc;
            q_12_op <= io_enq_bits_op;
            q_12_func <= io_enq_bits_func;
            q_12_rdVld <= io_enq_bits_rdVld;
            q_12_rd <= io_enq_bits_rd;
            q_12_preg <= io_enq_bits_preg;
            q_12_Opreg <= io_enq_bits_Opreg;
            q_12_imm <= io_enq_imm;
            q_12_prj <= io_enq_bits_prj;
            q_12_prk <= io_enq_bits_prk;
            q_12_badv <= io_enq_bits_badv;
            q_12_inst <= io_enq_bits_inst;
            // q_12_paddr <= io_enq_bits_paddr;
    end
        else if(cmt_pass_mul & io_widx_4[12]) begin
            q_12_func <= {q_12_func[4:3],1'b1,q_12_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[12]) begin
            q_12_func <= {q_12_func[4:3],1'b1,q_12_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[12]) begin
        //     q_12_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[12]) begin
            q_12_complete <= io_wdata_cmt_complete;
            q_12_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[12]) begin
            q_12_complete <= io_wdata_5_complete;
            q_12_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_12_excep <= io_wdata_5_excep;
            // q_12_paddr <= io_wdata_5_paddr;
            q_12_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_12_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[12]) begin
            q_12_complete <= io_wdata_4_complete;   
            q_12_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[12]) begin
            q_12_complete <= io_wdata_3_complete;
            q_12_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[12]) begin
            q_12_complete <= io_wdata_2_complete;
            q_12_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[12]) begin
            q_12_complete <= io_wdata_1_complete;
            q_12_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[12]) begin
            q_12_complete <= io_wdata_0_complete;
            q_12_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_12_complete <= ~r_valid_11 & q_12_complete;
        if(r_valid_12) begin
            q_13_excep <= io_enq_bits_excep;
            q_13_pc <= io_enq_bits_pc;
            q_13_op <= io_enq_bits_op;
            q_13_func <= io_enq_bits_func;
            q_13_rdVld <= io_enq_bits_rdVld;
            q_13_rd <= io_enq_bits_rd;
            q_13_preg <= io_enq_bits_preg;
            q_13_Opreg <= io_enq_bits_Opreg;
            q_13_imm <= io_enq_imm;
            q_13_prj <= io_enq_bits_prj;
            q_13_prk <= io_enq_bits_prk;
            q_13_badv <= io_enq_bits_badv;
            q_13_inst <= io_enq_bits_inst;
            // q_13_paddr <= io_enq_bits_paddr;
    end
        else if(cmt_pass_mul & io_widx_4[13]) begin
            q_13_func <= {q_13_func[4:3],1'b1,q_13_func[1:0]};
        end
        else if(cmt_pass_ls & io_widx_5[13]) begin
            q_13_func <= {q_13_func[4:3],1'b1,q_13_func[1:0]};
        end
        // if(bke_rob_wen_badv & io_widx_5[13]) begin
        //     q_13_badv <= io_wdata_5_badv;
        // end
        if(io_wen_cmt & hptr[13]) begin
            q_13_complete <= io_wdata_cmt_complete;
            q_13_nxtCmtEn <= io_wdata_cmt_nxtCmtEn;
        end
        else if(io_wen_5 & io_widx_5[13]) begin
            q_13_complete <= io_wdata_5_complete;
            q_13_nxtCmtEn <= io_wdata_5_nxtCmtEn;
            q_13_excep <= io_wdata_5_excep;
            // q_13_paddr <= io_wdata_5_paddr;
            q_13_badv <= io_wdata_5_badv;
            `ifdef DIFFTEST_EN
            q_13_imm <= io_wdata_5_vaddr;
            `endif
        end
        else if(io_wen_4 & io_widx_4[13]) begin
            q_13_complete <= io_wdata_4_complete;
            q_13_nxtCmtEn <= io_wdata_4_nxtCmtEn;
        end
        else if(io_wen_3 & io_widx_3[13]) begin
            q_13_complete <= io_wdata_3_complete;
            q_13_nxtCmtEn <= io_wdata_3_nxtCmtEn;
        end
        else if(io_wen_2 & io_widx_2[13]) begin
            q_13_complete <= io_wdata_2_complete;   
            q_13_nxtCmtEn <= io_wdata_2_nxtCmtEn;
        end
        else if(io_wen_1 & io_widx_1[13]) begin
            q_13_complete <= io_wdata_1_complete;
            q_13_nxtCmtEn <= io_wdata_1_nxtCmtEn;
        end
        else if(io_wen_0 & io_widx_0[13]) begin
            q_13_complete <= io_wdata_0_complete;
            q_13_nxtCmtEn <= io_wdata_0_nxtCmtEn;
        end
        else 
            q_13_complete <= ~r_valid_12 & q_13_complete;
        fulln <= io_flush | r_valid_13;
        eptyn <= ~io_flush & r_valid_14;
        if(hptrNxt_y) begin
            hptr <= hptrNxt_y_shift;
        end
        if(io_flush) begin
            tptr <= hptrNxt;
            tptrHigh <= hptrHighNxt;
        end
        else begin
            if(tptrNxt_y)   begin
                tptr     <= tptrNxt_y_shift;
                tptrHigh <= (tptrNxt[0] & tptr[13]) ^ tptrHigh;
            end
        end
        hptrHigh <= hptrHighNxt;
    end
end

assign io_enq_ready = fulln;
assign io_enqIdx = tptr;
assign io_enqHigh = tptrHigh;
assign io_deq_valid = eptyn;
assign io_deq_bits_excep =  deq_bits_excep_0 |
                            deq_bits_excep_1 |
                            deq_bits_excep_2 |
                            deq_bits_excep_3 |
                            deq_bits_excep_4 |
                            deq_bits_excep_5 |
                            deq_bits_excep_6 |
                            deq_bits_excep_7 |
                            deq_bits_excep_8 |
                            deq_bits_excep_9 |
                            deq_bits_excep_10|
                            deq_bits_excep_11|
                            deq_bits_excep_12|
                            deq_bits_excep_13;

assign io_deq_bits_pc =  deq_bits_pc_0 |
                         deq_bits_pc_1 |
                         deq_bits_pc_2 |        
                        deq_bits_pc_3 |
                        deq_bits_pc_4 |
                        deq_bits_pc_5 |
                        deq_bits_pc_6 |
                        deq_bits_pc_7 |
                        deq_bits_pc_8 |
                        deq_bits_pc_9 |
                        deq_bits_pc_10|
                        deq_bits_pc_11|
                        deq_bits_pc_12|
                        deq_bits_pc_13;

assign io_deq_bits_op =  deq_bits_op_0 |
                         deq_bits_op_1 |
                         deq_bits_op_2 |
                        deq_bits_op_3 |
                        deq_bits_op_4 |
                        deq_bits_op_5 |
                        deq_bits_op_6 |
                        deq_bits_op_7 |
                        deq_bits_op_8 |
                        deq_bits_op_9 |
                        deq_bits_op_10|
                        deq_bits_op_11|
                        deq_bits_op_12|
                        deq_bits_op_13;
assign io_deq_bits_func =  deq_bits_func_0 |
                            deq_bits_func_1 |
                            deq_bits_func_2 |
                            deq_bits_func_3 |
                            deq_bits_func_4 |
                            deq_bits_func_5 |
                            deq_bits_func_6 |
                            deq_bits_func_7 |
                            deq_bits_func_8 |
                            deq_bits_func_9 |
                            deq_bits_func_10|
                            deq_bits_func_11|
                            deq_bits_func_12|
                            deq_bits_func_13;
assign io_deq_bits_rdVld =  deq_bits_rdVld_0 |
                             deq_bits_rdVld_1 |
                             deq_bits_rdVld_2 |
                             deq_bits_rdVld_3 |
                             deq_bits_rdVld_4 |
                             deq_bits_rdVld_5 |
                             deq_bits_rdVld_6 |
                             deq_bits_rdVld_7 |
                             deq_bits_rdVld_8 |
                             deq_bits_rdVld_9 |
                             deq_bits_rdVld_10|
                             deq_bits_rdVld_11|
                             deq_bits_rdVld_12|
                             deq_bits_rdVld_13;

assign io_deq_bits_rd =  deq_bits_rd_0 |
                         deq_bits_rd_1 |    
                         deq_bits_rd_2 |
                         deq_bits_rd_3 |
                         deq_bits_rd_4 |
                         deq_bits_rd_5 |
                         deq_bits_rd_6 |
                         deq_bits_rd_7 |
                         deq_bits_rd_8 |
                         deq_bits_rd_9 |
                         deq_bits_rd_10|
                         deq_bits_rd_11|
                         deq_bits_rd_12|
                         deq_bits_rd_13;
assign io_deq_bits_prd =  deq_bits_prd_0 |
                            deq_bits_prd_1 |
                            deq_bits_prd_2 |
                            deq_bits_prd_3 |
                            deq_bits_prd_4 |
                            deq_bits_prd_5 |
                            deq_bits_prd_6 |
                            deq_bits_prd_7 |
                            deq_bits_prd_8 |
                            deq_bits_prd_9 |
                            deq_bits_prd_10|
                            deq_bits_prd_11|
                            deq_bits_prd_12|
                            deq_bits_prd_13;

assign io_deq_bits_pprd =  deq_bits_pprd_0 |
                             deq_bits_pprd_1 |
                             deq_bits_pprd_2 |
                             deq_bits_pprd_3 |
                             deq_bits_pprd_4 |
                             deq_bits_pprd_5 |
                             deq_bits_pprd_6 |
                             deq_bits_pprd_7 |
                             deq_bits_pprd_8 |
                             deq_bits_pprd_9 |
                             deq_bits_pprd_10|
                             deq_bits_pprd_11|
                             deq_bits_pprd_12|
                             deq_bits_pprd_13;

assign io_deq_bits_imm =  deq_bits_imm_0 |
                          deq_bits_imm_1 |
                          deq_bits_imm_2 |
                          deq_bits_imm_3 |
                          deq_bits_imm_4 |
                          deq_bits_imm_5 |
                          deq_bits_imm_6 |
                          deq_bits_imm_7 |
                          deq_bits_imm_8 |
                          deq_bits_imm_9 |
                          deq_bits_imm_10|
                          deq_bits_imm_11|
                          deq_bits_imm_12|
                          deq_bits_imm_13;
                          
assign io_deq_bits_complete =  hptr[0] ? q_0_complete :
                              hptr[1] ? q_1_complete :
                              hptr[2] ? q_2_complete :
                              hptr[3] ? q_3_complete :
                              hptr[4] ? q_4_complete :
                              hptr[5] ? q_5_complete :
                              hptr[6] ? q_6_complete :
                              hptr[7] ? q_7_complete :
                              hptr[8] ? q_8_complete :
                              hptr[9] ? q_9_complete :
                              hptr[10]? q_10_complete:
                              hptr[11]? q_11_complete:
                              hptr[12]? q_12_complete:
                                        q_13_complete;

assign io_deq_bits_nxtCmtEn = hptr[0] ? q_0_nxtCmtEn :
                               hptr[1] ? q_1_nxtCmtEn :
                               hptr[2] ? q_2_nxtCmtEn :
                               hptr[3] ? q_3_nxtCmtEn :
                               hptr[4] ? q_4_nxtCmtEn :
                               hptr[5] ? q_5_nxtCmtEn :
                               hptr[6] ? q_6_nxtCmtEn :
                               hptr[7] ? q_7_nxtCmtEn :
                               hptr[8] ? q_8_nxtCmtEn :
                               hptr[9] ? q_9_nxtCmtEn :
                               hptr[10]? q_10_nxtCmtEn:
                               hptr[11]? q_11_nxtCmtEn:
                               hptr[12]? q_12_nxtCmtEn: 
                                         q_13_nxtCmtEn;

                                         
assign io_deq_bits_prj = deq_bits_prj_0 |
                          deq_bits_prj_1 |
                          deq_bits_prj_2 |
                          deq_bits_prj_3 |
                          deq_bits_prj_4 |
                          deq_bits_prj_5 |
                          deq_bits_prj_6 |
                          deq_bits_prj_7 |
                          deq_bits_prj_8 |
                          deq_bits_prj_9 |
                          deq_bits_prj_10|
                          deq_bits_prj_11|
                          deq_bits_prj_12|
                          deq_bits_prj_13;
assign io_deq_bits_prk = deq_bits_prk_0 |
                          deq_bits_prk_1 |  
                            deq_bits_prk_2 |
                            deq_bits_prk_3 |
                            deq_bits_prk_4 |
                            deq_bits_prk_5 |
                            deq_bits_prk_6 |
                            deq_bits_prk_7 |
                            deq_bits_prk_8 |
                            deq_bits_prk_9 |
                            deq_bits_prk_10|
                            deq_bits_prk_11|
                            deq_bits_prk_12|
                            deq_bits_prk_13;

assign io_deq_bits_badv = deq_bits_badv_0 |
                          deq_bits_badv_1 |
                          deq_bits_badv_2 |
                          deq_bits_badv_3 |
                          deq_bits_badv_4 |
                          deq_bits_badv_5 |
                          deq_bits_badv_6 |
                          deq_bits_badv_7 |
                          deq_bits_badv_8 |
                          deq_bits_badv_9 |
                          deq_bits_badv_10|
                          deq_bits_badv_11|
                          deq_bits_badv_12|
                          deq_bits_badv_13;
// assign io_deq_bits_paddr = deq_bits_paddr_0 |
//                           deq_bits_paddr_1 |
//                           deq_bits_paddr_2 |
//                           deq_bits_paddr_3 |
//                           deq_bits_paddr_4 |
//                           deq_bits_paddr_5 |
//                           deq_bits_paddr_6 |
//                           deq_bits_paddr_7 |
//                           deq_bits_paddr_8 |
//                           deq_bits_paddr_9 |
//                           deq_bits_paddr_10|
//                           deq_bits_paddr_11|
//                           deq_bits_paddr_12|
//                           deq_bits_paddr_13;

assign io_deq_bits_inst = deq_bits_inst_0 |
                          deq_bits_inst_1 |
                          deq_bits_inst_2 |
                          deq_bits_inst_3 |
                          deq_bits_inst_4 |
                          deq_bits_inst_5 |
                          deq_bits_inst_6 |
                          deq_bits_inst_7 |
                          deq_bits_inst_8 |
                          deq_bits_inst_9 |
                          deq_bits_inst_10|
                          deq_bits_inst_11|
                          deq_bits_inst_12|
                          deq_bits_inst_13;

endmodule
