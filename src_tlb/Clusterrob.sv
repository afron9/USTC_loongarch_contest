`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/05 11:12:41
// Design Name: 
// Module Name: Clusterrob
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

module Clusterrob(
  // general signals 
    input logic clock,
    input logic reset,
    input logic io_flush,

    // signals related to dispatch,8
    input logic io_enq_valid_0,
    input logic io_enq_valid_1,
    input logic io_enq_valid_2,
    output logic io_enq_ready,

    input logic [`EXCEPT_WIDTH-1:0] io_enq_bits_excep_0,
    input logic [`EXCEPT_WIDTH-1:0] io_enq_bits_excep_1,
    input logic [`EXCEPT_WIDTH-1:0] io_enq_bits_excep_2,
    input logic [31:0] io_enq_bits_pc_0,
    input logic [31:0] io_enq_bits_pc_1,
    input logic [31:0] io_enq_bits_pc_2,
    input logic [21:0] io_enq_bits_op_0,
    input logic [21:0] io_enq_bits_op_1,
    input logic [21:0] io_enq_bits_op_2,
    input logic [`FUNC_WIDTH-1:0] io_enq_bits_func_0,
    input logic [`FUNC_WIDTH-1:0] io_enq_bits_func_1,
    input logic [`FUNC_WIDTH-1:0] io_enq_bits_func_2,
    input logic io_enq_bits_rdVld_0,
    input logic io_enq_bits_rdVld_1,
    input logic io_enq_bits_rdVld_2,
    input logic [4:0] io_enq_bits_rd_0,
    input logic [4:0] io_enq_bits_rd_1,
    input logic [4:0] io_enq_bits_rd_2,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_preg_0,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_preg_1,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_preg_2,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_Opreg_0,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_Opreg_1,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_Opreg_2,
    input logic [31:0] io_enq_bits_imm_0,
    input logic [31:0] io_enq_bits_imm_1,
    input logic [31:0] io_enq_bits_imm_2,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_prj_0,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_prj_1,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_prj_2,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_prk_0,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_prk_1,
    input logic [`Preg_FL_Width-1:0] io_enq_bits_prk_2,
    input logic [31:0] io_enq_bits_inst_0,
    input logic [31:0] io_enq_bits_inst_1,
    input logic [31:0] io_enq_bits_inst_2,
    input logic [31:0] io_enq_bits_badv_0,
    input logic [31:0] io_enq_bits_badv_1,
    input logic [31:0] io_enq_bits_badv_2,
    // input logic [31:0] io_enq_bits_paddr_0,
    // input logic [31:0] io_enq_bits_paddr_1,
    // input logic [31:0] io_enq_bits_paddr_2,

    // offset represents the location of the specific rob
    output logic [13:0] io_enqIdx_0_offset,
    // qidx represents the num ID of the specific rob
    output logic [2:0] io_enqIdx_0_qidx,
    output logic io_enqIdx_0_high,
    
    output logic [13:0] io_enqIdx_1_offset,
    output logic [2:0] io_enqIdx_1_qidx,
    output logic io_enqIdx_1_high,

    output logic [13:0] io_enqIdx_2_offset,
    output logic [2:0] io_enqIdx_2_qidx,
    output logic io_enqIdx_2_high,

  //rob number 0 signals,10
    input logic io_deq_0_ready,
    output logic io_deq_0_valid,
    output logic io_deq_0_bits_rdVld,
    output logic [4:0] io_deq_0_bits_rd,
    output logic [`EXCEPT_WIDTH-1:0] io_deq_0_bits_excep,
    output logic [`Preg_FL_Width-1:0] io_deq_0_bits_prd,
    output logic [`Preg_FL_Width-1:0] io_deq_0_bits_pprd,
    output logic [31:0] io_deq_0_bits_pc,
    output logic [21:0] io_deq_0_bits_op,
    output logic [`FUNC_WIDTH-1:0] io_deq_0_bits_func,
    output logic [31:0] io_deq_0_bits_imm,
    output logic [`Preg_FL_Width-1:0] io_deq_0_bits_prj,
    output logic [`Preg_FL_Width-1:0] io_deq_0_bits_prk,
    output logic io_deq_bits_0_complete,
    // can the first deq enable the next commit ?
    output logic io_deq_bits_0_nxtCmtEn,
    input logic io_wen_cmt_0,
    input logic io_wdata_cmt_0_complete,
    input logic io_wdata_cmt_0_nxtCmtEn,
    output logic [13:0] io_deq_0_hptr,
    output logic [2:0] io_deq_0_qidx,
    output logic io_eptyn,
    output logic [31:0] io_deq_0_bits_badv,
    output logic [31:0] io_deq_0_bits_inst,
    // output logic io_deq_0_bits_paddr,

    // rob number 1 signals
    
    input logic io_deq_1_ready,
    output logic io_deq_1_valid,
    output logic io_deq_1_bits_rdVld,
    output logic [4:0] io_deq_1_bits_rd,
    output logic [`EXCEPT_WIDTH-1:0] io_deq_1_bits_excep,
    output logic [`Preg_FL_Width-1:0] io_deq_1_bits_prd,
    output logic [`Preg_FL_Width-1:0] io_deq_1_bits_pprd,
    output logic [31:0] io_deq_1_bits_pc,
    output logic [21:0] io_deq_1_bits_op,
    output logic [`FUNC_WIDTH-1:0] io_deq_1_bits_func,
    output logic [31:0] io_deq_1_bits_imm,
    output logic [`Preg_FL_Width-1:0] io_deq_1_bits_prj,
    output logic [`Preg_FL_Width-1:0] io_deq_1_bits_prk,
    output logic io_deq_bits_1_complete,
    // input logic io_wen_cmt_1,
    // input logic io_wdata_cmt_1_complete,
    // input logic io_wdata_cmt_1_nxtCmtEn,
    output logic [13:0] io_deq_1_hptr,
    output logic [2:0] io_deq_1_qidx,
    output logic [31:0] io_deq_1_bits_inst,
    output logic [31:0] io_deq_1_bits_badv,
    // TODO: 1. ClusterRob添加输出端口deq_1_bits_badv




    // backend input comlete 
    input logic [13:0] io_widx_0_offset,
    input logic [2:0] io_widx_0_qidx,
    input logic [13:0] io_widx_1_offset,
    input logic [2:0] io_widx_1_qidx,
    input logic [13:0] io_widx_2_offset,
    input logic [2:0] io_widx_2_qidx,
    input logic [13:0] io_widx_3_offset,
    input logic [2:0] io_widx_3_qidx,
    input logic [13:0] io_widx_4_offset,
    input logic [2:0] io_widx_4_qidx,
    input logic [13:0] io_widx_5_offset,
    input logic [2:0] io_widx_5_qidx,


// write enable
    input logic io_wen_0,
    input logic io_wen_1,
    input logic io_wen_2,
    input logic io_wen_3,
    input logic io_wen_4,
    input logic io_wen_5,
    input logic io_wdata_0_complete,
    input logic io_wdata_0_nxtCmtEn,
    input logic io_wdata_1_complete,
    input logic io_wdata_1_nxtCmtEn,
    input logic io_wdata_2_complete,
    input logic io_wdata_2_nxtCmtEn,
    input logic io_wdata_3_complete,
    input logic io_wdata_3_nxtCmtEn,
    input logic io_wdata_4_complete,
    input logic io_wdata_4_nxtCmtEn,
    input logic [`EXCEPT_WIDTH-1:0] io_wdata_5_excep,
    input logic io_wdata_5_complete,
    input logic io_wdata_5_nxtCmtEn,
    input logic [31:0] io_wdata_5_badv,
    // input logic [31:0] io_wdata_5_paddr,
    // input logic bke_rob_wen_badv,
    input logic cmt_pass_mul,
    input logic cmt_pass_ls
    `ifdef DIFFTEST_EN
    ,
    input logic [31:0] io_wdata_5_vaddr
    `endif
    // TODO: 2. 添加vaddr输入端口，io_wdata_5_vaddr
    
    );
    // the third rob

    logic fifo_2_enq_valid;
    logic fifo_2_enq_rdVld;
    logic [4:0] fifo_2_enq_rd;
    logic [`Preg_FL_Width-1:0] fifo_2_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_2_enq_pprd;
    logic [31:0] fifo_2_enq_pc;
    logic [21:0] fifo_2_enq_op;
    logic [`FUNC_WIDTH-1:0] fifo_2_enq_func;
    logic [`EXCEPT_WIDTH-1:0] fifo_2_enq_excep;
    logic [31:0] fifo_2_enq_imm;
    logic [`Preg_FL_Width-1:0] fifo_2_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_2_enq_prk;
    logic [31:0] fifo_2_enq_inst;
    logic [31:0] fifo_2_enq_badv;
    //logic [31:0] fifo_2_enq_paddr;

    logic fifo_2_deq_ready;
    logic fifo_2_wen_cmt;
    // logic fifo_2_wen_badv;
    logic fifo_2_wdata_cmt_complete;
    logic fifo_2_wdata_cmt_nxtCmtEn;
    logic fifo_2_cmt_pass_mul;
    logic fifo_2_cmt_pass_ls;

  

    // ?
    logic fifo_2_wen_0;
    logic fifo_2_wen_1;
    logic fifo_2_wen_2;
    logic fifo_2_wen_3;
    logic fifo_2_wen_4;
    logic fifo_2_wen_5;

    logic fifo_2_enq_ready;
    logic [13:0] fifo_2_enqIdx;
    logic fifo_2_enqHigh;

    logic fifo_2_deq_valid;
    logic fifo_2_deq_rdVld;
    logic [`EXCEPT_WIDTH-1:0] fifo_2_deq_excep;
    logic [4:0] fifo_2_deq_rd;
    logic [`Preg_FL_Width-1:0] fifo_2_deq_prd;
    logic [`Preg_FL_Width-1:0] fifo_2_deq_pprd;
    logic [31:0] fifo_2_deq_pc;
    logic [21:0] fifo_2_deq_op;
    logic [`FUNC_WIDTH-1:0] fifo_2_deq_func;
    logic [31:0] fifo_2_deq_imm;
    logic [`Preg_FL_Width-1:0] fifo_2_deq_prj;
    logic [`Preg_FL_Width-1:0] fifo_2_deq_prk;
    logic fifo_2_deq_complete;
    logic fifo_2_deq_nxtCmtEn;
    logic [13:0] fifo_2_hptr;
    logic fifo_2_eptyn;
    logic [31:0] fifo_2_deq_inst;
    logic [31:0] fifo_2_deq_badv;
    // logic [31:0] fifo_2_deq_paddr;

    // the second rob
    
    logic fifo_1_enq_valid;
    logic fifo_1_enq_rdVld;
    logic [4:0] fifo_1_enq_rd;
    logic [`Preg_FL_Width-1:0] fifo_1_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_1_enq_pprd;
    logic [31:0] fifo_1_enq_pc;
    logic [21:0] fifo_1_enq_op;
    logic [`FUNC_WIDTH-1:0] fifo_1_enq_func;
    logic [`EXCEPT_WIDTH-1:0] fifo_1_enq_excep;
    logic [31:0] fifo_1_enq_imm;
    logic [`Preg_FL_Width-1:0] fifo_1_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_1_enq_prk;
    logic [31:0] fifo_1_enq_inst;
    logic [31:0] fifo_1_enq_badv;
    //logic [31:0] fifo_1_enq_paddr;

    logic fifo_1_deq_ready;
    logic fifo_1_wen_cmt;
    // logic fifo_1_wen_badv;
    logic fifo_1_wdata_cmt_complete;
    logic fifo_1_wdata_cmt_nxtCmtEn;
    logic fifo_1_cmt_pass_mul;
    logic fifo_1_cmt_pass_ls;

    // ?
    logic fifo_1_wen_0;
    logic fifo_1_wen_1;
    logic fifo_1_wen_2;
    logic fifo_1_wen_3;
    logic fifo_1_wen_4;
    logic fifo_1_wen_5;

    logic fifo_1_enq_ready;
    logic [13:0] fifo_1_enqIdx;
    logic fifo_1_enqHigh;

    logic fifo_1_deq_valid;
    logic fifo_1_deq_rdVld;
    logic [`EXCEPT_WIDTH-1:0] fifo_1_deq_excep;
    logic [4:0] fifo_1_deq_rd;
    logic [`Preg_FL_Width-1:0] fifo_1_deq_prd;
    logic [`Preg_FL_Width-1:0] fifo_1_deq_pprd;
    logic [31:0] fifo_1_deq_pc;
    logic [21:0] fifo_1_deq_op;
    logic [`FUNC_WIDTH-1:0] fifo_1_deq_func;
    logic [31:0] fifo_1_deq_imm;
    logic [`Preg_FL_Width-1:0] fifo_1_deq_prj;
    logic [`Preg_FL_Width-1:0] fifo_1_deq_prk;
    logic fifo_1_deq_complete;
    logic fifo_1_deq_nxtCmtEn;
    logic [13:0] fifo_1_hptr;
    logic fifo_1_eptyn;
    logic [31:0] fifo_1_deq_inst;
    logic [31:0] fifo_1_deq_badv;
    // logic [31:0] fifo_1_deq_paddr;
 
// the first rob
    
    logic fifo_0_enq_valid;
    logic fifo_0_enq_rdVld;
    logic [4:0] fifo_0_enq_rd;
    logic [`Preg_FL_Width-1:0] fifo_0_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_0_enq_pprd;
    logic [31:0] fifo_0_enq_pc;
    logic [21:0] fifo_0_enq_op;
    logic [`FUNC_WIDTH-1:0] fifo_0_enq_func;
    logic [`EXCEPT_WIDTH-1:0] fifo_0_enq_excep;
    logic [31:0] fifo_0_enq_imm;
    logic [`Preg_FL_Width-1:0] fifo_0_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_0_enq_prk;
    logic [31:0] fifo_0_enq_inst;
    logic [31:0] fifo_0_enq_badv;
    //logic [31:0] fifo_0_enq_paddr;

    logic fifo_0_deq_ready;
    logic fifo_0_wen_cmt;
    logic fifo_0_wdata_cmt_complete;
    logic fifo_0_wdata_cmt_nxtCmtEn;
    logic fifo_0_cmt_pass_mul;
    logic fifo_0_cmt_pass_ls;

    // ?
    logic fifo_0_wen_0;
    logic fifo_0_wen_1;
    logic fifo_0_wen_2;
    logic fifo_0_wen_3;
    logic fifo_0_wen_4;
    logic fifo_0_wen_5;

    // logic fifo_0_wen_badv;
 

    logic fifo_0_enq_ready;
    logic [13:0] fifo_0_enqIdx;
    logic fifo_0_enqHigh;

    logic fifo_0_deq_valid;
    logic fifo_0_deq_rdVld;
    logic [`EXCEPT_WIDTH-1:0] fifo_0_deq_excep;
    logic [4:0] fifo_0_deq_rd;
    logic [`Preg_FL_Width-1:0] fifo_0_deq_prd;
    logic [`Preg_FL_Width-1:0] fifo_0_deq_pprd;
    logic [31:0] fifo_0_deq_pc;
    logic [21:0] fifo_0_deq_op;
    logic [`FUNC_WIDTH-1:0] fifo_0_deq_func;
    logic [31:0] fifo_0_deq_imm;
    logic [`Preg_FL_Width-1:0] fifo_0_deq_prj;
    logic [`Preg_FL_Width-1:0] fifo_0_deq_prk;
    logic fifo_0_deq_complete;
    logic fifo_0_deq_nxtCmtEn;
    logic [13:0] fifo_0_hptr;
    logic fifo_0_eptyn;
    logic [31:0] fifo_0_deq_inst;
    logic [31:0] fifo_0_deq_badv;
    // logic [31:0] fifo_0_deq_paddr;

    logic allEnqReady;
    assign allEnqReady = fifo_0_enq_ready & fifo_1_enq_ready & fifo_2_enq_ready;

    reg [2:0] enqPtr_0;
    reg [2:0] enqPtr_1;
    reg [2:0] enqPtr_2;

    logic [31:0] fifo_0_ptr_0_enq_pc;
    logic [31:0] fifo_0_ptr_1_enq_pc;
    logic [31:0] fifo_0_ptr_2_enq_pc;
    logic [21:0] fifo_0_ptr_0_enq_op;
    logic [21:0] fifo_0_ptr_1_enq_op;
    logic [21:0] fifo_0_ptr_2_enq_op;
    logic [`FUNC_WIDTH-1:0] fifo_0_ptr_0_enq_func;
    logic [`FUNC_WIDTH-1:0] fifo_0_ptr_1_enq_func;
    logic [`FUNC_WIDTH-1:0] fifo_0_ptr_2_enq_func;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_0_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_1_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_2_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_0_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_1_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_2_enq_prd;
    logic [4:0] fifo_0_ptr_0_enq_rd;
    logic [4:0] fifo_0_ptr_1_enq_rd;
    logic [4:0] fifo_0_ptr_2_enq_rd;  
    logic [`EXCEPT_WIDTH-1:0] fifo_0_ptr_0_enq_excep;
    logic [`EXCEPT_WIDTH-1:0] fifo_0_ptr_1_enq_excep;
    logic [`EXCEPT_WIDTH-1:0] fifo_0_ptr_2_enq_excep; 
    logic [31:0] fifo_0_ptr_0_enq_imm;
    logic [31:0] fifo_0_ptr_1_enq_imm;
    logic [31:0] fifo_0_ptr_2_enq_imm;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_0_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_1_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_2_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_0_enq_prk;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_1_enq_prk;
    logic [`Preg_FL_Width-1:0] fifo_0_ptr_2_enq_prk;
    logic [31:0] fifo_0_ptr_0_enq_inst;
    logic [31:0] fifo_0_ptr_1_enq_inst;
    logic [31:0] fifo_0_ptr_2_enq_inst;
    logic [31:0] fifo_0_ptr_0_enq_badv;
    logic [31:0] fifo_0_ptr_1_enq_badv;
    logic [31:0] fifo_0_ptr_2_enq_badv;
    // logic [31:0] fifo_0_ptr_0_enq_paddr;
    // logic [31:0] fifo_0_ptr_1_enq_paddr;
    // logic [31:0] fifo_0_ptr_2_enq_paddr;


    

    logic [31:0] fifo_1_ptr_0_enq_pc;
    logic [31:0] fifo_1_ptr_1_enq_pc;
    logic [31:0] fifo_1_ptr_2_enq_pc;
    logic [21:0] fifo_1_ptr_0_enq_op;
    logic [21:0] fifo_1_ptr_1_enq_op;
    logic [21:0] fifo_1_ptr_2_enq_op;
    logic [`FUNC_WIDTH-1:0] fifo_1_ptr_0_enq_func;
    logic [`FUNC_WIDTH-1:0] fifo_1_ptr_1_enq_func;
    logic [`FUNC_WIDTH-1:0] fifo_1_ptr_2_enq_func;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_0_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_1_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_2_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_0_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_1_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_2_enq_prd;
    logic [4:0] fifo_1_ptr_0_enq_rd;
    logic [4:0] fifo_1_ptr_1_enq_rd;
    logic [4:0] fifo_1_ptr_2_enq_rd;  
    logic [`EXCEPT_WIDTH-1:0] fifo_1_ptr_0_enq_excep;
    logic [`EXCEPT_WIDTH-1:0] fifo_1_ptr_1_enq_excep;
    logic [`EXCEPT_WIDTH-1:0] fifo_1_ptr_2_enq_excep;
    logic [31:0] fifo_1_ptr_0_enq_imm;
    logic [31:0] fifo_1_ptr_1_enq_imm;
    logic [31:0] fifo_1_ptr_2_enq_imm;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_0_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_1_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_2_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_0_enq_prk;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_1_enq_prk;
    logic [`Preg_FL_Width-1:0] fifo_1_ptr_2_enq_prk;
    logic [31:0] fifo_1_ptr_0_enq_inst;
    logic [31:0] fifo_1_ptr_1_enq_inst;
    logic [31:0] fifo_1_ptr_2_enq_inst;
    logic [31:0] fifo_1_ptr_0_enq_badv;
    logic [31:0] fifo_1_ptr_1_enq_badv;
    logic [31:0] fifo_1_ptr_2_enq_badv;
    // logic [31:0] fifo_1_ptr_0_enq_paddr;
    // logic [31:0] fifo_1_ptr_1_enq_paddr;
    // logic [31:0] fifo_1_ptr_2_enq_paddr;

    logic [31:0] fifo_2_ptr_0_enq_pc;
    logic [31:0] fifo_2_ptr_1_enq_pc;
    logic [31:0] fifo_2_ptr_2_enq_pc;
    logic [21:0] fifo_2_ptr_0_enq_op;
    logic [21:0] fifo_2_ptr_1_enq_op;
    logic [21:0] fifo_2_ptr_2_enq_op;
    logic [`FUNC_WIDTH-1:0] fifo_2_ptr_0_enq_func;
    logic [`FUNC_WIDTH-1:0] fifo_2_ptr_1_enq_func;
    logic [`FUNC_WIDTH-1:0] fifo_2_ptr_2_enq_func;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_0_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_1_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_2_enq_pprd;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_0_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_1_enq_prd;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_2_enq_prd;
    logic [4:0] fifo_2_ptr_0_enq_rd;
    logic [4:0] fifo_2_ptr_1_enq_rd;
    logic [4:0] fifo_2_ptr_2_enq_rd;  
    logic [`EXCEPT_WIDTH-1:0] fifo_2_ptr_0_enq_excep;
    logic [`EXCEPT_WIDTH-1:0] fifo_2_ptr_1_enq_excep;
    logic [`EXCEPT_WIDTH-1:0] fifo_2_ptr_2_enq_excep;
    logic [31:0] fifo_2_ptr_0_enq_imm;
    logic [31:0] fifo_2_ptr_1_enq_imm;
    logic [31:0] fifo_2_ptr_2_enq_imm;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_0_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_1_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_2_enq_prj;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_0_enq_prk;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_1_enq_prk;
    logic [`Preg_FL_Width-1:0] fifo_2_ptr_2_enq_prk;
    logic [31:0] fifo_2_ptr_0_enq_inst;
    logic [31:0] fifo_2_ptr_1_enq_inst;
    logic [31:0] fifo_2_ptr_2_enq_inst;
    logic [31:0] fifo_2_ptr_0_enq_badv;
    logic [31:0] fifo_2_ptr_1_enq_badv;
    logic [31:0] fifo_2_ptr_2_enq_badv;
    // logic [31:0] fifo_2_ptr_0_enq_paddr;
    // logic [31:0] fifo_2_ptr_1_enq_paddr;
    // logic [31:0] fifo_2_ptr_2_enq_paddr;

    logic [13:0] enqIdx_0_offset_0;
    logic [13:0] enqIdx_0_offset_1;
    logic [13:0] enqIdx_0_offset_2;

    logic [13:0] enqIdx_1_offset_0;
    logic [13:0] enqIdx_1_offset_1;
    logic [13:0] enqIdx_1_offset_2;

    logic [13:0] enqIdx_2_offset_0;
    logic [13:0] enqIdx_2_offset_1;
    logic [13:0] enqIdx_2_offset_2;

    assign fifo_0_ptr_0_enq_pc = enqPtr_0[0] ? io_enq_bits_pc_0 : 32'h0;
    assign fifo_0_ptr_1_enq_pc = enqPtr_1[0] ? io_enq_bits_pc_1 : 32'h0;
    assign fifo_0_ptr_2_enq_pc = enqPtr_2[0] ? io_enq_bits_pc_2 : 32'h0;

    assign fifo_0_ptr_0_enq_op = enqPtr_0[0] ? io_enq_bits_op_0 : 22'h0;
    assign fifo_0_ptr_1_enq_op = enqPtr_1[0] ? io_enq_bits_op_1 : 22'h0;
    assign fifo_0_ptr_2_enq_op = enqPtr_2[0] ? io_enq_bits_op_2 : 22'h0;

    assign fifo_0_ptr_0_enq_func = enqPtr_0[0] ? io_enq_bits_func_0 : `FUNC_WIDTH'h0;
    assign fifo_0_ptr_1_enq_func = enqPtr_1[0] ? io_enq_bits_func_1 : `FUNC_WIDTH'h0;
    assign fifo_0_ptr_2_enq_func = enqPtr_2[0] ? io_enq_bits_func_2 : `FUNC_WIDTH'h0;

    assign fifo_0_ptr_0_enq_rd = enqPtr_0[0] ? io_enq_bits_rd_0 : 5'h0;
    assign fifo_0_ptr_1_enq_rd = enqPtr_1[0] ? io_enq_bits_rd_1 : 5'h0;
    assign fifo_0_ptr_2_enq_rd = enqPtr_2[0] ? io_enq_bits_rd_2 : 5'h0;

    assign fifo_0_ptr_0_enq_pprd = enqPtr_0[0] ? io_enq_bits_Opreg_0 : `Preg_FL_Width'h0;
    assign fifo_0_ptr_1_enq_pprd = enqPtr_1[0] ? io_enq_bits_Opreg_1 : `Preg_FL_Width'h0;
    assign fifo_0_ptr_2_enq_pprd = enqPtr_2[0] ? io_enq_bits_Opreg_2 : `Preg_FL_Width'h0;

    assign fifo_0_ptr_0_enq_prd = enqPtr_0[0] ? io_enq_bits_preg_0 : `Preg_FL_Width'h0;
    assign fifo_0_ptr_1_enq_prd = enqPtr_1[0] ? io_enq_bits_preg_1 : `Preg_FL_Width'h0;
    assign fifo_0_ptr_2_enq_prd = enqPtr_2[0] ? io_enq_bits_preg_2 : `Preg_FL_Width'h0;

    assign fifo_0_ptr_0_enq_excep = enqPtr_0[0] ? io_enq_bits_excep_0 : 0000000;
    assign fifo_0_ptr_1_enq_excep = enqPtr_1[0] ? io_enq_bits_excep_1 : 0000000;
    assign fifo_0_ptr_2_enq_excep = enqPtr_2[0] ? io_enq_bits_excep_2 : 0000000;

    assign fifo_0_ptr_0_enq_imm = enqPtr_0[0] ? io_enq_bits_imm_0 : 32'h0;
    assign fifo_0_ptr_1_enq_imm = enqPtr_1[0] ? io_enq_bits_imm_1 : 32'h0;
    assign fifo_0_ptr_2_enq_imm = enqPtr_2[0] ? io_enq_bits_imm_2 : 32'h0;

    assign fifo_0_ptr_0_enq_prj = enqPtr_0[0] ? io_enq_bits_prj_0 : `Preg_FL_Width'h0;
    assign fifo_0_ptr_1_enq_prj = enqPtr_1[0] ? io_enq_bits_prj_1 : `Preg_FL_Width'h0;
    assign fifo_0_ptr_2_enq_prj = enqPtr_2[0] ? io_enq_bits_prj_2 : `Preg_FL_Width'h0;

    assign fifo_0_ptr_0_enq_prk = enqPtr_0[0] ? io_enq_bits_prk_0 : `Preg_FL_Width'h0;
    assign fifo_0_ptr_1_enq_prk = enqPtr_1[0] ? io_enq_bits_prk_1 : `Preg_FL_Width'h0;
    assign fifo_0_ptr_2_enq_prk = enqPtr_2[0] ? io_enq_bits_prk_2 : `Preg_FL_Width'h0;

    assign fifo_0_ptr_0_enq_inst = enqPtr_0[0] ? io_enq_bits_inst_0 : 32'h0;
    assign fifo_0_ptr_1_enq_inst = enqPtr_1[0] ? io_enq_bits_inst_1 : 32'h0;
    assign fifo_0_ptr_2_enq_inst = enqPtr_2[0] ? io_enq_bits_inst_2 : 32'h0;

    assign fifo_0_ptr_0_enq_badv = enqPtr_0[0] ? io_enq_bits_badv_0 : 32'h0;
    assign fifo_0_ptr_1_enq_badv = enqPtr_1[0] ? io_enq_bits_badv_1 : 32'h0;
    assign fifo_0_ptr_2_enq_badv = enqPtr_2[0] ? io_enq_bits_badv_2 : 32'h0;

    // assign fifo_0_ptr_0_enq_paddr = enqPtr_0[0] ? io_enq_bits_paddr_0 : 32'h0;
    // assign fifo_0_ptr_1_enq_paddr = enqPtr_1[0] ? io_enq_bits_paddr_1 : 32'h0;
    // assign fifo_0_ptr_2_enq_paddr = enqPtr_2[0] ? io_enq_bits_paddr_2 : 32'h0;

    assign fifo_1_ptr_0_enq_pc = enqPtr_0[1] ? io_enq_bits_pc_0 : 32'h0;
    assign fifo_1_ptr_1_enq_pc = enqPtr_1[1] ? io_enq_bits_pc_1 : 32'h0;
    assign fifo_1_ptr_2_enq_pc = enqPtr_2[1] ? io_enq_bits_pc_2 : 32'h0;

    assign fifo_1_ptr_0_enq_op = enqPtr_0[1] ? io_enq_bits_op_0 : 22'h0;
    assign fifo_1_ptr_1_enq_op = enqPtr_1[1] ? io_enq_bits_op_1 : 22'h0;
    assign fifo_1_ptr_2_enq_op = enqPtr_2[1] ? io_enq_bits_op_2 : 22'h0;

    assign fifo_1_ptr_0_enq_func = enqPtr_0[1] ? io_enq_bits_func_0 : `FUNC_WIDTH'h0;
    assign fifo_1_ptr_1_enq_func = enqPtr_1[1] ? io_enq_bits_func_1 : `FUNC_WIDTH'h0;
    assign fifo_1_ptr_2_enq_func = enqPtr_2[1] ? io_enq_bits_func_2 : `FUNC_WIDTH'h0; 

    assign fifo_1_ptr_0_enq_rd = enqPtr_0[1] ? io_enq_bits_rd_0 : 5'h0; 
    assign fifo_1_ptr_1_enq_rd = enqPtr_1[1] ? io_enq_bits_rd_1 : 5'h0; 
    assign fifo_1_ptr_2_enq_rd = enqPtr_2[1] ? io_enq_bits_rd_2 : 5'h0; 

    assign fifo_1_ptr_0_enq_pprd = enqPtr_0[1] ? io_enq_bits_Opreg_0 : `Preg_FL_Width'h0;
    assign fifo_1_ptr_1_enq_pprd = enqPtr_1[1] ? io_enq_bits_Opreg_1 : `Preg_FL_Width'h0;
    assign fifo_1_ptr_2_enq_pprd = enqPtr_2[1] ? io_enq_bits_Opreg_2 : `Preg_FL_Width'h0;

    assign fifo_1_ptr_0_enq_prd = enqPtr_0[1] ? io_enq_bits_preg_0 : `Preg_FL_Width'h0;
    assign fifo_1_ptr_1_enq_prd = enqPtr_1[1] ? io_enq_bits_preg_1 : `Preg_FL_Width'h0;
    assign fifo_1_ptr_2_enq_prd = enqPtr_2[1] ? io_enq_bits_preg_2 : `Preg_FL_Width'h0;

    assign fifo_1_ptr_0_enq_excep = enqPtr_0[1] ? io_enq_bits_excep_0 : 0000000;
    assign fifo_1_ptr_1_enq_excep = enqPtr_1[1] ? io_enq_bits_excep_1 : 0000000;
    assign fifo_1_ptr_2_enq_excep = enqPtr_2[1] ? io_enq_bits_excep_2 : 0000000;

    assign fifo_1_ptr_0_enq_imm = enqPtr_0[1] ? io_enq_bits_imm_0 : 32'h0;
    assign fifo_1_ptr_1_enq_imm = enqPtr_1[1] ? io_enq_bits_imm_1 : 32'h0;
    assign fifo_1_ptr_2_enq_imm = enqPtr_2[1] ? io_enq_bits_imm_2 : 32'h0;

    assign fifo_1_ptr_0_enq_prj = enqPtr_0[1] ? io_enq_bits_prj_0 : `Preg_FL_Width'h0;
    assign fifo_1_ptr_1_enq_prj = enqPtr_1[1] ? io_enq_bits_prj_1 : `Preg_FL_Width'h0;
    assign fifo_1_ptr_2_enq_prj = enqPtr_2[1] ? io_enq_bits_prj_2 : `Preg_FL_Width'h0;

    assign fifo_1_ptr_0_enq_prk = enqPtr_0[1] ? io_enq_bits_prk_0 : `Preg_FL_Width'h0;
    assign fifo_1_ptr_1_enq_prk = enqPtr_1[1] ? io_enq_bits_prk_1 : `Preg_FL_Width'h0;
    assign fifo_1_ptr_2_enq_prk = enqPtr_2[1] ? io_enq_bits_prk_2 : `Preg_FL_Width'h0;

    assign fifo_1_ptr_0_enq_inst = enqPtr_0[1] ? io_enq_bits_inst_0 : 32'h0;
    assign fifo_1_ptr_1_enq_inst = enqPtr_1[1] ? io_enq_bits_inst_1 : 32'h0;
    assign fifo_1_ptr_2_enq_inst = enqPtr_2[1] ? io_enq_bits_inst_2 : 32'h0;

    assign fifo_1_ptr_0_enq_badv = enqPtr_0[1] ? io_enq_bits_badv_0 : 32'h0;
    assign fifo_1_ptr_1_enq_badv = enqPtr_1[1] ? io_enq_bits_badv_1 : 32'h0;
    assign fifo_1_ptr_2_enq_badv = enqPtr_2[1] ? io_enq_bits_badv_2 : 32'h0;

    // assign fifo_1_ptr_0_enq_paddr = enqPtr_0[1] ? io_enq_bits_paddr_0 : 32'h0;
    // assign fifo_1_ptr_1_enq_paddr = enqPtr_1[1] ? io_enq_bits_paddr_1 : 32'h0;
    // assign fifo_1_ptr_2_enq_paddr = enqPtr_2[1] ? io_enq_bits_paddr_2 : 32'h0;

    assign fifo_2_ptr_0_enq_pc = enqPtr_0[2] ? io_enq_bits_pc_0 : 32'h0;
    assign fifo_2_ptr_1_enq_pc = enqPtr_1[2] ? io_enq_bits_pc_1 : 32'h0;
    assign fifo_2_ptr_2_enq_pc = enqPtr_2[2] ? io_enq_bits_pc_2 : 32'h0;

    assign fifo_2_ptr_0_enq_op = enqPtr_0[2] ? io_enq_bits_op_0 : 22'h0;
    assign fifo_2_ptr_1_enq_op = enqPtr_1[2] ? io_enq_bits_op_1 : 22'h0;
    assign fifo_2_ptr_2_enq_op = enqPtr_2[2] ? io_enq_bits_op_2 : 22'h0;

    assign fifo_2_ptr_0_enq_func = enqPtr_0[2] ? io_enq_bits_func_0 : `FUNC_WIDTH'h0;
    assign fifo_2_ptr_1_enq_func = enqPtr_1[2] ? io_enq_bits_func_1 : `FUNC_WIDTH'h0;
    assign fifo_2_ptr_2_enq_func = enqPtr_2[2] ? io_enq_bits_func_2 : `FUNC_WIDTH'h0;

    assign fifo_2_ptr_0_enq_rd = enqPtr_0[2] ? io_enq_bits_rd_0 : 5'h0;
    assign fifo_2_ptr_1_enq_rd = enqPtr_1[2] ? io_enq_bits_rd_1 : 5'h0;
    assign fifo_2_ptr_2_enq_rd = enqPtr_2[2] ? io_enq_bits_rd_2 : 5'h0;

    assign fifo_2_ptr_0_enq_pprd = enqPtr_0[2] ? io_enq_bits_Opreg_0 : `Preg_FL_Width'h0;
    assign fifo_2_ptr_1_enq_pprd = enqPtr_1[2] ? io_enq_bits_Opreg_1 : `Preg_FL_Width'h0;
    assign fifo_2_ptr_2_enq_pprd = enqPtr_2[2] ? io_enq_bits_Opreg_2 : `Preg_FL_Width'h0;

    assign fifo_2_ptr_0_enq_prd = enqPtr_0[2] ? io_enq_bits_preg_0 : `Preg_FL_Width'h0;
    assign fifo_2_ptr_1_enq_prd = enqPtr_1[2] ? io_enq_bits_preg_1 : `Preg_FL_Width'h0;
    assign fifo_2_ptr_2_enq_prd = enqPtr_2[2] ? io_enq_bits_preg_2 : `Preg_FL_Width'h0;

    assign fifo_2_ptr_0_enq_excep = enqPtr_0[2] ? io_enq_bits_excep_0 : 0000000;
    assign fifo_2_ptr_1_enq_excep = enqPtr_1[2] ? io_enq_bits_excep_1 : 0000000;
    assign fifo_2_ptr_2_enq_excep = enqPtr_2[2] ? io_enq_bits_excep_2 : 0000000;

    assign fifo_2_ptr_0_enq_imm = enqPtr_0[2] ? io_enq_bits_imm_0 : 32'h0;
    assign fifo_2_ptr_1_enq_imm = enqPtr_1[2] ? io_enq_bits_imm_1 : 32'h0;
    assign fifo_2_ptr_2_enq_imm = enqPtr_2[2] ? io_enq_bits_imm_2 : 32'h0;

    assign fifo_2_ptr_0_enq_prj = enqPtr_0[2] ? io_enq_bits_prj_0 : `Preg_FL_Width'h0;
    assign fifo_2_ptr_1_enq_prj = enqPtr_1[2] ? io_enq_bits_prj_1 : `Preg_FL_Width'h0;
    assign fifo_2_ptr_2_enq_prj = enqPtr_2[2] ? io_enq_bits_prj_2 : `Preg_FL_Width'h0;

    assign fifo_2_ptr_0_enq_prk = enqPtr_0[2] ? io_enq_bits_prk_0 : `Preg_FL_Width'h0;
    assign fifo_2_ptr_1_enq_prk = enqPtr_1[2] ? io_enq_bits_prk_1 : `Preg_FL_Width'h0;
    assign fifo_2_ptr_2_enq_prk = enqPtr_2[2] ? io_enq_bits_prk_2 : `Preg_FL_Width'h0;

    assign fifo_2_ptr_0_enq_inst = enqPtr_0[2] ? io_enq_bits_inst_0 : 32'h0;
    assign fifo_2_ptr_1_enq_inst = enqPtr_1[2] ? io_enq_bits_inst_1 : 32'h0;
    assign fifo_2_ptr_2_enq_inst = enqPtr_2[2] ? io_enq_bits_inst_2 : 32'h0;

    assign fifo_2_ptr_0_enq_badv = enqPtr_0[2] ? io_enq_bits_badv_0 : 32'h0;
    assign fifo_2_ptr_1_enq_badv = enqPtr_1[2] ? io_enq_bits_badv_1 : 32'h0;
    assign fifo_2_ptr_2_enq_badv = enqPtr_2[2] ? io_enq_bits_badv_2 : 32'h0;

    // assign fifo_2_ptr_0_enq_paddr = enqPtr_0[2] ? io_enq_bits_paddr_0 : 32'h0;
    // assign fifo_2_ptr_1_enq_paddr = enqPtr_1[2] ? io_enq_bits_paddr_1 : 32'h0;
    // assign fifo_2_ptr_2_enq_paddr = enqPtr_2[2] ? io_enq_bits_paddr_2 : 32'h0;

    assign enqIdx_0_offset_0 = enqPtr_0[0] ? fifo_0_enqIdx : 14'h0;
    assign enqIdx_0_offset_1 = enqPtr_0[1] ? fifo_1_enqIdx : 14'h0;
    assign enqIdx_0_offset_2 = enqPtr_0[2] ? fifo_2_enqIdx : 14'h0;

    assign enqIdx_1_offset_0 = enqPtr_1[0] ? fifo_0_enqIdx : 14'h0;
    assign enqIdx_1_offset_1 = enqPtr_1[1] ? fifo_1_enqIdx : 14'h0;
    assign enqIdx_1_offset_2 = enqPtr_1[2] ? fifo_2_enqIdx : 14'h0;

    assign enqIdx_2_offset_0 = enqPtr_2[0] ? fifo_0_enqIdx : 14'h0;
    assign enqIdx_2_offset_1 = enqPtr_2[1] ? fifo_1_enqIdx : 14'h0;
    assign enqIdx_2_offset_2 = enqPtr_2[2] ? fifo_2_enqIdx : 14'h0;

    reg [2:0] deqPtr_0;
    reg [2:0] deqPtr_1;

    logic deq_0_valid_select;
    assign deq_0_valid_select = (deqPtr_0[0] & fifo_0_deq_valid) | (deqPtr_0[1] & fifo_1_deq_valid) | deqPtr_0[2] & fifo_2_deq_valid;
    logic deq_1_valid_select;
    assign deq_1_valid_select = (deqPtr_1[0] & fifo_0_deq_valid) | (deqPtr_1[1] & fifo_1_deq_valid) | deqPtr_1[2] & fifo_2_deq_valid;

    logic [31:0] deq_0_ptr_0_pc;
    logic [31:0] deq_0_ptr_1_pc;
    logic [31:0] deq_0_ptr_2_pc;
    logic [21:0] deq_0_ptr_0_op;
    logic [21:0] deq_0_ptr_1_op;
    logic [21:0] deq_0_ptr_2_op;
    logic [`FUNC_WIDTH-1:0] deq_0_ptr_0_func;
    logic [`FUNC_WIDTH-1:0] deq_0_ptr_1_func;
    logic [`FUNC_WIDTH-1:0] deq_0_ptr_2_func;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_0_pprd;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_1_pprd;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_2_pprd;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_0_prd;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_1_prd;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_2_prd;
    logic [4:0] deq_0_ptr_0_rd;
    logic [4:0] deq_0_ptr_1_rd;
    logic [4:0] deq_0_ptr_2_rd;  
    logic [`EXCEPT_WIDTH-1:0] deq_0_ptr_0_excep;
    logic [`EXCEPT_WIDTH-1:0] deq_0_ptr_1_excep;
    logic [`EXCEPT_WIDTH-1:0] deq_0_ptr_2_excep;
    logic [31:0] deq_0_ptr_0_imm;
    logic [31:0] deq_0_ptr_1_imm;
    logic [31:0] deq_0_ptr_2_imm;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_0_prj;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_1_prj;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_2_prj;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_0_prk;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_1_prk;
    logic [`Preg_FL_Width-1:0] deq_0_ptr_2_prk;
    logic [31:0] deq_0_ptr_0_inst;
    logic [31:0] deq_0_ptr_1_inst;
    logic [31:0] deq_0_ptr_2_inst;
    logic [31:0] deq_0_ptr_0_badv;
    logic [31:0] deq_0_ptr_1_badv;
    logic [31:0] deq_0_ptr_2_badv;

    // logic [31:0] deq_0_ptr_0_paddr;
    // logic [31:0] deq_0_ptr_1_paddr;
    // logic [31:0] deq_0_ptr_2_paddr;

    logic [31:0] deq_1_ptr_0_pc;
    logic [31:0] deq_1_ptr_1_pc;
    logic [31:0] deq_1_ptr_2_pc;
    logic [21:0] deq_1_ptr_0_op;
    logic [21:0] deq_1_ptr_1_op;
    logic [21:0] deq_1_ptr_2_op;
    logic [`FUNC_WIDTH-1:0] deq_1_ptr_0_func;
    logic [`FUNC_WIDTH-1:0] deq_1_ptr_1_func;
    logic [`FUNC_WIDTH-1:0] deq_1_ptr_2_func;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_0_pprd;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_1_pprd;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_2_pprd;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_0_prd;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_1_prd;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_2_prd;
    logic [4:0] deq_1_ptr_0_rd;
    logic [4:0] deq_1_ptr_1_rd;
    logic [4:0] deq_1_ptr_2_rd;  
    logic [`EXCEPT_WIDTH-1:0] deq_1_ptr_0_excep;
    logic [`EXCEPT_WIDTH-1:0] deq_1_ptr_1_excep;
    logic [`EXCEPT_WIDTH-1:0] deq_1_ptr_2_excep;
    logic [31:0] deq_1_ptr_0_imm;
    logic [31:0] deq_1_ptr_1_imm;
    logic [31:0] deq_1_ptr_2_imm;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_0_prj;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_1_prj;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_2_prj;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_0_prk;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_1_prk;
    logic [`Preg_FL_Width-1:0] deq_1_ptr_2_prk;
    logic [31:0] deq_1_ptr_0_inst;
    logic [31:0] deq_1_ptr_1_inst;
    logic [31:0] deq_1_ptr_2_inst;
    // TODO: 3. deq_1_ptr_0_badv;等写法完全照抄deq_1_ptr_0_inst
    logic [31:0] deq_1_ptr_0_badv;
    logic [31:0] deq_1_ptr_1_badv;
    logic [31:0] deq_1_ptr_2_badv;

    assign fifo_0_wen_cmt = deqPtr_0[0] & io_wen_cmt_0;
    assign fifo_1_wen_cmt = deqPtr_0[1] & io_wen_cmt_0;
    assign fifo_2_wen_cmt = deqPtr_0[2] & io_wen_cmt_0;

    assign fifo_0_wdata_cmt_complete = deqPtr_0[0] & io_wdata_cmt_0_complete;
    assign fifo_1_wdata_cmt_complete = deqPtr_0[1] & io_wdata_cmt_0_complete;
    assign fifo_2_wdata_cmt_complete = deqPtr_0[2] & io_wdata_cmt_0_complete;
    assign fifo_0_wdata_cmt_nxtCmtEn = deqPtr_0[0] & io_wdata_cmt_0_nxtCmtEn;
    assign fifo_1_wdata_cmt_nxtCmtEn = deqPtr_0[1] & io_wdata_cmt_0_nxtCmtEn;
    assign fifo_2_wdata_cmt_nxtCmtEn = deqPtr_0[2] & io_wdata_cmt_0_nxtCmtEn;
    assign io_deq_0_hptr = ({14{deqPtr_0[0]}} & fifo_0_hptr) | ({14{deqPtr_0[1]}} & fifo_1_hptr) | ({14{deqPtr_0[2]}} & fifo_2_hptr);
    assign io_deq_1_hptr = ({14{deqPtr_1[0]}} & fifo_0_hptr) | ({14{deqPtr_1[1]}} & fifo_1_hptr) | ({14{deqPtr_1[2]}} & fifo_2_hptr);

    assign io_deq_0_qidx = deqPtr_0;
    assign io_deq_1_qidx = deqPtr_1;

    assign deq_0_ptr_0_pc = deqPtr_0[0] ? fifo_0_deq_pc : 32'h0;
    assign deq_0_ptr_1_pc = deqPtr_0[1] ? fifo_1_deq_pc : 32'h0;
    assign deq_0_ptr_2_pc = deqPtr_0[2] ? fifo_2_deq_pc : 32'h0;

    assign deq_0_ptr_0_op = deqPtr_0[0] ? fifo_0_deq_op : 22'h0;
    assign deq_0_ptr_1_op = deqPtr_0[1] ? fifo_1_deq_op : 22'h0;
    assign deq_0_ptr_2_op = deqPtr_0[2] ? fifo_2_deq_op : 22'h0;

    assign deq_0_ptr_0_func = deqPtr_0[0] ? fifo_0_deq_func : `FUNC_WIDTH'h0;
    assign deq_0_ptr_1_func = deqPtr_0[1] ? fifo_1_deq_func : `FUNC_WIDTH'h0;
    assign deq_0_ptr_2_func = deqPtr_0[2] ? fifo_2_deq_func : `FUNC_WIDTH'h0;

    assign deq_0_ptr_0_pprd = deqPtr_0[0] ? fifo_0_deq_pprd : `Preg_FL_Width'h0;
    assign deq_0_ptr_1_pprd = deqPtr_0[1] ? fifo_1_deq_pprd : `Preg_FL_Width'h0;
    assign deq_0_ptr_2_pprd = deqPtr_0[2] ? fifo_2_deq_pprd : `Preg_FL_Width'h0;

    assign deq_0_ptr_0_prd = deqPtr_0[0] ? fifo_0_deq_prd : `Preg_FL_Width'h0;
    assign deq_0_ptr_1_prd = deqPtr_0[1] ? fifo_1_deq_prd : `Preg_FL_Width'h0;
    assign deq_0_ptr_2_prd = deqPtr_0[2] ? fifo_2_deq_prd : `Preg_FL_Width'h0;

    assign deq_0_ptr_0_rd = deqPtr_0[0] ? fifo_0_deq_rd : 5'h0;
    assign deq_0_ptr_1_rd = deqPtr_0[1] ? fifo_1_deq_rd : 5'h0;
    assign deq_0_ptr_2_rd = deqPtr_0[2] ? fifo_2_deq_rd : 5'h0;

    assign deq_0_ptr_0_excep = deqPtr_0[0] ? fifo_0_deq_excep : 0000000;
    assign deq_0_ptr_1_excep = deqPtr_0[1] ? fifo_1_deq_excep : 0000000;
    assign deq_0_ptr_2_excep = deqPtr_0[2] ? fifo_2_deq_excep : 0000000;

    assign deq_0_ptr_0_imm = deqPtr_0[0] ? fifo_0_deq_imm : 32'h0;
    assign deq_0_ptr_1_imm = deqPtr_0[1] ? fifo_1_deq_imm : 32'h0;
    assign deq_0_ptr_2_imm = deqPtr_0[2] ? fifo_2_deq_imm : 32'h0;

    assign deq_0_ptr_0_prj = deqPtr_0[0] ? fifo_0_deq_prj : `Preg_FL_Width'h0;
    assign deq_0_ptr_1_prj = deqPtr_0[1] ? fifo_1_deq_prj : `Preg_FL_Width'h0;
    assign deq_0_ptr_2_prj = deqPtr_0[2] ? fifo_2_deq_prj : `Preg_FL_Width'h0;

    assign deq_0_ptr_0_prk = deqPtr_0[0] ? fifo_0_deq_prk : `Preg_FL_Width'h0;
    assign deq_0_ptr_1_prk = deqPtr_0[1] ? fifo_1_deq_prk : `Preg_FL_Width'h0;
    assign deq_0_ptr_2_prk = deqPtr_0[2] ? fifo_2_deq_prk : `Preg_FL_Width'h0;

    assign deq_0_ptr_0_inst = deqPtr_0[0] ? fifo_0_deq_inst : 32'h0;
    assign deq_0_ptr_1_inst = deqPtr_0[1] ? fifo_1_deq_inst : 32'h0;
    assign deq_0_ptr_2_inst = deqPtr_0[2] ? fifo_2_deq_inst : 32'h0;

    assign deq_0_ptr_0_badv = deqPtr_0[0] ? fifo_0_deq_badv : 32'h0;
    assign deq_0_ptr_1_badv = deqPtr_0[1] ? fifo_1_deq_badv : 32'h0;
    assign deq_0_ptr_2_badv = deqPtr_0[2] ? fifo_2_deq_badv : 32'h0;

    // assign deq_0_ptr_0_paddr = deqPtr_0[0] ? fifo_0_deq_paddr : 32'h0;
    // assign deq_0_ptr_1_paddr = deqPtr_0[1] ? fifo_1_deq_paddr : 32'h0;
    // assign deq_0_ptr_2_paddr = deqPtr_0[2] ? fifo_2_deq_paddr : 32'h0;

    assign deq_1_ptr_0_pc = deqPtr_1[0] ? fifo_0_deq_pc : 32'h0;
    assign deq_1_ptr_1_pc = deqPtr_1[1] ? fifo_1_deq_pc : 32'h0;
    assign deq_1_ptr_2_pc = deqPtr_1[2] ? fifo_2_deq_pc : 32'h0;

    assign deq_1_ptr_0_op = deqPtr_1[0] ? fifo_0_deq_op : 22'h0;
    assign deq_1_ptr_1_op = deqPtr_1[1] ? fifo_1_deq_op : 22'h0;
    assign deq_1_ptr_2_op = deqPtr_1[2] ? fifo_2_deq_op : 22'h0;

    assign deq_1_ptr_0_func = deqPtr_1[0] ? fifo_0_deq_func : `FUNC_WIDTH'h0;
    assign deq_1_ptr_1_func = deqPtr_1[1] ? fifo_1_deq_func : `FUNC_WIDTH'h0;
    assign deq_1_ptr_2_func = deqPtr_1[2] ? fifo_2_deq_func : `FUNC_WIDTH'h0; 

    assign deq_1_ptr_0_pprd = deqPtr_1[0] ? fifo_0_deq_pprd : `Preg_FL_Width'h0;
    assign deq_1_ptr_1_pprd = deqPtr_1[1] ? fifo_1_deq_pprd : `Preg_FL_Width'h0;
    assign deq_1_ptr_2_pprd = deqPtr_1[2] ? fifo_2_deq_pprd : `Preg_FL_Width'h0;

    assign deq_1_ptr_0_prd = deqPtr_1[0] ? fifo_0_deq_prd : `Preg_FL_Width'h0;
    assign deq_1_ptr_1_prd = deqPtr_1[1] ? fifo_1_deq_prd : `Preg_FL_Width'h0;
    assign deq_1_ptr_2_prd = deqPtr_1[2] ? fifo_2_deq_prd : `Preg_FL_Width'h0;

    assign deq_1_ptr_0_rd = deqPtr_1[0] ? fifo_0_deq_rd : 5'h0;
    assign deq_1_ptr_1_rd = deqPtr_1[1] ? fifo_1_deq_rd : 5'h0;
    assign deq_1_ptr_2_rd = deqPtr_1[2] ? fifo_2_deq_rd : 5'h0;  

    assign deq_1_ptr_0_excep = deqPtr_1[0] ? fifo_0_deq_excep : 7'h0;
    assign deq_1_ptr_1_excep = deqPtr_1[1] ? fifo_1_deq_excep : 7'h0;
    assign deq_1_ptr_2_excep = deqPtr_1[2] ? fifo_2_deq_excep : 7'h0;

    assign deq_1_ptr_0_imm = deqPtr_1[0] ? fifo_0_deq_imm : 32'h0;
    assign deq_1_ptr_1_imm = deqPtr_1[1] ? fifo_1_deq_imm : 32'h0;
    assign deq_1_ptr_2_imm = deqPtr_1[2] ? fifo_2_deq_imm : 32'h0;

    assign deq_1_ptr_0_prj = deqPtr_1[0] ? fifo_0_deq_prj : `Preg_FL_Width'h0;
    assign deq_1_ptr_1_prj = deqPtr_1[1] ? fifo_1_deq_prj : `Preg_FL_Width'h0;
    assign deq_1_ptr_2_prj = deqPtr_1[2] ? fifo_2_deq_prj : `Preg_FL_Width'h0;  

    assign deq_1_ptr_0_prk = deqPtr_1[0] ? fifo_0_deq_prk : `Preg_FL_Width'h0;
    assign deq_1_ptr_1_prk = deqPtr_1[1] ? fifo_1_deq_prk : `Preg_FL_Width'h0;
    assign deq_1_ptr_2_prk = deqPtr_1[2] ? fifo_2_deq_prk : `Preg_FL_Width'h0;

    assign deq_1_ptr_0_inst = deqPtr_1[0] ? fifo_0_deq_inst : 32'h0;
    assign deq_1_ptr_1_inst = deqPtr_1[1] ? fifo_1_deq_inst : 32'h0;
    assign deq_1_ptr_2_inst = deqPtr_1[2] ? fifo_2_deq_inst : 32'h0;

    assign deq_1_ptr_0_badv = deqPtr_1[0] ? fifo_0_deq_badv : 32'h0;
    assign deq_1_ptr_1_badv = deqPtr_1[1] ? fifo_1_deq_badv : 32'h0;
    assign deq_1_ptr_2_badv = deqPtr_1[2] ? fifo_2_deq_badv : 32'h0;


    logic  [1:0] counter_temp;
    assign counter_temp = io_enq_valid_1 & allEnqReady ? 2'h2 : {1'h0, io_enq_valid_0 & allEnqReady};
    logic  [1:0] counter;
    assign counter = io_enq_valid_2 & allEnqReady ? 2'h3 : counter_temp;

    reg [2:0] casez_tmp;
    always @(*) begin
      casez(counter)
        2'b00: casez_tmp = enqPtr_0;
        2'b01: casez_tmp = {enqPtr_0[1:0], enqPtr_0[2]};
        2'b10: casez_tmp = {enqPtr_0[0], enqPtr_0[2:1]};
        default: casez_tmp = enqPtr_0;
      endcase
    end

    reg [2:0] casez_tmp_0;
    always @(*) begin
      casez(counter)
        2'b00: casez_tmp_0 = enqPtr_1;
        2'b01: casez_tmp_0 = {enqPtr_1[1:0], enqPtr_1[2]};
        2'b10: casez_tmp_0 = {enqPtr_1[0], enqPtr_1[2:1]};
        default: casez_tmp_0 = enqPtr_1;
      endcase
    end

    reg [2:0] casez_tmp_1;
    always @(*) begin
      casez(counter)
        2'b00: casez_tmp_1 = enqPtr_2;
        2'b01: casez_tmp_1 = {enqPtr_2[1:0], enqPtr_2[2]};
        2'b10: casez_tmp_1 = {enqPtr_2[0], enqPtr_2[2:1]};
        default: casez_tmp_1 = enqPtr_2;
      endcase
    end

    logic [1:0] counter_temp_1;
    assign counter_temp_1 = deq_1_valid_select & io_deq_1_ready 
                            ? 2'h2 : {1'h0, deq_0_valid_select & io_deq_0_ready};

    reg [2:0] casez_tmp_2;
    always @(*) begin
      casez(counter_temp_1)
        2'b00: casez_tmp_2 = deqPtr_0;
        2'b01: casez_tmp_2 = {deqPtr_0[1:0], deqPtr_0[2]};
        2'b10: casez_tmp_2 = {deqPtr_0[0], deqPtr_0[2:1]};
        default: casez_tmp_2 = deqPtr_0;
      endcase
    end

    reg [2:0] casez_tmp_3;
    always @(*) begin
      casez(counter_temp_1)
        2'b00: casez_tmp_3 = deqPtr_1;
        2'b01: casez_tmp_3 = {deqPtr_1[1:0], deqPtr_1[2]};
        2'b10: casez_tmp_3 = {deqPtr_1[0], deqPtr_1[2:1]};
        default: casez_tmp_3 = deqPtr_1;
      endcase
    end

    always @ (posedge clock) begin
      if(reset) begin
        enqPtr_0 <= 3'h1;
        enqPtr_1 <= 3'h2;
        enqPtr_2 <= 3'h4;
        deqPtr_0 <= 3'h1;
        deqPtr_1 <= 3'h2;
      end
      else if(io_flush) begin
        enqPtr_0 <= deqPtr_0;
        enqPtr_1 <= deqPtr_1;
        enqPtr_2 <= {deqPtr_1[1:0],deqPtr_1[2]};
      end
      else begin
        if(allEnqReady) begin
          enqPtr_0 <= casez_tmp;
          enqPtr_1 <= casez_tmp_0;
          enqPtr_2 <= casez_tmp_1;
        end
        deqPtr_0 <= casez_tmp_2;
        deqPtr_1 <= casez_tmp_3;
      end
    end

    assign fifo_0_enq_valid = ((enqPtr_0[0] & io_enq_valid_0) | (enqPtr_1[0] & io_enq_valid_1) | (enqPtr_2[0] & io_enq_valid_2)) & allEnqReady;
    assign fifo_0_enq_rdVld = (enqPtr_0[0] & io_enq_bits_rdVld_0) | (enqPtr_1[0] & io_enq_bits_rdVld_1) | (enqPtr_2[0] & io_enq_bits_rdVld_2);
    assign fifo_0_enq_excep = fifo_0_ptr_0_enq_excep | fifo_0_ptr_1_enq_excep | fifo_0_ptr_2_enq_excep;
    assign fifo_0_enq_pc = fifo_0_ptr_0_enq_pc | fifo_0_ptr_1_enq_pc | fifo_0_ptr_2_enq_pc;
    assign fifo_0_enq_op = fifo_0_ptr_0_enq_op | fifo_0_ptr_1_enq_op | fifo_0_ptr_2_enq_op;
    assign fifo_0_enq_func = fifo_0_ptr_0_enq_func | fifo_0_ptr_1_enq_func | fifo_0_ptr_2_enq_func;
    assign fifo_0_enq_rd = fifo_0_ptr_0_enq_rd | fifo_0_ptr_1_enq_rd | fifo_0_ptr_2_enq_rd;
    assign fifo_0_enq_pprd = fifo_0_ptr_0_enq_pprd | fifo_0_ptr_1_enq_pprd | fifo_0_ptr_2_enq_pprd;
    assign fifo_0_enq_prd = fifo_0_ptr_0_enq_prd | fifo_0_ptr_1_enq_prd | fifo_0_ptr_2_enq_prd;
    assign fifo_0_enq_imm = fifo_0_ptr_0_enq_imm | fifo_0_ptr_1_enq_imm | fifo_0_ptr_2_enq_imm; 
    assign fifo_0_enq_prj = fifo_0_ptr_0_enq_prj | fifo_0_ptr_1_enq_prj | fifo_0_ptr_2_enq_prj;
    assign fifo_0_enq_prk = fifo_0_ptr_0_enq_prk | fifo_0_ptr_1_enq_prk | fifo_0_ptr_2_enq_prk;
    assign fifo_0_enq_inst = fifo_0_ptr_0_enq_inst | fifo_0_ptr_1_enq_inst | fifo_0_ptr_2_enq_inst;
    assign fifo_0_enq_badv = fifo_0_ptr_0_enq_badv | fifo_0_ptr_1_enq_badv | fifo_0_ptr_2_enq_badv;
    // assign fifo_0_enq_paddr = fifo_0_ptr_0_enq_paddr | fifo_0_ptr_1_enq_paddr | fifo_0_ptr_2_enq_paddr;
    assign fifo_0_deq_ready = (deqPtr_0[0] & io_deq_0_ready) | (deqPtr_1[0] & io_deq_1_ready);


    assign fifo_0_wen_0 = io_widx_0_qidx[0] & io_wen_0;
    assign fifo_0_wen_1 = io_widx_1_qidx[0] & io_wen_1;
    assign fifo_0_wen_2 = io_widx_2_qidx[0] & io_wen_2;
    assign fifo_0_wen_3 = io_widx_3_qidx[0] & io_wen_3;
    assign fifo_0_wen_4 = io_widx_4_qidx[0] & io_wen_4;
    assign fifo_0_wen_5 = io_widx_5_qidx[0] & io_wen_5;

    // assign fifo_0_wen_badv = io_widx_5_qidx[0] & bke_rob_wen_badv;
    assign fifo_0_cmt_pass_ls = io_widx_5_qidx[0] & cmt_pass_ls;
    assign fifo_0_cmt_pass_mul = io_widx_4_qidx[0] & cmt_pass_mul;

  


    ROB_FIFO  ROB_FIFO_inst_0 (
    .clock(clock),
    .reset(reset),
    .io_enq_ready(fifo_0_enq_ready),
    .io_enq_valid(fifo_0_enq_valid),

    .io_enq_bits_excep(fifo_0_enq_excep),
    .io_enq_bits_pc(fifo_0_enq_pc),
    .io_enq_bits_op(fifo_0_enq_op),
    .io_enq_bits_func(fifo_0_enq_func),
    .io_enq_bits_rdVld(fifo_0_enq_rdVld),
    .io_enq_bits_rd(fifo_0_enq_rd),
    .io_enq_bits_preg(fifo_0_enq_prd),
    .io_enq_bits_Opreg(fifo_0_enq_pprd),
    .io_enq_imm(fifo_0_enq_imm),
    .io_enq_bits_prj(fifo_0_enq_prj),
    .io_enq_bits_prk(fifo_0_enq_prk),
    .io_enqIdx(fifo_0_enqIdx),      //output
    .io_enqHigh(fifo_0_enqHigh),    //output
    .io_enq_bits_inst(fifo_0_enq_inst),
    .io_enq_bits_badv(fifo_0_enq_badv),
    // .io_enq_bits_paddr(fifo_0_enq_paddr),

    .io_deq_ready(fifo_0_deq_ready),
    .io_deq_valid(fifo_0_deq_valid),
    .io_deq_bits_rd(fifo_0_deq_rd),
    .io_deq_bits_prd(fifo_0_deq_prd),
    .io_deq_bits_pprd(fifo_0_deq_pprd),
    .io_deq_bits_pc(fifo_0_deq_pc),
    .io_deq_bits_excep(fifo_0_deq_excep),
    .io_deq_bits_op(fifo_0_deq_op),
    .io_deq_bits_func(fifo_0_deq_func),
    .io_deq_bits_rdVld(fifo_0_deq_rdVld),
    .io_deq_bits_imm(fifo_0_deq_imm),
    .io_deq_bits_complete(fifo_0_deq_complete),
    .io_deq_bits_nxtCmtEn(fifo_0_deq_nxtCmtEn),
    .hptr(fifo_0_hptr),
    .io_deq_bits_prj(fifo_0_deq_prj),
    .io_deq_bits_prk(fifo_0_deq_prk),
    .io_deq_bits_inst(fifo_0_deq_inst),
    .io_deq_bits_badv(fifo_0_deq_badv),
    // .io_deq_bits_paddr(fifo_0_deq_paddr),

    .io_widx_0(io_widx_0_offset),
    .io_widx_1(io_widx_1_offset),
    .io_widx_2(io_widx_2_offset),
    .io_widx_3(io_widx_3_offset),
    .io_widx_4(io_widx_4_offset),
    .io_widx_5(io_widx_5_offset),
    .io_wen_cmt(fifo_0_wen_cmt),
    .io_wen_0(fifo_0_wen_0),
    .io_wen_1(fifo_0_wen_1),
    .io_wen_2(fifo_0_wen_2),
    .io_wen_3(fifo_0_wen_3),
    .io_wen_4(fifo_0_wen_4),
    .io_wen_5(fifo_0_wen_5),

    .io_wdata_cmt_complete(fifo_0_wdata_cmt_complete),
    .io_wdata_cmt_nxtCmtEn(fifo_0_wdata_cmt_nxtCmtEn),
    .io_wdata_0_complete(io_wdata_0_complete),
    .io_wdata_0_nxtCmtEn(io_wdata_0_nxtCmtEn),
    .io_wdata_1_complete(io_wdata_1_complete),
    .io_wdata_1_nxtCmtEn(io_wdata_1_nxtCmtEn),
    .io_wdata_2_complete(io_wdata_2_complete),
    .io_wdata_2_nxtCmtEn(io_wdata_2_nxtCmtEn),
    .io_wdata_3_complete(io_wdata_3_complete),
    .io_wdata_3_nxtCmtEn(io_wdata_3_nxtCmtEn),
    .io_wdata_4_complete(io_wdata_4_complete),
    .io_wdata_4_nxtCmtEn(io_wdata_4_nxtCmtEn),
    .io_wdata_5_complete(io_wdata_5_complete),
    .io_wdata_5_nxtCmtEn(io_wdata_5_nxtCmtEn),
    .io_wdata_5_excep(io_wdata_5_excep),
    .io_flush(io_flush),
    .eptyn(fifo_0_eptyn),
    .io_wdata_5_badv(io_wdata_5_badv),
    // .io_wdata_5_paddr(io_wdata_5_paddr),
    // .bke_rob_wen_badv(fifo_0_wen_badv),
    .cmt_pass_mul(fifo_0_cmt_pass_mul),
    .cmt_pass_ls(fifo_0_cmt_pass_ls)
    // TODO: 4. 添加vaddr写端口input
    `ifdef DIFFTEST_EN
    ,
    .io_wdata_5_vaddr(io_wdata_5_vaddr)
    `endif

  );


  
  assign fifo_1_enq_valid = ((enqPtr_0[1] & io_enq_valid_0) | (enqPtr_1[1] & io_enq_valid_1) | (enqPtr_2[1] & io_enq_valid_2)) & allEnqReady;
  assign fifo_1_enq_rdVld = (enqPtr_0[1] & io_enq_bits_rdVld_0) | (enqPtr_1[1] & io_enq_bits_rdVld_1) | (enqPtr_2[1] & io_enq_bits_rdVld_2);
  assign fifo_1_enq_excep = fifo_1_ptr_0_enq_excep | fifo_1_ptr_1_enq_excep | fifo_1_ptr_2_enq_excep;
  assign fifo_1_enq_pc = fifo_1_ptr_0_enq_pc | fifo_1_ptr_1_enq_pc | fifo_1_ptr_2_enq_pc;
  assign fifo_1_enq_op = fifo_1_ptr_0_enq_op | fifo_1_ptr_1_enq_op | fifo_1_ptr_2_enq_op;
  assign fifo_1_enq_func = fifo_1_ptr_0_enq_func | fifo_1_ptr_1_enq_func | fifo_1_ptr_2_enq_func;
  assign fifo_1_enq_rd = fifo_1_ptr_0_enq_rd | fifo_1_ptr_1_enq_rd | fifo_1_ptr_2_enq_rd;
  assign fifo_1_enq_pprd = fifo_1_ptr_0_enq_pprd | fifo_1_ptr_1_enq_pprd | fifo_1_ptr_2_enq_pprd;
  assign fifo_1_enq_prd = fifo_1_ptr_0_enq_prd | fifo_1_ptr_1_enq_prd | fifo_1_ptr_2_enq_prd;
  assign fifo_1_enq_imm = fifo_1_ptr_0_enq_imm | fifo_1_ptr_1_enq_imm | fifo_1_ptr_2_enq_imm;
  assign fifo_1_enq_prj = fifo_1_ptr_0_enq_prj | fifo_1_ptr_1_enq_prj | fifo_1_ptr_2_enq_prj;
  assign fifo_1_enq_prk = fifo_1_ptr_0_enq_prk | fifo_1_ptr_1_enq_prk | fifo_1_ptr_2_enq_prk;
  assign fifo_1_enq_inst = fifo_1_ptr_0_enq_inst | fifo_1_ptr_1_enq_inst | fifo_1_ptr_2_enq_inst;
  assign fifo_1_enq_badv = fifo_1_ptr_0_enq_badv | fifo_1_ptr_1_enq_badv | fifo_1_ptr_2_enq_badv;
    // assign fifo_1_enq_paddr = fifo_1_ptr_0_enq_paddr | fifo_1_ptr_1_enq_paddr | fifo_1_ptr_2_enq_paddr;
  assign fifo_1_deq_ready = (deqPtr_0[1] & io_deq_0_ready) | (deqPtr_1[1] & io_deq_1_ready);

  assign fifo_1_wen_0 = io_widx_0_qidx[1] & io_wen_0;
  assign fifo_1_wen_1 = io_widx_1_qidx[1] & io_wen_1;
  assign fifo_1_wen_2 = io_widx_2_qidx[1] & io_wen_2;
  assign fifo_1_wen_3 = io_widx_3_qidx[1] & io_wen_3;
  assign fifo_1_wen_4 = io_widx_4_qidx[1] & io_wen_4;
  assign fifo_1_wen_5 = io_widx_5_qidx[1] & io_wen_5;

  // assign fifo_1_wen_badv = io_widx_5_qidx[1] & bke_rob_wen_badv;
  assign fifo_1_cmt_pass_ls = io_widx_5_qidx[1] & cmt_pass_ls;
  assign fifo_1_cmt_pass_mul = io_widx_4_qidx[1] & cmt_pass_mul;


  ROB_FIFO  ROB_FIFO_inst_1 (
    .clock(clock),
    .reset(reset),
    .io_enq_ready(fifo_1_enq_ready),
    .io_enq_valid(fifo_1_enq_valid),
    .io_enq_bits_excep(fifo_1_enq_excep),
    .io_enq_bits_pc(fifo_1_enq_pc),
    .io_enq_bits_op(fifo_1_enq_op),
    .io_enq_bits_func(fifo_1_enq_func),
    .io_enq_bits_rdVld(fifo_1_enq_rdVld),
    .io_enq_bits_rd(fifo_1_enq_rd),
    .io_enq_bits_preg(fifo_1_enq_prd),
    .io_enq_bits_Opreg(fifo_1_enq_pprd),
    .io_enq_imm(fifo_1_enq_imm),
    .io_enq_bits_prj(fifo_1_enq_prj),
    .io_enq_bits_prk(fifo_1_enq_prk),
    .io_enqIdx(fifo_1_enqIdx),
    .io_enqHigh(fifo_1_enqHigh),
    .io_enq_bits_inst(fifo_1_enq_inst),
    .io_enq_bits_badv(fifo_1_enq_badv),
    // .io_enq_bits_paddr(fifo_1_enq_paddr),

    .io_deq_ready(fifo_1_deq_ready),
    .io_deq_valid(fifo_1_deq_valid),
    .io_deq_bits_rd(fifo_1_deq_rd),
    .io_deq_bits_prd(fifo_1_deq_prd),
    .io_deq_bits_pprd(fifo_1_deq_pprd),
    .io_deq_bits_pc(fifo_1_deq_pc),
    .io_deq_bits_excep(fifo_1_deq_excep),
    .io_deq_bits_op(fifo_1_deq_op),
    .io_deq_bits_func(fifo_1_deq_func),
    .io_deq_bits_rdVld(fifo_1_deq_rdVld),
    .io_deq_bits_imm(fifo_1_deq_imm),
    .io_deq_bits_complete(fifo_1_deq_complete),
    .io_deq_bits_nxtCmtEn(fifo_1_deq_nxtCmtEn),
    .hptr(fifo_1_hptr),
    .io_deq_bits_prj(fifo_1_deq_prj),
    .io_deq_bits_prk(fifo_1_deq_prk),
    .io_deq_bits_inst(fifo_1_deq_inst),
    .io_deq_bits_badv(fifo_1_deq_badv),
    // .io_deq_bits_paddr(fifo_1_deq_paddr),

    .io_widx_0(io_widx_0_offset),
    .io_widx_1(io_widx_1_offset),
    .io_widx_2(io_widx_2_offset),
    .io_widx_3(io_widx_3_offset),
    .io_widx_4(io_widx_4_offset),
    .io_widx_5(io_widx_5_offset),

    .io_wen_cmt(fifo_1_wen_cmt),
    .io_wen_0(fifo_1_wen_0),
    .io_wen_1(fifo_1_wen_1),
    .io_wen_2(fifo_1_wen_2),
    .io_wen_3(fifo_1_wen_3),
    .io_wen_4(fifo_1_wen_4),
    .io_wen_5(fifo_1_wen_5),

    .io_wdata_cmt_complete(fifo_1_wdata_cmt_complete),
    .io_wdata_cmt_nxtCmtEn(fifo_1_wdata_cmt_nxtCmtEn),
    .io_wdata_0_complete(io_wdata_0_complete),
    .io_wdata_0_nxtCmtEn(io_wdata_0_nxtCmtEn),
    .io_wdata_1_complete(io_wdata_1_complete),
    .io_wdata_1_nxtCmtEn(io_wdata_1_nxtCmtEn),
    .io_wdata_2_complete(io_wdata_2_complete),
    .io_wdata_2_nxtCmtEn(io_wdata_2_nxtCmtEn),
    .io_wdata_3_complete(io_wdata_3_complete),
    .io_wdata_3_nxtCmtEn(io_wdata_3_nxtCmtEn),
    .io_wdata_4_complete(io_wdata_4_complete),
    .io_wdata_4_nxtCmtEn(io_wdata_4_nxtCmtEn),
    .io_wdata_5_complete(io_wdata_5_complete),
    .io_wdata_5_nxtCmtEn(io_wdata_5_nxtCmtEn),
    .io_wdata_5_excep(io_wdata_5_excep),
    .io_flush(io_flush),
    .eptyn(fifo_1_eptyn),
    .io_wdata_5_badv(io_wdata_5_badv),
    // .io_wdata_5_paddr(io_wdata_5_paddr),
    // .bke_rob_wen_badv(fifo_1_wen_badv),
    .cmt_pass_mul(fifo_1_cmt_pass_mul),
    .cmt_pass_ls(fifo_1_cmt_pass_ls)
    // TODO: 4
    `ifdef DIFFTEST_EN
    ,
    .io_wdata_5_vaddr(io_wdata_5_vaddr)
    `endif
  );
  assign fifo_2_enq_valid = ((enqPtr_0[2] & io_enq_valid_0) | (enqPtr_1[2] & io_enq_valid_1) | (enqPtr_2[2] & io_enq_valid_2)) & allEnqReady;
  assign fifo_2_enq_rdVld = (enqPtr_0[2] & io_enq_bits_rdVld_0) | (enqPtr_1[2] & io_enq_bits_rdVld_1) | (enqPtr_2[2] & io_enq_bits_rdVld_2);
  assign fifo_2_enq_excep = fifo_2_ptr_0_enq_excep | fifo_2_ptr_1_enq_excep | fifo_2_ptr_2_enq_excep;
  assign fifo_2_enq_pc = fifo_2_ptr_0_enq_pc | fifo_2_ptr_1_enq_pc | fifo_2_ptr_2_enq_pc;
  assign fifo_2_enq_op = fifo_2_ptr_0_enq_op | fifo_2_ptr_1_enq_op | fifo_2_ptr_2_enq_op;
  assign fifo_2_enq_func = fifo_2_ptr_0_enq_func | fifo_2_ptr_1_enq_func | fifo_2_ptr_2_enq_func;
  assign fifo_2_enq_rd = fifo_2_ptr_0_enq_rd | fifo_2_ptr_1_enq_rd | fifo_2_ptr_2_enq_rd;
  assign fifo_2_enq_pprd = fifo_2_ptr_0_enq_pprd | fifo_2_ptr_1_enq_pprd | fifo_2_ptr_2_enq_pprd;
  assign fifo_2_enq_prd = fifo_2_ptr_0_enq_prd | fifo_2_ptr_1_enq_prd | fifo_2_ptr_2_enq_prd;
  assign fifo_2_enq_imm = fifo_2_ptr_0_enq_imm | fifo_2_ptr_1_enq_imm | fifo_2_ptr_2_enq_imm;
  assign fifo_2_enq_prj = fifo_2_ptr_0_enq_prj | fifo_2_ptr_1_enq_prj | fifo_2_ptr_2_enq_prj;
  assign fifo_2_enq_prk = fifo_2_ptr_0_enq_prk | fifo_2_ptr_1_enq_prk | fifo_2_ptr_2_enq_prk;
  assign fifo_2_enq_inst = fifo_2_ptr_0_enq_inst | fifo_2_ptr_1_enq_inst | fifo_2_ptr_2_enq_inst;
  assign fifo_2_enq_badv = fifo_2_ptr_0_enq_badv | fifo_2_ptr_1_enq_badv | fifo_2_ptr_2_enq_badv;
    // assign fifo_2_enq_paddr = fifo_2_ptr_0_enq_paddr | fifo_2_ptr_1_enq_paddr | fifo_2_ptr_2_enq_paddr;
  assign fifo_2_deq_ready = (deqPtr_0[2] & io_deq_0_ready) | (deqPtr_1[2] & io_deq_1_ready);


  assign fifo_2_wen_0 = io_widx_0_qidx[2] & io_wen_0;
  assign fifo_2_wen_1 = io_widx_1_qidx[2] & io_wen_1;
  assign fifo_2_wen_2 = io_widx_2_qidx[2] & io_wen_2;
  assign fifo_2_wen_3 = io_widx_3_qidx[2] & io_wen_3;
  assign fifo_2_wen_4 = io_widx_4_qidx[2] & io_wen_4;
  assign fifo_2_wen_5 = io_widx_5_qidx[2] & io_wen_5;

  // assign fifo_2_wen_badv = io_widx_5_qidx[2] & bke_rob_wen_badv;
  assign fifo_2_cmt_pass_ls = io_widx_5_qidx[2] & cmt_pass_ls;
  assign fifo_2_cmt_pass_mul = io_widx_4_qidx[2] & cmt_pass_mul;


  ROB_FIFO  ROB_FIFO_inst_2 (
    .clock(clock),
    .reset(reset),
    .io_enq_ready(fifo_2_enq_ready),
    .io_enq_valid(fifo_2_enq_valid),
    .io_enq_bits_excep(fifo_2_enq_excep),
    .io_enq_bits_pc(fifo_2_enq_pc),
    .io_enq_bits_op(fifo_2_enq_op),
    .io_enq_bits_func(fifo_2_enq_func),
    .io_enq_bits_rdVld(fifo_2_enq_rdVld),
    .io_enq_bits_rd(fifo_2_enq_rd),
    .io_enq_bits_preg(fifo_2_enq_prd),
    .io_enq_bits_Opreg(fifo_2_enq_pprd),
    .io_enq_imm(fifo_2_enq_imm),
    .io_enq_bits_prj(fifo_2_enq_prj),
    .io_enq_bits_prk(fifo_2_enq_prk),
    .io_enqIdx(fifo_2_enqIdx),
    .io_enqHigh(fifo_2_enqHigh),
    .io_enq_bits_inst(fifo_2_enq_inst),
    .io_enq_bits_badv(fifo_2_enq_badv),
    // .io_enq_bits_paddr(fifo_2_enq_paddr),
    
    .io_deq_ready(fifo_2_deq_ready),
    .io_deq_valid(fifo_2_deq_valid),
    .io_deq_bits_rd(fifo_2_deq_rd),
    .io_deq_bits_prd(fifo_2_deq_prd),
    .io_deq_bits_pprd(fifo_2_deq_pprd),
    .io_deq_bits_pc(fifo_2_deq_pc),
    .io_deq_bits_excep(fifo_2_deq_excep),
    .io_deq_bits_op(fifo_2_deq_op),
    .io_deq_bits_func(fifo_2_deq_func),
    .io_deq_bits_rdVld(fifo_2_deq_rdVld),
    .io_deq_bits_imm(fifo_2_deq_imm),
    .io_deq_bits_complete(fifo_2_deq_complete),
    .io_deq_bits_nxtCmtEn(fifo_2_deq_nxtCmtEn),
    .hptr(fifo_2_hptr),
    .io_deq_bits_prj(fifo_2_deq_prj),
    .io_deq_bits_prk(fifo_2_deq_prk),
    .io_deq_bits_inst(fifo_2_deq_inst),
    .io_deq_bits_badv(fifo_2_deq_badv),
    // .io_deq_bits_paddr(fifo_2_deq_paddr),

    .io_widx_0(io_widx_0_offset),
    .io_widx_1(io_widx_1_offset),
    .io_widx_2(io_widx_2_offset),
    .io_widx_3(io_widx_3_offset),
    .io_widx_4(io_widx_4_offset),
    .io_widx_5(io_widx_5_offset),

    .io_wen_cmt(fifo_2_wen_cmt),
    .io_wen_0(fifo_2_wen_0),
    .io_wen_1(fifo_2_wen_1),
    .io_wen_2(fifo_2_wen_2),
    .io_wen_3(fifo_2_wen_3),
    .io_wen_4(fifo_2_wen_4),
    .io_wen_5(fifo_2_wen_5),
    .io_wdata_cmt_complete(fifo_2_wdata_cmt_complete),
    .io_wdata_cmt_nxtCmtEn(fifo_2_wdata_cmt_nxtCmtEn),
    .io_wdata_0_complete(io_wdata_0_complete),
    .io_wdata_0_nxtCmtEn(io_wdata_0_nxtCmtEn),
    .io_wdata_1_complete(io_wdata_1_complete),
    .io_wdata_1_nxtCmtEn(io_wdata_1_nxtCmtEn),
    .io_wdata_2_complete(io_wdata_2_complete),
    .io_wdata_2_nxtCmtEn(io_wdata_2_nxtCmtEn),
    .io_wdata_3_complete(io_wdata_3_complete),
    .io_wdata_3_nxtCmtEn(io_wdata_3_nxtCmtEn),
    .io_wdata_4_complete(io_wdata_4_complete),
    .io_wdata_4_nxtCmtEn(io_wdata_4_nxtCmtEn),
    .io_wdata_5_complete(io_wdata_5_complete),
    .io_wdata_5_nxtCmtEn(io_wdata_5_nxtCmtEn),
    .io_wdata_5_excep(io_wdata_5_excep),
    .io_flush(io_flush),
    .eptyn(fifo_2_eptyn),
    .io_wdata_5_badv(io_wdata_5_badv),
    // .io_wdata_5_paddr(io_wdata_5_paddr),
    // .bke_rob_wen_badv(fifo_2_wen_badv),
    .cmt_pass_mul(fifo_2_cmt_pass_mul),
    .cmt_pass_ls(fifo_2_cmt_pass_ls)

    // TODO: 4
    `ifdef DIFFTEST_EN
    ,
    .io_wdata_5_vaddr(io_wdata_5_vaddr)
    `endif
  );

  assign io_enq_ready = allEnqReady;
  assign io_enqIdx_0_offset = enqIdx_0_offset_0 | enqIdx_0_offset_1 | enqIdx_0_offset_2;
  assign io_enqIdx_0_qidx = enqPtr_0;
  assign io_enqIdx_0_high = (enqPtr_0[0] & fifo_0_enqHigh) | (enqPtr_0[1] & fifo_1_enqHigh) | (enqPtr_0[2] & fifo_2_enqHigh);
  
  assign io_enqIdx_1_offset = enqIdx_1_offset_0 | enqIdx_1_offset_1 | enqIdx_1_offset_2;
  assign io_enqIdx_1_qidx = enqPtr_1;
  assign io_enqIdx_1_high = (enqPtr_1[0] & fifo_0_enqHigh) | (enqPtr_1[1] & fifo_1_enqHigh) | (enqPtr_1[2] & fifo_2_enqHigh);

  assign io_enqIdx_2_offset = enqIdx_2_offset_0 | enqIdx_2_offset_1 | enqIdx_2_offset_2;
  assign io_enqIdx_2_qidx = enqPtr_2;
  assign io_enqIdx_2_high = (enqPtr_2[0] & fifo_0_enqHigh) | (enqPtr_2[1] & fifo_1_enqHigh) | (enqPtr_2[2] & fifo_2_enqHigh);

  assign io_deq_0_valid = deq_0_valid_select;
  assign io_deq_0_bits_excep = deq_0_ptr_0_excep | deq_0_ptr_1_excep | deq_0_ptr_2_excep;
  assign io_deq_0_bits_pc = deq_0_ptr_0_pc | deq_0_ptr_1_pc | deq_0_ptr_2_pc;
  assign io_deq_0_bits_op = deq_0_ptr_0_op | deq_0_ptr_1_op | deq_0_ptr_2_op;
  assign io_deq_0_bits_func = deq_0_ptr_0_func | deq_0_ptr_1_func | deq_0_ptr_2_func;
  assign io_deq_0_bits_prd = deq_0_ptr_0_prd | deq_0_ptr_1_prd | deq_0_ptr_2_prd;
  assign io_deq_0_bits_rd = deq_0_ptr_0_rd | deq_0_ptr_1_rd | deq_0_ptr_2_rd;
  assign io_deq_0_bits_pprd = deq_0_ptr_0_pprd | deq_0_ptr_1_pprd | deq_0_ptr_2_pprd;
  assign io_deq_0_bits_rdVld = deqPtr_0[0] & fifo_0_deq_rdVld | deqPtr_0[1] & fifo_1_deq_rdVld | deqPtr_0[2] & fifo_2_deq_rdVld;
  assign io_deq_bits_0_complete = deqPtr_0[0] & fifo_0_deq_complete | deqPtr_0[1] & fifo_1_deq_complete | deqPtr_0[2] & fifo_2_deq_complete;
  assign io_deq_bits_0_nxtCmtEn = deqPtr_0[0] & fifo_0_deq_nxtCmtEn | deqPtr_0[1] & fifo_1_deq_nxtCmtEn | deqPtr_0[2] & fifo_2_deq_nxtCmtEn;
  assign io_eptyn = deqPtr_0[0] & fifo_0_eptyn | deqPtr_0[1] & fifo_1_eptyn | deqPtr_0[2] & fifo_2_eptyn;
  assign io_deq_0_bits_imm = deq_0_ptr_0_imm | deq_0_ptr_1_imm | deq_0_ptr_2_imm;
  assign io_deq_0_bits_prj = deq_0_ptr_0_prj | deq_0_ptr_1_prj | deq_0_ptr_2_prj;
  assign io_deq_0_bits_prk = deq_0_ptr_0_prk | deq_0_ptr_1_prk | deq_0_ptr_2_prk;
  assign io_deq_0_bits_inst = deq_0_ptr_0_inst | deq_0_ptr_1_inst | deq_0_ptr_2_inst;
  assign io_deq_0_bits_badv = deq_0_ptr_0_badv | deq_0_ptr_1_badv | deq_0_ptr_2_badv;
    // assign io_deq_0_bits_paddr = deq_0_ptr_0_paddr | deq_0_ptr_1_paddr | deq_0_ptr_2_paddr;

  assign io_deq_1_valid = deq_1_valid_select;
  assign io_deq_1_bits_excep = deq_1_ptr_0_excep | deq_1_ptr_1_excep | deq_1_ptr_2_excep;
  assign io_deq_1_bits_pc = deq_1_ptr_0_pc | deq_1_ptr_1_pc | deq_1_ptr_2_pc;
  assign io_deq_1_bits_op = deq_1_ptr_0_op |  deq_1_ptr_1_op | deq_1_ptr_2_op;
  assign io_deq_1_bits_func = deq_1_ptr_0_func | deq_1_ptr_1_func | deq_1_ptr_2_func;
  assign io_deq_1_bits_prd = deq_1_ptr_0_prd | deq_1_ptr_1_prd | deq_1_ptr_2_prd;
  assign io_deq_1_bits_imm = deq_1_ptr_0_imm | deq_1_ptr_1_imm | deq_1_ptr_2_imm;
  assign io_deq_1_bits_prj = deq_1_ptr_0_prj | deq_1_ptr_1_prj | deq_1_ptr_2_prj;
  assign io_deq_1_bits_prk = deq_1_ptr_0_prk | deq_1_ptr_1_prk | deq_1_ptr_2_prk;
  assign io_deq_1_bits_inst = deq_1_ptr_0_inst | deq_1_ptr_1_inst | deq_1_ptr_2_inst;
  assign io_deq_1_bits_badv = deq_1_ptr_0_badv | deq_1_ptr_1_badv | deq_1_ptr_2_badv;

  assign io_deq_1_bits_rd = deq_1_ptr_0_rd | deq_1_ptr_1_rd | deq_1_ptr_2_rd;
  assign io_deq_1_bits_pprd = deq_1_ptr_0_pprd | deq_1_ptr_1_pprd | deq_1_ptr_2_pprd;
  assign io_deq_1_bits_rdVld = deqPtr_1[0] & fifo_0_deq_rdVld | deqPtr_1[1] & fifo_1_deq_rdVld | deqPtr_1[2] & fifo_2_deq_rdVld;
  assign io_deq_bits_1_complete = deqPtr_1[0] & fifo_0_deq_complete | deqPtr_1[1] & fifo_1_deq_complete | deqPtr_1[2] & fifo_2_deq_complete;
 

endmodule
