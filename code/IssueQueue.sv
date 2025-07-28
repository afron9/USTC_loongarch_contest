`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/11 11:44:04
// Design Name: 
// Module Name: IssueQueue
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
module IssueQueue(
    input logic clock,
    input logic reset,
    input logic flush,

    // enqueue interface`
    output logic alu_enq_ready,

    // enqueue signals 20
    input logic alu_enq_0_valid,
    input logic [31:0] alu_enq_0_pc,
    input logic [21:0] alu_enq_0_op,
    input logic [`FUNC_WIDTH-1:0] alu_enq_0_func,
    input logic [31:0] alu_enq_0_imm,
    input logic alu_enq_0_rdVld,
    input logic [`Preg_FL_Width-1:0] alu_enq_0_prd,
    input logic alu_enq_0_rjVld,
    input logic alu_enq_0_rjRdy,
    input logic [2:0] alu_enq_0_rjlpv,
    input logic [`Preg_FL_Width-1:0] alu_enq_0_prj,
    input logic alu_enq_0_rkVld,
    input logic alu_enq_0_rkRdy,
    input logic [2:0] alu_enq_0_rklpv,
    input logic [`Preg_FL_Width-1:0] alu_enq_0_prk,
    input logic [13:0] alu_enq_0_robIdx_offset,
    input logic [2:0] alu_enq_0_robIdx_qidx,
    input logic alu_enq_0_robIdx_high,
    // input logic [5:0] alu_enq_0_bdbIdx_offset,
    // input logic [2:0] alu_enq_0_bdbIdx_qidx,

    input logic alu_enq_1_valid,
    input logic [31:0] alu_enq_1_pc,
    input logic [21:0] alu_enq_1_op,
    input logic [`FUNC_WIDTH-1:0] alu_enq_1_func,
    input logic [31:0] alu_enq_1_imm,
    input logic alu_enq_1_rdVld,
    input logic [`Preg_FL_Width-1:0] alu_enq_1_prd,
    input logic alu_enq_1_rjVld,
    input logic alu_enq_1_rjRdy,
    input logic [2:0] alu_enq_1_rjlpv,
    input logic [`Preg_FL_Width-1:0] alu_enq_1_prj,
    input logic alu_enq_1_rkVld,
    input logic alu_enq_1_rkRdy,
    input logic [2:0] alu_enq_1_rklpv,
    input logic [`Preg_FL_Width-1:0] alu_enq_1_prk,
    input logic [13:0] alu_enq_1_robIdx_offset,
    input logic [2:0] alu_enq_1_robIdx_qidx,
    input logic alu_enq_1_robIdx_high,
    // input logic [5:0] alu_enq_1_bdbIdx_offset,
    // input logic [2:0] alu_enq_1_bdbIdx_qidx,

    input logic alu_enq_2_valid,
    input logic [31:0] alu_enq_2_pc,
    input logic [21:0] alu_enq_2_op,
    input logic [`FUNC_WIDTH-1:0] alu_enq_2_func,
    input logic [31:0] alu_enq_2_imm,
    input logic alu_enq_2_rdVld,
    input logic [`Preg_FL_Width-1:0] alu_enq_2_prd,
    input logic alu_enq_2_rjVld,
    input logic alu_enq_2_rjRdy,
    input logic [2:0] alu_enq_2_rjlpv,
    input logic [`Preg_FL_Width-1:0] alu_enq_2_prj,
    input logic alu_enq_2_rkVld,
    input logic alu_enq_2_rkRdy,
    input logic [2:0] alu_enq_2_rklpv,
    input logic [`Preg_FL_Width-1:0] alu_enq_2_prk,
    input logic [13:0] alu_enq_2_robIdx_offset,
    input logic [2:0] alu_enq_2_robIdx_qidx,
    input logic alu_enq_2_robIdx_high,
    // input logic [5:0] alu_enq_2_bdbIdx_offset,
    // input logic [2:0] alu_enq_2_bdbIdx_qidx,  

    // dequeue interface 15
    output logic alu_deq_0_valid,
    output logic [31:0] alu_deq_0_pc,
    output logic [21:0] alu_deq_0_op,
    output logic [`FUNC_WIDTH-1:0] alu_deq_0_func,
    output logic [31:0] alu_deq_0_imm,
    output logic alu_deq_0_rdVld,
    output logic [`Preg_FL_Width-1:0] alu_deq_0_prd,
    output logic [`Preg_FL_Width-1:0] alu_deq_0_prj,
    output logic [`Preg_FL_Width-1:0] alu_deq_0_prk,
    output logic [2:0] alu_deq_0_prjlpv,
    output logic [2:0] alu_deq_0_prklpv,
    output logic [13:0] alu_deq_0_robIdx_offset,
    output logic [2:0] alu_deq_0_robIdx_qidx,
    // output logic [5:0] alu_deq_0_bdbIdx_offset,
    // output logic [2:0] alu_deq_0_bdbIdx_qidx,

    output logic alu_deq_1_valid,
    output logic [31:0] alu_deq_1_pc,
    output logic [21:0] alu_deq_1_op,
    output logic [`FUNC_WIDTH-1:0] alu_deq_1_func,
    output logic [31:0] alu_deq_1_imm,
    output logic alu_deq_1_rdVld,
    output logic [`Preg_FL_Width-1:0] alu_deq_1_prd,
    output logic [`Preg_FL_Width-1:0] alu_deq_1_prj,
    output logic [`Preg_FL_Width-1:0] alu_deq_1_prk,
    output logic [2:0] alu_deq_1_prjlpv,
    output logic [2:0] alu_deq_1_prklpv,
    output logic [13:0] alu_deq_1_robIdx_offset,
    output logic [2:0] alu_deq_1_robIdx_qidx,
    // output logic [5:0] alu_deq_1_bdbIdx_offset,
    // output logic [2:0] alu_deq_1_bdbIdx_qidx,

    output logic alu_deq_2_valid,
    output logic [31:0] alu_deq_2_pc,
    output logic [21:0] alu_deq_2_op,
    output logic [`FUNC_WIDTH-1:0] alu_deq_2_func,
    output logic [31:0] alu_deq_2_imm,
    output logic alu_deq_2_rdVld,
    output logic [`Preg_FL_Width-1:0] alu_deq_2_prd,
    output logic [`Preg_FL_Width-1:0] alu_deq_2_prj,
    output logic [`Preg_FL_Width-1:0] alu_deq_2_prk,
    output logic [2:0] alu_deq_2_prjlpv,
    output logic [2:0] alu_deq_2_prklpv,
    output logic [13:0] alu_deq_2_robIdx_offset,
    output logic [2:0] alu_deq_2_robIdx_qidx,
    // output logic [5:0] alu_deq_2_bdbIdx_offset,
    // output logic [2:0] alu_deq_2_bdbIdx_qidx,

    output logic [`Preg_FL_Width-1:0] wakebus_0_prd,
    output logic [2:0] wakebus_0_lpv,
    output logic [`Preg_FL_Width-1:0] wakebus_1_prd,
    output logic [2:0] wakebus_1_lpv,
    output logic [`Preg_FL_Width-1:0] wakebus_2_prd,
    output logic [2:0] wakebus_2_lpv,
    input logic [`Preg_FL_Width-1:0] wakebus_3_prd,
    input logic [2:0] wakebus_3_lpv,
    input logic [`Preg_FL_Width-1:0] wakebus_4_prd,
    input logic [`Preg_FL_Width-1:0] wakebus_5_prd
    );
    logic [4:0] alu_iq_index_0;
    logic [4:0] alu_iq_index_1;
    logic [4:0] alu_iq_index_2;
    logic iq_enq_valid_0;
    logic iq_enq_valid_1;
    logic iq_enq_valid_2;
    logic iq_0_0_req;
    logic iq_0_1_req;
    logic iq_0_2_req;
    logic iq_0_3_req;
    logic iq_0_4_req;
    logic iq_1_0_req;
    logic iq_1_1_req;
    logic iq_1_2_req;
    logic iq_1_3_req;
    logic iq_1_4_req;
    logic iq_2_0_req;
    logic iq_2_1_req;
    logic iq_2_2_req;
    logic iq_2_3_req;
    logic iq_2_4_req;
    logic recycle_valid_0;
    logic recycle_valid_1;
    logic recycle_valid_2;
    logic [4:0] recycle_index_0;
    logic [4:0] recycle_index_1;
    logic [4:0] recycle_index_2;
    logic [4:0] select_item_idxOH_0;
    logic [4:0] select_item_idxOH_1;
    logic [4:0] select_item_idxOH_2;

    logic iq_0_rjRdy_enable;
    logic iq_0_rkRdy_enable;
    logic iq_1_rjRdy_enable;
    logic iq_1_rkRdy_enable;
    logic iq_2_rjRdy_enable;
    logic iq_2_rkRdy_enable;
    logic [2:0] iq_0_rjlpv_enable;
    logic [2:0] iq_0_rklpv_enable;
    logic [2:0] iq_1_rjlpv_enable;
    logic [2:0] iq_1_rklpv_enable;
    logic [2:0] iq_2_rjlpv_enable;
    logic [2:0] iq_2_rklpv_enable;


    logic iq_0_0_instexi;     //Does the instruction in iq_0_0 exist? 指令是否等待发射
    logic iq_0_0_valid;     //Is the entry iq_0_0 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_0_0_prd;   
    logic [`Preg_FL_Width-1:0] iq_0_0_prj;
    logic [`Preg_FL_Width-1:0] iq_0_0_prk;
    logic [31:0] iq_0_0_pc;
    logic [21:0] iq_0_0_op;
    logic [`FUNC_WIDTH-1:0] iq_0_0_func;
    logic [31:0] iq_0_0_imm;
    logic iq_0_0_rdVld;
    logic [13:0] iq_0_0_robIdx_offset;
    logic [2:0] iq_0_0_robIdx_qidx;
    logic iq_0_0_robIdx_high;
    // logic [5:0] iq_0_0_bdbIdx_offset;
    // logic [2:0] iq_0_0_bdbIdx_qidx;
    logic iq_0_0_rjVld;
    logic iq_0_0_rjRdy;
    logic iq_0_0_rkVld;
    logic iq_0_0_rkRdy;
    logic [2:0] iq_0_0_prjlpv;
    logic [2:0] iq_0_0_prklpv;

    logic iq_0_1_instexi;     //Does the instruction in iq_0_1 exist? 指令是否等待发射
    logic iq_0_1_valid;     //Is the entry iq_0_1 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_0_1_prd;   
    logic [`Preg_FL_Width-1:0] iq_0_1_prj;
    logic [`Preg_FL_Width-1:0] iq_0_1_prk;
    logic [31:0] iq_0_1_pc;
    logic [21:0] iq_0_1_op;
    logic [`FUNC_WIDTH-1:0] iq_0_1_func;
    logic [31:0] iq_0_1_imm;
    logic iq_0_1_rdVld;
    logic [13:0] iq_0_1_robIdx_offset;
    logic [2:0] iq_0_1_robIdx_qidx;
    logic iq_0_1_robIdx_high;
    // logic [5:0] iq_0_1_bdbIdx_offset;
    // logic [2:0] iq_0_1_bdbIdx_qidx;
    logic iq_0_1_rjVld;
    logic iq_0_1_rjRdy;
    logic iq_0_1_rkVld;
    logic iq_0_1_rkRdy;
    logic [2:0] iq_0_1_prjlpv;
    logic [2:0] iq_0_1_prklpv;

    logic iq_0_2_instexi;     //Does the instruction in iq_0_2 exist? 指令是否等待发射
    logic iq_0_2_valid;     //Is the entry iq_0_2 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_0_2_prd;   
    logic [`Preg_FL_Width-1:0] iq_0_2_prj;
    logic [`Preg_FL_Width-1:0] iq_0_2_prk;
    logic [31:0] iq_0_2_pc;
    logic [21:0] iq_0_2_op;
    logic [`FUNC_WIDTH-1:0] iq_0_2_func;
    logic [31:0] iq_0_2_imm;
    logic iq_0_2_rdVld;
    logic [13:0] iq_0_2_robIdx_offset;
    logic [2:0] iq_0_2_robIdx_qidx;
    logic iq_0_2_robIdx_high;
    // logic [5:0] iq_0_2_bdbIdx_offset;
    // logic [2:0] iq_0_2_bdbIdx_qidx;
    logic iq_0_2_rjVld;
    logic iq_0_2_rjRdy;
    logic iq_0_2_rkVld;
    logic iq_0_2_rkRdy;
    logic [2:0] iq_0_2_prjlpv;
    logic [2:0] iq_0_2_prklpv;

    logic iq_0_3_instexi;     //Does the instruction in iq_0_3 exist? 指令是否等待发射
    logic iq_0_3_valid;     //Is the entry iq_0_3 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_0_3_prd;   
    logic [`Preg_FL_Width-1:0] iq_0_3_prj;
    logic [`Preg_FL_Width-1:0] iq_0_3_prk;
    logic [31:0] iq_0_3_pc;
    logic [21:0] iq_0_3_op;
    logic [`FUNC_WIDTH-1:0] iq_0_3_func;
    logic [31:0] iq_0_3_imm;
    logic iq_0_3_rdVld;
    logic [13:0] iq_0_3_robIdx_offset;
    logic [2:0] iq_0_3_robIdx_qidx;
    logic iq_0_3_robIdx_high;
    // logic [5:0] iq_0_3_bdbIdx_offset;
    // logic [2:0] iq_0_3_bdbIdx_qidx;
    logic iq_0_3_rjVld;
    logic iq_0_3_rjRdy;
    logic iq_0_3_rkVld;
    logic iq_0_3_rkRdy;
    logic [2:0] iq_0_3_prjlpv;
    logic [2:0] iq_0_3_prklpv;
    logic [4:0] grant_0;
    logic [4:0] grant_1;
    logic [4:0] grant_2;
  

    logic iq_0_4_instexi;     //Does the instruction in iq_0_4 exist? 指令是否等待发射
    logic iq_0_4_valid;     //Is the entry iq_0_4
    logic [`Preg_FL_Width-1:0] iq_0_4_prd;
    logic [`Preg_FL_Width-1:0] iq_0_4_prj;
    logic [`Preg_FL_Width-1:0] iq_0_4_prk;
    logic [31:0] iq_0_4_pc;
    logic [21:0] iq_0_4_op;
    logic [`FUNC_WIDTH-1:0] iq_0_4_func;
    logic [31:0] iq_0_4_imm;
    logic iq_0_4_rdVld;
    logic [13:0] iq_0_4_robIdx_offset;
    logic [2:0] iq_0_4_robIdx_qidx;
    logic iq_0_4_robIdx_high;
    // logic [5:0] iq_0_4_bdbIdx_offset;
    // logic [2:0] iq_0_4_bdbIdx_qidx;
    logic iq_0_4_rjVld;
    logic iq_0_4_rjRdy;
    logic iq_0_4_rkVld;
    logic iq_0_4_rkRdy;
    logic [2:0] iq_0_4_prjlpv;
    logic [2:0] iq_0_4_prklpv;


    logic iq_1_0_instexi;     //Does the instruction in iq_1_0 exist? 指令是否等待发射
    logic iq_1_0_valid;     //Is the entry iq_1_0 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_1_0_prd;   
    logic [`Preg_FL_Width-1:0] iq_1_0_prj;
    logic [`Preg_FL_Width-1:0] iq_1_0_prk;
    logic [31:0] iq_1_0_pc;
    logic [21:0] iq_1_0_op;
    logic [`FUNC_WIDTH-1:0] iq_1_0_func;
    logic [31:0] iq_1_0_imm;
    logic iq_1_0_rdVld;
    logic [13:0] iq_1_0_robIdx_offset;
    logic [2:0] iq_1_0_robIdx_qidx;
    logic iq_1_0_robIdx_high;
    // logic [5:0] iq_1_0_bdbIdx_offset;
    // logic [2:0] iq_1_0_bdbIdx_qidx;
    logic iq_1_0_rjVld;
    logic iq_1_0_rjRdy;
    logic iq_1_0_rkVld;
    logic iq_1_0_rkRdy;
    logic [2:0] iq_1_0_prjlpv;
    logic [2:0] iq_1_0_prklpv;


    logic iq_1_1_instexi;     //Does the instruction in iq_1_1 exist? 指令是否等待发射
    logic iq_1_1_valid;     //Is the entry iq_1_1 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_1_1_prd;   
    logic [`Preg_FL_Width-1:0] iq_1_1_prj;
    logic [`Preg_FL_Width-1:0] iq_1_1_prk;
    logic [31:0] iq_1_1_pc;
    logic [21:0] iq_1_1_op;
    logic [`FUNC_WIDTH-1:0] iq_1_1_func;
    logic [31:0] iq_1_1_imm;
    logic iq_1_1_rdVld;
    logic [13:0] iq_1_1_robIdx_offset;
    logic [2:0] iq_1_1_robIdx_qidx;
    logic iq_1_1_robIdx_high;
    // logic [5:0] iq_1_1_bdbIdx_offset;
    // logic [2:0] iq_1_1_bdbIdx_qidx;
    logic iq_1_1_rjVld;
    logic iq_1_1_rjRdy;
    logic iq_1_1_rkVld;
    logic iq_1_1_rkRdy;
    logic [2:0] iq_1_1_prjlpv;
    logic [2:0] iq_1_1_prklpv;

    logic iq_1_2_instexi;     //Does the instruction in iq_1_2 exist? 指令是否等待发射
    logic iq_1_2_valid;     //Is the entry iq_1_2 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_1_2_prd;   
    logic [`Preg_FL_Width-1:0] iq_1_2_prj;
    logic [`Preg_FL_Width-1:0] iq_1_2_prk;
    logic [31:0] iq_1_2_pc;
    logic [21:0] iq_1_2_op;
    logic [`FUNC_WIDTH-1:0] iq_1_2_func;
    logic [31:0] iq_1_2_imm;
    logic iq_1_2_rdVld;
    logic [13:0] iq_1_2_robIdx_offset;
    logic [2:0] iq_1_2_robIdx_qidx;
    logic iq_1_2_robIdx_high;
    // logic [5:0] iq_1_2_bdbIdx_offset;
    // logic [2:0] iq_1_2_bdbIdx_qidx;
    logic iq_1_2_rjVld;
    logic iq_1_2_rjRdy;
    logic iq_1_2_rkVld;
    logic iq_1_2_rkRdy;
    logic [2:0] iq_1_2_prjlpv;
    logic [2:0] iq_1_2_prklpv;

    logic iq_1_3_instexi;     //Does the instruction in iq_1_3 exist? 指令是否等待发射
    logic iq_1_3_valid;     //Is the entry iq_1_3 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_1_3_prd;   
    logic [`Preg_FL_Width-1:0] iq_1_3_prj;
    logic [`Preg_FL_Width-1:0] iq_1_3_prk;
    logic [31:0] iq_1_3_pc;
    logic [21:0] iq_1_3_op;
    logic [`FUNC_WIDTH-1:0] iq_1_3_func;
    logic [31:0] iq_1_3_imm;
    logic iq_1_3_rdVld;
    logic [13:0] iq_1_3_robIdx_offset;
    logic [2:0] iq_1_3_robIdx_qidx;
    logic iq_1_3_robIdx_high;
    // logic [5:0] iq_1_3_bdbIdx_offset;
    // logic [2:0] iq_1_3_bdbIdx_qidx;
    logic iq_1_3_rjVld;
    logic iq_1_3_rjRdy;
    logic iq_1_3_rkVld;
    logic iq_1_3_rkRdy;
    logic [2:0] iq_1_3_prjlpv;
    logic [2:0] iq_1_3_prklpv;  



   

    logic iq_1_4_instexi;     //Does the instruction in iq_1_4 exist? 指令是否等待发射
    logic iq_1_4_valid;     //Is the entry iq_1_4 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_1_4_prd;   
    logic [`Preg_FL_Width-1:0] iq_1_4_prj;
    logic [`Preg_FL_Width-1:0] iq_1_4_prk;
    logic [31:0] iq_1_4_pc;
    logic [21:0] iq_1_4_op;
    logic [`FUNC_WIDTH-1:0] iq_1_4_func;
    logic [31:0] iq_1_4_imm;
    logic iq_1_4_rdVld;
    logic [13:0] iq_1_4_robIdx_offset;
    logic [2:0] iq_1_4_robIdx_qidx;
    logic iq_1_4_robIdx_high;
    // logic [5:0] iq_1_4_bdbIdx_offset;
    // logic [2:0] iq_1_4_bdbIdx_qidx;
    logic iq_1_4_rjVld;
    logic iq_1_4_rjRdy;
    logic iq_1_4_rkVld;
    logic iq_1_4_rkRdy;
    logic [2:0] iq_1_4_prjlpv;
    logic [2:0] iq_1_4_prklpv;

    logic iq_2_0_instexi;     //Does the instruction in iq_2_0 exist? 指令是否等待发射
    logic iq_2_0_valid;     //Is the entry iq_2_0 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_2_0_prd;   
    logic [`Preg_FL_Width-1:0] iq_2_0_prj;
    logic [`Preg_FL_Width-1:0] iq_2_0_prk;
    logic [31:0] iq_2_0_pc;
    logic [21:0] iq_2_0_op;
    logic [`FUNC_WIDTH-1:0] iq_2_0_func;
    logic [31:0] iq_2_0_imm;
    logic iq_2_0_rdVld;
    logic [13:0] iq_2_0_robIdx_offset;
    logic [2:0] iq_2_0_robIdx_qidx;
    logic iq_2_0_robIdx_high;
    // logic [5:0] iq_2_0_bdbIdx_offset;
    // logic [2:0] iq_2_0_bdbIdx_qidx;
    logic iq_2_0_rjVld;
    logic iq_2_0_rjRdy;
    logic iq_2_0_rkVld;
    logic iq_2_0_rkRdy;
    logic [2:0] iq_2_0_prjlpv;
    logic [2:0] iq_2_0_prklpv;

    logic iq_2_1_instexi;     //Does the instruction in iq_2_1 exist? 指令是否等待发射
    logic iq_2_1_valid;     //Is the entry iq_2_1 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_2_1_prd;   
    logic [`Preg_FL_Width-1:0] iq_2_1_prj;
    logic [`Preg_FL_Width-1:0] iq_2_1_prk;
    logic [31:0] iq_2_1_pc;
    logic [21:0] iq_2_1_op;
    logic [`FUNC_WIDTH-1:0] iq_2_1_func;
    logic [31:0] iq_2_1_imm;
    logic iq_2_1_rdVld;
    logic [13:0] iq_2_1_robIdx_offset;
    logic [2:0] iq_2_1_robIdx_qidx;
    logic iq_2_1_robIdx_high;
    // logic [5:0] iq_2_1_bdbIdx_offset;
    // logic [2:0] iq_2_1_bdbIdx_qidx;
    logic iq_2_1_rjVld;
    logic iq_2_1_rjRdy;
    logic iq_2_1_rkVld;
    logic iq_2_1_rkRdy;
    logic [2:0] iq_2_1_prjlpv;  
    logic [2:0] iq_2_1_prklpv;

    logic iq_2_2_instexi;     //Does the instruction in iq_2_2 exist? 指令是否等待发射
    logic iq_2_2_valid;     //Is the entry iq_2_2 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_2_2_prd;   
    logic [`Preg_FL_Width-1:0] iq_2_2_prj;
    logic [`Preg_FL_Width-1:0] iq_2_2_prk;
    logic [31:0] iq_2_2_pc;
    logic [21:0] iq_2_2_op;
    logic [`FUNC_WIDTH-1:0] iq_2_2_func;
    logic [31:0] iq_2_2_imm;
    logic iq_2_2_rdVld;
    logic [13:0] iq_2_2_robIdx_offset;
    logic [2:0] iq_2_2_robIdx_qidx;
    logic iq_2_2_robIdx_high;
    // logic [5:0] iq_2_2_bdbIdx_offset;
    // logic [2:0] iq_2_2_bdbIdx_qidx;
    logic iq_2_2_rjVld;
    logic iq_2_2_rjRdy;
    logic iq_2_2_rkVld;
    logic iq_2_2_rkRdy;
    logic [2:0] iq_2_2_prjlpv;
    logic [2:0] iq_2_2_prklpv;


    logic iq_2_3_instexi;     //Does the instruction in iq_2_3 exist? 指令是否等待发射
    logic iq_2_3_valid;     //Is the entry iq_2_3 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_2_3_prd;   
    logic [`Preg_FL_Width-1:0] iq_2_3_prj;
    logic [`Preg_FL_Width-1:0] iq_2_3_prk;
    logic [31:0] iq_2_3_pc;
    logic [21:0] iq_2_3_op;
    logic [`FUNC_WIDTH-1:0] iq_2_3_func;
    logic [31:0] iq_2_3_imm;
    logic iq_2_3_rdVld;
    logic [13:0] iq_2_3_robIdx_offset;
    logic [2:0] iq_2_3_robIdx_qidx;
    logic iq_2_3_robIdx_high;
    // logic [5:0] iq_2_3_bdbIdx_offset;
    // logic [2:0] iq_2_3_bdbIdx_qidx;
    logic iq_2_3_rjVld;
    logic iq_2_3_rjRdy;
    logic iq_2_3_rkVld;
    logic iq_2_3_rkRdy;
    logic [2:0] iq_2_3_prjlpv;
    logic [2:0] iq_2_3_prklpv;

    logic iq_2_4_instexi;     //Does the instruction in iq_2_4 exist? 指令是否等待发射
    logic iq_2_4_valid;     //Is the entry iq_2_4 valid?      指令是否有效
    logic [`Preg_FL_Width-1:0] iq_2_4_prd;   
    logic [`Preg_FL_Width-1:0] iq_2_4_prj;
    logic [`Preg_FL_Width-1:0] iq_2_4_prk;
    logic [31:0] iq_2_4_pc;
    logic [21:0] iq_2_4_op;
    logic [`FUNC_WIDTH-1:0] iq_2_4_func;
    logic [31:0] iq_2_4_imm;
    logic iq_2_4_rdVld;
    logic [13:0] iq_2_4_robIdx_offset;
    logic [2:0] iq_2_4_robIdx_qidx;
    logic iq_2_4_robIdx_high;
    // logic [5:0] iq_2_4_bdbIdx_offset;
    // logic [2:0] iq_2_4_bdbIdx_qidx;
    logic iq_2_4_rjVld;
    logic iq_2_4_rjRdy;
    logic iq_2_4_rkVld;
    logic iq_2_4_rkRdy;
    logic [2:0] iq_2_4_prjlpv;
    logic [2:0] iq_2_4_prklpv;


    assign iq_0_rjRdy_enable = alu_enq_0_rjRdy |
                                 wakebus_0_prd == alu_enq_0_prj |
                                  wakebus_1_prd == alu_enq_0_prj |
                                  wakebus_2_prd == alu_enq_0_prj |
                                  wakebus_3_prd == alu_enq_0_prj |
                                  wakebus_4_prd == alu_enq_0_prj |
                                  wakebus_5_prd == alu_enq_0_prj;
    assign iq_0_rkRdy_enable = alu_enq_0_rkRdy |
                                 wakebus_0_prd == alu_enq_0_prk |
                                  wakebus_1_prd == alu_enq_0_prk |
                                  wakebus_2_prd == alu_enq_0_prk |
                                  wakebus_3_prd == alu_enq_0_prk |
                                  wakebus_4_prd == alu_enq_0_prk |
                                  wakebus_5_prd == alu_enq_0_prk;

    assign iq_1_rjRdy_enable = alu_enq_1_rjRdy |
                                 wakebus_0_prd == alu_enq_1_prj |
                                  wakebus_1_prd == alu_enq_1_prj |
                                  wakebus_2_prd == alu_enq_1_prj |
                                  wakebus_3_prd == alu_enq_1_prj |
                                  wakebus_4_prd == alu_enq_1_prj |
                                  wakebus_5_prd == alu_enq_1_prj;
    assign iq_1_rkRdy_enable = alu_enq_1_rkRdy |
                                 wakebus_0_prd == alu_enq_1_prk |
                                  wakebus_1_prd == alu_enq_1_prk |
                                  wakebus_2_prd == alu_enq_1_prk |
                                  wakebus_3_prd == alu_enq_1_prk |
                                  wakebus_4_prd == alu_enq_1_prk |
                                  wakebus_5_prd == alu_enq_1_prk;
    assign iq_2_rjRdy_enable = alu_enq_2_rjRdy |
                                 wakebus_0_prd == alu_enq_2_prj |
                                  wakebus_1_prd == alu_enq_2_prj |
                                  wakebus_2_prd == alu_enq_2_prj |
                                  wakebus_3_prd == alu_enq_2_prj |
                                  wakebus_4_prd == alu_enq_2_prj |
                                  wakebus_5_prd == alu_enq_2_prj;
    assign iq_2_rkRdy_enable = alu_enq_2_rkRdy |
                                 wakebus_0_prd == alu_enq_2_prk |
                                  wakebus_1_prd == alu_enq_2_prk |
                                  wakebus_2_prd == alu_enq_2_prk |
                                  wakebus_3_prd == alu_enq_2_prk |
                                  wakebus_4_prd == alu_enq_2_prk |
                                  wakebus_5_prd == alu_enq_2_prk;

                                  
    assign iq_0_rjlpv_enable = {alu_enq_0_rjlpv[1:0],1'h0} | 
                                 {2'h0,wakebus_0_prd == alu_enq_0_prj} |
                                 {2'h0,wakebus_1_prd == alu_enq_0_prj} |
                                 {2'h0,wakebus_2_prd == alu_enq_0_prj} |
                                 {2'h0,wakebus_3_prd == alu_enq_0_prj};
    assign iq_0_rklpv_enable = {alu_enq_0_rklpv[1:0],1'h0} | 
                                 {2'h0,wakebus_0_prd == alu_enq_0_prk} |
                                 {2'h0,wakebus_1_prd == alu_enq_0_prk} |
                                 {2'h0,wakebus_2_prd == alu_enq_0_prk} |
                                 {2'h0,wakebus_3_prd == alu_enq_0_prk};
    assign iq_1_rjlpv_enable = {alu_enq_1_rjlpv[1:0],1'h0} | 
                                 {2'h0,wakebus_0_prd == alu_enq_1_prj} |
                                 {2'h0,wakebus_1_prd == alu_enq_1_prj} |
                                 {2'h0,wakebus_2_prd == alu_enq_1_prj} |
                                 {2'h0,wakebus_3_prd == alu_enq_1_prj};
    assign iq_1_rklpv_enable = {alu_enq_1_rklpv[1:0],1'h0} | 
                                 {2'h0,wakebus_0_prd == alu_enq_1_prk} |
                                 {2'h0,wakebus_1_prd == alu_enq_1_prk} |
                                 {2'h0,wakebus_2_prd == alu_enq_1_prk} |
                                 {2'h0,wakebus_3_prd == alu_enq_1_prk};

    assign iq_2_rjlpv_enable = {alu_enq_2_rjlpv[1:0],1'h0} | 
                                 {2'h0,wakebus_0_prd == alu_enq_2_prj} |
                                 {2'h0,wakebus_1_prd == alu_enq_2_prj} |
                                 {2'h0,wakebus_2_prd == alu_enq_2_prj} |
                                 {2'h0,wakebus_3_prd == alu_enq_2_prj};
    assign iq_2_rklpv_enable = {alu_enq_2_rklpv[1:0],1'h0} | 
                                 {2'h0,wakebus_0_prd == alu_enq_2_prk} |
                                 {2'h0,wakebus_1_prd == alu_enq_2_prk} |
                                 {2'h0,wakebus_2_prd == alu_enq_2_prk} |
                                 {2'h0,wakebus_3_prd == alu_enq_2_prk};
                            
    assign iq_enq_valid_0 = alu_enq_ready & alu_enq_0_valid;
    assign iq_enq_valid_1 = alu_enq_ready & alu_enq_1_valid;
    assign iq_enq_valid_2 = alu_enq_ready & alu_enq_2_valid;



    always @ (posedge clock)  begin
      if(reset) begin
        iq_0_0_prd <= `Preg_FL_Width'b0;
        iq_0_0_prj <= `Preg_FL_Width'b0;
        iq_0_0_prk <= `Preg_FL_Width'b0;
        iq_0_0_pc <= 32'b0;
        iq_0_0_op <= 22'b0;
        iq_0_0_func <= `FUNC_WIDTH'b0;
        iq_0_0_imm <= 32'b0;
        iq_0_0_rdVld <= 1'b0;
        iq_0_0_robIdx_offset <= 14'b0;
        iq_0_0_robIdx_qidx <= 3'b0;
        iq_0_0_robIdx_high <= 1'b0;
        // iq_0_0_bdbIdx_offset <= 6'b0;
        // iq_0_0_bdbIdx_qidx <= 3'b0;
        iq_0_0_rjVld <= 1'b0;
        iq_0_0_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[0])   begin
        iq_0_0_prd <= alu_enq_0_prd;
        iq_0_0_prj <= alu_enq_0_prj;
        iq_0_0_prk <= alu_enq_0_prk;
        iq_0_0_pc <= alu_enq_0_pc;
        iq_0_0_op <= alu_enq_0_op;
        iq_0_0_func <= alu_enq_0_func;
        iq_0_0_imm <= alu_enq_0_imm;
        iq_0_0_rdVld <= alu_enq_0_rdVld;
        iq_0_0_robIdx_offset <= alu_enq_0_robIdx_offset;
        iq_0_0_robIdx_qidx <= alu_enq_0_robIdx_qidx;
        iq_0_0_robIdx_high <= alu_enq_0_robIdx_high;
        // iq_0_0_bdbIdx_offset <= alu_enq_0_bdbIdx_offset;
        // iq_0_0_bdbIdx_qidx <= alu_enq_0_bdbIdx_qidx;
        iq_0_0_rjVld <= alu_enq_0_rjVld;
        iq_0_0_rkVld <= alu_enq_0_rkVld;
      end
    end
    always @ (posedge clock) begin
      if(reset) begin
        iq_0_0_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_0_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[0]) begin
        iq_0_0_prjlpv <= iq_0_rjlpv_enable;
      end
      else if(select_item_idxOH_0[0]) begin
        iq_0_0_prjlpv <= 3'b0;
      end
      else if(|iq_0_0_prjlpv)   begin
        iq_0_0_prjlpv <= {iq_0_0_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_0_prj) begin
          iq_0_0_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_0_prj) begin
          iq_0_0_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_0_prj) begin
          iq_0_0_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_0_prj) begin
          iq_0_0_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_0_0_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_0_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[0]) begin
        iq_0_0_prklpv <= iq_0_rklpv_enable;
      end
      else if(select_item_idxOH_0[0]) begin
        iq_0_0_prklpv <= 3'b0;
      end
      else if(|iq_0_0_prklpv)   begin
        iq_0_0_prklpv <= {iq_0_0_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_0_prk) begin
          iq_0_0_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_0_prk) begin
          iq_0_0_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_0_prk) begin
          iq_0_0_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_0_prk) begin
          iq_0_0_prklpv <= wakebus_3_lpv;
      end
    end
    
    always @(posedge clock) begin
      if(reset) begin
        iq_0_0_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_0_0_valid <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[0]) begin
        iq_0_0_valid <= 1'b1;
      end
      else if(recycle_valid_0  & recycle_index_0[0]) begin
        iq_0_0_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_0_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_0_0_instexi <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[0]) begin
        iq_0_0_instexi <= 1'b1;
      end
      else if(select_item_idxOH_0[0]) begin
        iq_0_0_instexi <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_0_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_0_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[0]) begin
        iq_0_0_rjRdy <= iq_0_rjRdy_enable;
      end
      else if(select_item_idxOH_0[0]) begin
        iq_0_0_rjRdy <= 1'b0;
      end
      else begin
        iq_0_0_rjRdy <= iq_0_0_instexi & (wakebus_0_prd == iq_0_0_prj |
                        wakebus_1_prd == iq_0_0_prj |
                        wakebus_2_prd == iq_0_0_prj |
                        wakebus_3_prd == iq_0_0_prj |
                        wakebus_4_prd == iq_0_0_prj |
                        wakebus_5_prd == iq_0_0_prj | iq_0_0_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_0_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_0_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[0]) begin
        iq_0_0_rkRdy <= iq_0_rkRdy_enable;
      end
      else if(select_item_idxOH_0[0]) begin
        iq_0_0_rkRdy <= 1'b0;
      end
      else begin
        iq_0_0_rkRdy <= iq_0_0_instexi & (wakebus_0_prd == iq_0_0_prk |
                        wakebus_1_prd == iq_0_0_prk |
                        wakebus_2_prd == iq_0_0_prk |
                        wakebus_3_prd == iq_0_0_prk |
                        wakebus_4_prd == iq_0_0_prk |
                        wakebus_5_prd == iq_0_0_prk | iq_0_0_rkRdy);
      end
    end



    always @ (posedge clock)  begin
      if(reset) begin
        iq_0_1_prd <= `Preg_FL_Width'b0;
        iq_0_1_prj <= `Preg_FL_Width'b0;
        iq_0_1_prk <= `Preg_FL_Width'b0;
        iq_0_1_pc <= 32'b0;
        iq_0_1_op <= 22'b0;
        iq_0_1_func <= `FUNC_WIDTH'b0;
        iq_0_1_imm <= 32'b0;
        iq_0_1_rdVld <= 1'b0;
        iq_0_1_robIdx_offset <= 14'b0;
        iq_0_1_robIdx_qidx <= 3'b0;
        iq_0_1_robIdx_high <= 1'b0;
        // iq_0_1_bdbIdx_offset <= 6'b0;
        // iq_0_1_bdbIdx_qidx <= 3'b0;
        iq_0_1_rjVld <= 1'b0;
        iq_0_1_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[1])   begin
        iq_0_1_prd <= alu_enq_0_prd;
        iq_0_1_prj <= alu_enq_0_prj;
        iq_0_1_prk <= alu_enq_0_prk;
        iq_0_1_pc <= alu_enq_0_pc;
        iq_0_1_op <= alu_enq_0_op;
        iq_0_1_func <= alu_enq_0_func;
        iq_0_1_imm <= alu_enq_0_imm;
        iq_0_1_rdVld <= alu_enq_0_rdVld;
        // iq_0_1_bdbIdx_offset <= alu_enq_0_bdbIdx_offset;
        // iq_0_1_bdbIdx_qidx <= alu_enq_0_bdbIdx_qidx;
        iq_0_1_robIdx_offset <= alu_enq_0_robIdx_offset;
        iq_0_1_robIdx_qidx <= alu_enq_0_robIdx_qidx;
        iq_0_1_robIdx_high <= alu_enq_0_robIdx_high;
        iq_0_1_rjVld <= alu_enq_0_rjVld;
        iq_0_1_rkVld <= alu_enq_0_rkVld;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_1_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_1_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[1]) begin
        iq_0_1_prjlpv <= iq_0_rjlpv_enable;
      end
      else if(select_item_idxOH_0[1]) begin
        iq_0_1_prjlpv <= 3'b0;
      end
      else if(|iq_0_1_prjlpv)   begin
        iq_0_1_prjlpv <= {iq_0_1_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_1_prj) begin
          iq_0_1_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_1_prj) begin
          iq_0_1_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_1_prj) begin
          iq_0_1_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_1_prj) begin
          iq_0_1_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_0_1_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_1_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[1]) begin
        iq_0_1_prklpv <= iq_0_rklpv_enable;
      end
      else if(select_item_idxOH_0[1]) begin
        iq_0_1_prklpv <= 3'b0;
      end
      else if(|iq_0_1_prklpv)   begin
        iq_0_1_prklpv <= {iq_0_1_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_1_prk) begin
          iq_0_1_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_1_prk) begin
          iq_0_1_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_1_prk) begin
          iq_0_1_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_1_prk) begin
          iq_0_1_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_1_valid <= 1'b0;
      end
      else if(flush) begin
        iq_0_1_valid <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[1]) begin
        iq_0_1_valid <= 1'b1;
      end
      else if(recycle_valid_0 & recycle_index_0[1]) begin
        iq_0_1_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_1_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_0_1_instexi <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[1]) begin
        iq_0_1_instexi <= 1'b1;
      end
      else if(select_item_idxOH_0[1]) begin
        iq_0_1_instexi <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_1_rjRdy <= 1'b0;
      end
      else if(reset) begin
        iq_0_1_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[1]) begin
        iq_0_1_rjRdy <= iq_0_rjRdy_enable;
      end
      else if(select_item_idxOH_0[1]) begin
        iq_0_1_rjRdy <= 1'b0;
      end
      else begin
        iq_0_1_rjRdy <= iq_0_1_instexi & (wakebus_0_prd == iq_0_1_prj |
                        wakebus_1_prd == iq_0_1_prj |
                        wakebus_2_prd == iq_0_1_prj |
                        wakebus_3_prd == iq_0_1_prj |
                        wakebus_4_prd == iq_0_1_prj |
                        wakebus_5_prd == iq_0_1_prj | iq_0_1_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_1_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_1_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[1]) begin
        iq_0_1_rkRdy <= iq_0_rkRdy_enable;
      end
      else if(select_item_idxOH_0[1]) begin
        iq_0_1_rkRdy <= 1'b0;
      end
      else begin
        iq_0_1_rkRdy <= iq_0_1_instexi & (wakebus_0_prd == iq_0_1_prk |
                        wakebus_1_prd == iq_0_1_prk |
                        wakebus_2_prd == iq_0_1_prk |
                        wakebus_3_prd == iq_0_1_prk |
                        wakebus_4_prd == iq_0_1_prk |
                        wakebus_5_prd == iq_0_1_prk | iq_0_1_rkRdy);
      end
    end



    always @ (posedge clock)  begin
      if(reset)   begin
        iq_0_2_prd <= `Preg_FL_Width'b0;
        iq_0_2_prj <= `Preg_FL_Width'b0;
        iq_0_2_prk <= `Preg_FL_Width'b0;
        iq_0_2_pc <= 32'b0;
        iq_0_2_op <= 22'b0;
        iq_0_2_func <= `FUNC_WIDTH'b0;
        iq_0_2_imm <= 32'b0;
        iq_0_2_rdVld <= 1'b0;
        iq_0_2_robIdx_offset <= 14'b0;
        iq_0_2_robIdx_qidx <= 3'b0;
        iq_0_2_robIdx_high <= 1'b0;
        // iq_0_2_bdbIdx_offset <= 6'b0;
        // iq_0_2_bdbIdx_qidx <= 3'b0;
        iq_0_2_rjVld <= 1'b0;
        iq_0_2_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[2])   begin
        iq_0_2_prd <= alu_enq_0_prd;
        iq_0_2_prj <= alu_enq_0_prj;
        iq_0_2_prk <= alu_enq_0_prk;
        iq_0_2_pc <= alu_enq_0_pc;
        iq_0_2_op <= alu_enq_0_op;
        iq_0_2_func <= alu_enq_0_func;
        iq_0_2_imm <= alu_enq_0_imm;
        iq_0_2_rdVld <= alu_enq_0_rdVld;
        iq_0_2_robIdx_offset <= alu_enq_0_robIdx_offset;
        iq_0_2_robIdx_qidx <= alu_enq_0_robIdx_qidx;
        iq_0_2_robIdx_high <= alu_enq_0_robIdx_high;
        // iq_0_2_bdbIdx_offset <= alu_enq_0_bdbIdx_offset;
        // iq_0_2_bdbIdx_qidx <= alu_enq_0_bdbIdx_qidx;
        iq_0_2_rjVld <= alu_enq_0_rjVld;
        iq_0_2_rkVld <= alu_enq_0_rkVld;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_2_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_2_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[2]) begin
        iq_0_2_prjlpv <= iq_0_rjlpv_enable;
      end
      else if(select_item_idxOH_0[2]) begin
        iq_0_2_prjlpv <= 3'b0;
      end
      else if(|iq_0_2_prjlpv)   begin
        iq_0_2_prjlpv <= {iq_0_2_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_2_prj) begin
          iq_0_2_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_2_prj) begin
          iq_0_2_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_2_prj) begin
          iq_0_2_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_2_prj) begin
          iq_0_2_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_0_2_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_2_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[2]) begin
        iq_0_2_prklpv <= iq_0_rklpv_enable;
      end
      else if(select_item_idxOH_0[2]) begin
        iq_0_2_prklpv <= 3'b0;
      end
      else if(|iq_0_2_prklpv)   begin
        iq_0_2_prklpv <= {iq_0_2_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_2_prk) begin
          iq_0_2_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_2_prk) begin
          iq_0_2_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_2_prk) begin
          iq_0_2_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_2_prk) begin
          iq_0_2_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_2_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_2_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[2]) begin
        iq_0_2_rjRdy <= iq_0_rjRdy_enable;
      end
      else if(select_item_idxOH_0[2]) begin
        iq_0_2_rjRdy <= 1'b0;
      end
      else begin
        iq_0_2_rjRdy <= iq_0_2_instexi & (wakebus_0_prd == iq_0_2_prj |
                        wakebus_1_prd == iq_0_2_prj |
                        wakebus_2_prd == iq_0_2_prj |
                        wakebus_3_prd == iq_0_2_prj |
                        wakebus_4_prd == iq_0_2_prj |
                        wakebus_5_prd == iq_0_2_prj | iq_0_2_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_2_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_2_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[2]) begin
        iq_0_2_rkRdy <= iq_0_rkRdy_enable;
      end
      else if(select_item_idxOH_0[2]) begin
        iq_0_2_rkRdy <= 1'b0;
      end
      else begin
        iq_0_2_rkRdy <= iq_0_2_instexi & (wakebus_0_prd == iq_0_2_prk |
                        wakebus_1_prd == iq_0_2_prk |
                        wakebus_2_prd == iq_0_2_prk |
                        wakebus_3_prd == iq_0_2_prk |
                        wakebus_4_prd == iq_0_2_prk |
                        wakebus_5_prd == iq_0_2_prk | iq_0_2_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_2_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_0_2_valid <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[2]) begin
        iq_0_2_valid <= 1'b1;
      end
      else if(recycle_valid_0 & recycle_index_0[2]) begin
        iq_0_2_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_2_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_0_2_instexi <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[2]) begin
        iq_0_2_instexi <= 1'b1;
      end
      else if(select_item_idxOH_0[2]) begin
        iq_0_2_instexi <= 1'b0;
      end
    end



    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_3_prd <= `Preg_FL_Width'b0;
        iq_0_3_prj <= `Preg_FL_Width'b0;
        iq_0_3_prk <= `Preg_FL_Width'b0;
        iq_0_3_pc <= 32'b0;
        iq_0_3_op <= 22'b0;
        iq_0_3_func <= `FUNC_WIDTH'b0;
        iq_0_3_imm <= 32'b0;
        iq_0_3_rdVld <= 1'b0;
        iq_0_3_robIdx_offset <= 14'b0;
        iq_0_3_robIdx_qidx <= 3'b0;
        iq_0_3_robIdx_high <= 1'b0;
        // iq_0_3_bdbIdx_offset <= 6'b0;
        // iq_0_3_bdbIdx_qidx <= 3'b0;
        iq_0_3_rjVld <= 1'b0;
        iq_0_3_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[3])   begin
        iq_0_3_prd <= alu_enq_0_prd;
        iq_0_3_prj <= alu_enq_0_prj;
        iq_0_3_prk <= alu_enq_0_prk;
        iq_0_3_pc <= alu_enq_0_pc;
        iq_0_3_op <= alu_enq_0_op;
        iq_0_3_func <= alu_enq_0_func;
        iq_0_3_imm <= alu_enq_0_imm;
        iq_0_3_rdVld <= alu_enq_0_rdVld;
        iq_0_3_robIdx_offset <= alu_enq_0_robIdx_offset;
        iq_0_3_robIdx_qidx <= alu_enq_0_robIdx_qidx;
        iq_0_3_robIdx_high <= alu_enq_0_robIdx_high;
        // iq_0_3_bdbIdx_offset <= alu_enq_0_bdbIdx_offset;
        // iq_0_3_bdbIdx_qidx <= alu_enq_0_bdbIdx_qidx;
        iq_0_3_rjVld <= alu_enq_0_rjVld;
        iq_0_3_rkVld <= alu_enq_0_rkVld;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_3_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_3_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[3]) begin
        iq_0_3_prjlpv <= iq_0_rjlpv_enable;
      end
      else if(select_item_idxOH_0[3]) begin
        iq_0_3_prjlpv <= 3'b0;
      end
      else if(|iq_0_3_prjlpv)   begin
        iq_0_3_prjlpv <= {iq_0_3_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_3_prj) begin
          iq_0_3_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_3_prj) begin
          iq_0_3_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_3_prj) begin
          iq_0_3_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_3_prj) begin
          iq_0_3_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_0_3_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_3_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[3]) begin
        iq_0_3_prklpv <= iq_0_rklpv_enable;
      end
      else if(select_item_idxOH_0[3]) begin
        iq_0_3_prklpv <= 3'b0;
      end
      else if(|iq_0_3_prklpv)   begin
        iq_0_3_prklpv <= {iq_0_3_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_3_prk) begin
          iq_0_3_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_3_prk) begin
          iq_0_3_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_3_prk) begin
          iq_0_3_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_3_prk) begin
          iq_0_3_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_3_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_3_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[3]) begin
        iq_0_3_rjRdy <= iq_0_rjRdy_enable;
      end
      else if(select_item_idxOH_0[3]) begin
        iq_0_3_rjRdy <= 1'b0;
      end
      else begin
        iq_0_3_rjRdy <= iq_0_3_instexi & (wakebus_0_prd == iq_0_3_prj |
                        wakebus_1_prd == iq_0_3_prj |
                        wakebus_2_prd == iq_0_3_prj |
                        wakebus_3_prd == iq_0_3_prj |
                        wakebus_4_prd == iq_0_3_prj |
                        wakebus_5_prd == iq_0_3_prj | iq_0_3_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_3_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_3_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[3]) begin
        iq_0_3_rkRdy <= iq_0_rkRdy_enable;
      end
      else if(select_item_idxOH_0[3]) begin
        iq_0_3_rkRdy <= 1'b0;
      end
      else begin
        iq_0_3_rkRdy <= iq_0_3_instexi & (wakebus_0_prd == iq_0_3_prk |
                        wakebus_1_prd == iq_0_3_prk |
                        wakebus_2_prd == iq_0_3_prk |
                        wakebus_3_prd == iq_0_3_prk |
                        wakebus_4_prd == iq_0_3_prk |
                        wakebus_5_prd == iq_0_3_prk | iq_0_3_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_3_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_0_3_valid <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[3]) begin
        iq_0_3_valid <= 1'b1;
      end
      else if(recycle_valid_0 & recycle_index_0[3]) begin
        iq_0_3_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_3_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_0_3_instexi <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[3]) begin
        iq_0_3_instexi <= 1'b1;
      end
      else if(select_item_idxOH_0[3]) begin
        iq_0_3_instexi <= 1'b0;
      end
    end



    always @ (posedge clock)  begin
      if(reset)   begin
        iq_0_4_prd <= `Preg_FL_Width'b0;
        iq_0_4_prj <= `Preg_FL_Width'b0;
        iq_0_4_prk <= `Preg_FL_Width'b0;
        iq_0_4_pc <= 32'b0;
        iq_0_4_op <= 22'b0;
        iq_0_4_func <= `FUNC_WIDTH'b0;
        iq_0_4_imm <= 32'b0;
        iq_0_4_rdVld <= 1'b0;
        iq_0_4_robIdx_offset <= 14'b0;
        iq_0_4_robIdx_qidx <= 3'b0;
        iq_0_4_robIdx_high <= 1'b0;
        // iq_0_4_bdbIdx_offset <= 6'b0;
        // iq_0_4_bdbIdx_qidx <= 3'b0;
        iq_0_4_rjVld <= 1'b0;
        iq_0_4_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[4])   begin
        iq_0_4_prd <= alu_enq_0_prd;
        iq_0_4_prj <= alu_enq_0_prj;
        iq_0_4_prk <= alu_enq_0_prk;
        iq_0_4_pc <= alu_enq_0_pc;
        iq_0_4_op <= alu_enq_0_op;
        iq_0_4_func <= alu_enq_0_func;
        iq_0_4_imm <= alu_enq_0_imm;
        iq_0_4_rdVld <= alu_enq_0_rdVld;
        iq_0_4_robIdx_offset <= alu_enq_0_robIdx_offset;
        iq_0_4_robIdx_qidx <= alu_enq_0_robIdx_qidx;
        iq_0_4_robIdx_high <= alu_enq_0_robIdx_high;
        // iq_0_4_bdbIdx_offset <= alu_enq_0_bdbIdx_offset;
        // iq_0_4_bdbIdx_qidx <= alu_enq_0_bdbIdx_qidx;
        iq_0_4_rjVld <= alu_enq_0_rjVld;
        iq_0_4_rkVld <= alu_enq_0_rkVld;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_4_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_4_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[4]) begin
        iq_0_4_prjlpv <= iq_0_rjlpv_enable;
      end
      else if(select_item_idxOH_0[4]) begin
        iq_0_4_prjlpv <= 3'b0;
      end
      else if(|iq_0_4_prjlpv)   begin
        iq_0_4_prjlpv <= {iq_0_4_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_4_prj) begin
          iq_0_4_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_4_prj) begin
          iq_0_4_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_4_prj) begin
          iq_0_4_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_4_prj) begin
          iq_0_4_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_0_4_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_0_4_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[4]) begin
        iq_0_4_prklpv <= iq_0_rklpv_enable;
      end
      else if(select_item_idxOH_0[4]) begin
        iq_0_4_prklpv <= 3'b0;
      end
      else if(|iq_0_4_prklpv)   begin
        iq_0_4_prklpv <= {iq_0_4_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_0_4_prk) begin
          iq_0_4_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_0_4_prk) begin
          iq_0_4_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_0_4_prk) begin
          iq_0_4_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_0_4_prk) begin
          iq_0_4_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_0_4_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_4_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[4]) begin
        iq_0_4_rjRdy <= iq_0_rjRdy_enable;
      end
      else if(select_item_idxOH_0[4]) begin
        iq_0_4_rjRdy <= 1'b0;
      end
      else begin
        iq_0_4_rjRdy <= iq_0_4_instexi & (wakebus_0_prd == iq_0_4_prj |
                        wakebus_1_prd == iq_0_4_prj |
                        wakebus_2_prd == iq_0_4_prj |
                        wakebus_3_prd == iq_0_4_prj |
                        wakebus_4_prd == iq_0_4_prj |
                        wakebus_5_prd == iq_0_4_prj | iq_0_4_rjRdy);
      end
    end


    always @ (posedge clock) begin
      if(reset) begin
        iq_0_4_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_0_4_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[4]) begin
        iq_0_4_rkRdy <= iq_0_rkRdy_enable;
      end
      else if(select_item_idxOH_0[4]) begin
        iq_0_4_rkRdy <= 1'b0;
      end
      else begin
        iq_0_4_rkRdy <= iq_0_4_instexi & (wakebus_0_prd == iq_0_4_prk |
                        wakebus_1_prd == iq_0_4_prk |
                        wakebus_2_prd == iq_0_4_prk |
                        wakebus_3_prd == iq_0_4_prk |
                        wakebus_4_prd == iq_0_4_prk |
                        wakebus_5_prd == iq_0_4_prk | iq_0_4_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_4_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_0_4_valid <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[4]) begin
        iq_0_4_valid <= 1'b1;
      end
      else if(recycle_valid_0 & recycle_index_0[4]) begin
        iq_0_4_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_0_4_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_0_4_instexi <= 1'b0;
      end
      else if(iq_enq_valid_0 & alu_iq_index_0[4]) begin
        iq_0_4_instexi <= 1'b1;
      end
      else if(select_item_idxOH_0[4]) begin
        iq_0_4_instexi <= 1'b0;
      end
    end



    always @ (posedge clock)  begin
      if(reset) begin
        iq_1_0_prd <= `Preg_FL_Width'b0;
        iq_1_0_prj <= `Preg_FL_Width'b0;
        iq_1_0_prk <= `Preg_FL_Width'b0;
        iq_1_0_pc <= 32'b0;
        iq_1_0_op <= 22'b0;
        iq_1_0_func <= `FUNC_WIDTH'b0;
        iq_1_0_imm <= 32'b0;
        iq_1_0_rdVld <= 1'b0;
        iq_1_0_robIdx_offset <= 14'b0;
        iq_1_0_robIdx_qidx <= 3'b0;
        iq_1_0_robIdx_high <= 1'b0;
        // iq_1_0_bdbIdx_offset <= 6'b0;
        // iq_1_0_bdbIdx_qidx <= 3'b0;
        iq_1_0_rjVld <= 1'b0;
        iq_1_0_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[0])   begin
        iq_1_0_prd <= alu_enq_1_prd;
        iq_1_0_prj <= alu_enq_1_prj;
        iq_1_0_prk <= alu_enq_1_prk;
        iq_1_0_pc <= alu_enq_1_pc;
        iq_1_0_op <= alu_enq_1_op;
        iq_1_0_func <= alu_enq_1_func;
        iq_1_0_imm <= alu_enq_1_imm;
        iq_1_0_rdVld <= alu_enq_1_rdVld;
        iq_1_0_robIdx_offset <= alu_enq_1_robIdx_offset;
        iq_1_0_robIdx_qidx <= alu_enq_1_robIdx_qidx;
        iq_1_0_robIdx_high <= alu_enq_1_robIdx_high;
        // iq_1_0_bdbIdx_offset <= alu_enq_1_bdbIdx_offset;
        // iq_1_0_bdbIdx_qidx <= alu_enq_1_bdbIdx_qidx;
        iq_1_0_rjVld <= alu_enq_1_rjVld;
        iq_1_0_rkVld <= alu_enq_1_rkVld;
      end
    end
    always @ (posedge clock) begin
      if(reset) begin
        iq_1_0_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_1_0_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[0]) begin
        iq_1_0_prjlpv <= iq_1_rjlpv_enable;
      end
      else if(select_item_idxOH_1[0]) begin
        iq_1_0_prjlpv <= 3'b0;
      end
      else if(|iq_1_0_prjlpv)   begin
        iq_1_0_prjlpv <= {iq_1_0_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_1_0_prj) begin
          iq_1_0_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_1_0_prj) begin
          iq_1_0_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_1_0_prj) begin
          iq_1_0_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_1_0_prj) begin
          iq_1_0_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_1_0_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_1_0_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[0]) begin
        iq_1_0_prklpv <= iq_1_rklpv_enable;
      end
      else if(select_item_idxOH_1[0]) begin
        iq_1_0_prklpv <= 3'b0;
      end
      else if(|iq_1_0_prklpv)   begin
        iq_1_0_prklpv <= {iq_1_0_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_1_0_prk) begin
          iq_1_0_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_1_0_prk) begin
          iq_1_0_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_1_0_prk) begin
          iq_1_0_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_1_0_prk) begin
          iq_1_0_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_0_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_1_0_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[0]) begin
        iq_1_0_rjRdy <= iq_1_rjRdy_enable;
      end
      else if(select_item_idxOH_1[0]) begin
        iq_1_0_rjRdy <= 1'b0;
      end
      else begin
        iq_1_0_rjRdy <= iq_1_0_instexi & (wakebus_0_prd == iq_1_0_prj |
                        wakebus_1_prd == iq_1_0_prj |
                        wakebus_2_prd == iq_1_0_prj |
                        wakebus_3_prd == iq_1_0_prj |
                        wakebus_4_prd == iq_1_0_prj |
                        wakebus_5_prd == iq_1_0_prj | iq_1_0_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_0_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_1_0_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[0]) begin
        iq_1_0_rkRdy <= iq_1_rkRdy_enable;
      end
      else if(select_item_idxOH_1[0]) begin
        iq_1_0_rkRdy <= 1'b0;
      end
      else begin
        iq_1_0_rkRdy <= iq_1_0_instexi & (wakebus_0_prd == iq_1_0_prk |
                        wakebus_1_prd == iq_1_0_prk |
                        wakebus_2_prd == iq_1_0_prk |
                        wakebus_3_prd == iq_1_0_prk |
                        wakebus_4_prd == iq_1_0_prk |
                        wakebus_5_prd == iq_1_0_prk | iq_1_0_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_0_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_1_0_valid <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[0]) begin
        iq_1_0_valid <= 1'b1;
      end
      else if(recycle_valid_1 & recycle_index_1[0]) begin
        iq_1_0_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_1_0_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_1_0_instexi <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[0]) begin
        iq_1_0_instexi <= 1'b1;
      end
      else if(select_item_idxOH_1[0]) begin
        iq_1_0_instexi <= 1'b0;
      end
    end

    

    always @ (posedge clock)  begin
      if(reset) begin
        iq_1_1_prd <= `Preg_FL_Width'b0;
        iq_1_1_prj <= `Preg_FL_Width'b0;
        iq_1_1_prk <= `Preg_FL_Width'b0;
        iq_1_1_pc <= 32'b0;
        iq_1_1_op <= 22'b0;
        iq_1_1_func <= `FUNC_WIDTH'b0;
        iq_1_1_imm <= 32'b0;
        iq_1_1_rdVld <= 1'b0;
        iq_1_1_robIdx_offset <= 14'b0;
        iq_1_1_robIdx_qidx <= 3'b0;
        iq_1_1_robIdx_high <= 1'b0;
        // iq_1_1_bdbIdx_offset <= 6'b0;
        // iq_1_1_bdbIdx_qidx <= 3'b0;
        iq_1_1_rjVld <= 1'b0;
        iq_1_1_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[1])   begin
        iq_1_1_prd <= alu_enq_1_prd;
        iq_1_1_prj <= alu_enq_1_prj;
        iq_1_1_prk <= alu_enq_1_prk;
        iq_1_1_pc <= alu_enq_1_pc;
        iq_1_1_op <= alu_enq_1_op;
        iq_1_1_func <= alu_enq_1_func;
        iq_1_1_rdVld <= alu_enq_1_rdVld;
        iq_1_1_imm <= alu_enq_1_imm;
        iq_1_1_robIdx_offset <= alu_enq_1_robIdx_offset;
        iq_1_1_robIdx_qidx <= alu_enq_1_robIdx_qidx;
        iq_1_1_robIdx_high <= alu_enq_1_robIdx_high;
        // iq_1_1_bdbIdx_offset <= alu_enq_1_bdbIdx_offset;
        // iq_1_1_bdbIdx_qidx <= alu_enq_1_bdbIdx_qidx;
        iq_1_1_rjVld <= alu_enq_1_rjVld; 
        iq_1_1_rkVld <= alu_enq_1_rkVld;
    end
  end
  always @ (posedge clock) begin
    if(reset) begin
      iq_1_1_prjlpv <= 3'b0;
    end
    else if(flush) begin
      iq_1_1_prjlpv <= 3'b0;
    end
    else if(iq_enq_valid_1 & alu_iq_index_1[1]) begin
      iq_1_1_prjlpv <= iq_1_rjlpv_enable;
    end
    else if(select_item_idxOH_1[1]) begin
      iq_1_1_prjlpv <= 3'b0;
    end
    else if(|iq_1_1_prjlpv)   begin
      iq_1_1_prjlpv <= {iq_1_1_prjlpv[1:0],1'b0};
    end
    else if(wakebus_0_prd == iq_1_1_prj) begin
        iq_1_1_prjlpv <= wakebus_0_lpv;
    end
    else if(wakebus_1_prd == iq_1_1_prj) begin
        iq_1_1_prjlpv <= wakebus_1_lpv;
    end
    else if(wakebus_2_prd == iq_1_1_prj) begin
        iq_1_1_prjlpv <= wakebus_2_lpv;
    end
    else if(wakebus_3_prd == iq_1_1_prj) begin
        iq_1_1_prjlpv <= wakebus_3_lpv;
    end
  end

  always @(posedge clock) begin
    if(reset) begin
      iq_1_1_prklpv <= 3'b0;
    end
    else if(flush) begin
      iq_1_1_prklpv <= 3'b0;
    end
    else if(iq_enq_valid_1 & alu_iq_index_1[1]) begin
      iq_1_1_prklpv <= iq_1_rklpv_enable;
    end
    else if(select_item_idxOH_1[1]) begin
      iq_1_1_prklpv <= 3'b0;
    end
    else if(|iq_1_1_prklpv)   begin
      iq_1_1_prklpv <= {iq_1_1_prklpv[1:0], 1'b0};
    end
    else if(wakebus_0_prd == iq_1_1_prk) begin
        iq_1_1_prklpv <= wakebus_0_lpv;
    end
    else if(wakebus_1_prd == iq_1_1_prk) begin
        iq_1_1_prklpv <= wakebus_1_lpv;
    end
    else if(wakebus_2_prd == iq_1_1_prk) begin
        iq_1_1_prklpv <= wakebus_2_lpv;
    end
    else if(wakebus_3_prd == iq_1_1_prk) begin
        iq_1_1_prklpv <= wakebus_3_lpv;
    end
  end

  always @ (posedge clock) begin
    if(reset) begin
      iq_1_1_rjRdy <= 1'b0;
    end
    else if(flush) begin
      iq_1_1_rjRdy <= 1'b0;
    end
    else if(iq_enq_valid_1 & alu_iq_index_1[1]) begin
      iq_1_1_rjRdy <= iq_1_rjRdy_enable;
    end
    else if(select_item_idxOH_1[1]) begin
      iq_1_1_rjRdy <= 1'b0;
    end
    else begin
      iq_1_1_rjRdy <= iq_1_1_instexi & (wakebus_0_prd == iq_1_1_prj |
                      wakebus_1_prd == iq_1_1_prj |
                      wakebus_2_prd == iq_1_1_prj |
                      wakebus_3_prd == iq_1_1_prj |
                      wakebus_4_prd == iq_1_1_prj |
                      wakebus_5_prd == iq_1_1_prj | iq_1_1_rjRdy);
    end
  end

  always @ (posedge clock) begin
    if(reset) begin
      iq_1_1_rkRdy <= 1'b0;
    end
    else if(flush) begin
      iq_1_1_rkRdy <= 1'b0;
    end
    else if(iq_enq_valid_1 & alu_iq_index_1[1]) begin
      iq_1_1_rkRdy <= iq_1_rkRdy_enable;
    end
    else if(select_item_idxOH_1[1]) begin
      iq_1_1_rkRdy <= 1'b0;
    end
    else begin
      iq_1_1_rkRdy <= iq_1_1_instexi & (wakebus_0_prd == iq_1_1_prk |
                      wakebus_1_prd == iq_1_1_prk |
                      wakebus_2_prd == iq_1_1_prk |
                      wakebus_3_prd == iq_1_1_prk |
                      wakebus_4_prd == iq_1_1_prk |
                      wakebus_5_prd == iq_1_1_prk | iq_1_1_rkRdy);
    end
  end

  always @ (posedge clock) begin
      if(reset) begin
        iq_1_1_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_1_1_valid <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[1]) begin
        iq_1_1_valid <= 1'b1;
      end
      else if(recycle_valid_1 & recycle_index_1[1]) begin
        iq_1_1_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_1_1_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_1_1_instexi <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[1]) begin
        iq_1_1_instexi <= 1'b1;
      end
      else if(select_item_idxOH_1[1]) begin
        iq_1_1_instexi <= 1'b0;
      end
    end





    always @ (posedge clock)  begin
      if(reset) begin
        iq_1_2_prd <= `Preg_FL_Width'b0;
        iq_1_2_prj <= `Preg_FL_Width'b0;
        iq_1_2_prk <= `Preg_FL_Width'b0;
        iq_1_2_pc <= 32'b0;
        iq_1_2_op <= 22'b0;
        iq_1_2_func <= `FUNC_WIDTH'b0;
        iq_1_2_imm <= 32'b0;
        iq_1_2_rdVld <= 1'b0;
        iq_1_2_robIdx_offset <= 14'b0;
        iq_1_2_robIdx_qidx <= 3'b0;
        iq_1_2_robIdx_high <= 1'b0;
        // iq_1_2_bdbIdx_offset <= 6'b0;
        // iq_1_2_bdbIdx_qidx <= 3'b0;
        iq_1_2_rjVld <= 1'b0;
        iq_1_2_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[2])   begin
        iq_1_2_prd <= alu_enq_1_prd;
        iq_1_2_prj <= alu_enq_1_prj;
        iq_1_2_prk <= alu_enq_1_prk;
        iq_1_2_pc <= alu_enq_1_pc;
        iq_1_2_op <= alu_enq_1_op;
        iq_1_2_func <= alu_enq_1_func;
        iq_1_2_rdVld <= alu_enq_1_rdVld;
        iq_1_2_imm <= alu_enq_1_imm;
        iq_1_2_robIdx_offset <= alu_enq_1_robIdx_offset;
        iq_1_2_robIdx_qidx <= alu_enq_1_robIdx_qidx;
        iq_1_2_robIdx_high <= alu_enq_1_robIdx_high;
        // iq_1_2_bdbIdx_offset <= alu_enq_1_bdbIdx_offset;
        // iq_1_2_bdbIdx_qidx <= alu_enq_1_bdbIdx_qidx;
        iq_1_2_rjVld <= alu_enq_1_rjVld; 
        iq_1_2_rkVld <= alu_enq_1_rkVld; 
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_2_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_1_2_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[2]) begin
        iq_1_2_prjlpv <= iq_1_rjlpv_enable;
      end
      else if(select_item_idxOH_1[2]) begin
        iq_1_2_prjlpv <= 3'b0;
      end
      else if(|iq_1_2_prjlpv)   begin
        iq_1_2_prjlpv <= {iq_1_2_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_1_2_prj) begin
          iq_1_2_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_1_2_prj) begin
          iq_1_2_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_1_2_prj) begin
          iq_1_2_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_1_2_prj) begin
          iq_1_2_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_1_2_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_1_2_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[2]) begin
        iq_1_2_prklpv <= iq_1_rklpv_enable;
      end
      else if(select_item_idxOH_1[2]) begin
        iq_1_2_prklpv <= 3'b0;
      end
      else if(|iq_1_2_prklpv)   begin
        iq_1_2_prklpv <= {iq_1_2_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_1_2_prk) begin
          iq_1_2_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_1_2_prk) begin
          iq_1_2_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_1_2_prk) begin
          iq_1_2_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_1_2_prk) begin
          iq_1_2_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_2_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_1_2_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[2]) begin
        iq_1_2_rjRdy <= iq_1_rjRdy_enable;
      end
      else if(select_item_idxOH_1[2]) begin
        iq_1_2_rjRdy <= 1'b0;
      end
      else begin
        iq_1_2_rjRdy <= iq_1_2_instexi & (wakebus_0_prd == iq_1_2_prj |
                        wakebus_1_prd == iq_1_2_prj |
                        wakebus_2_prd == iq_1_2_prj |
                        wakebus_3_prd == iq_1_2_prj |
                        wakebus_4_prd == iq_1_2_prj |
                        wakebus_5_prd == iq_1_2_prj | iq_1_2_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_2_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_1_2_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[2]) begin
        iq_1_2_rkRdy <= iq_1_rkRdy_enable;
      end
      else if(select_item_idxOH_1[2]) begin
        iq_1_2_rkRdy <= 1'b0;
      end
      else begin
        iq_1_2_rkRdy <= iq_1_2_instexi & (wakebus_0_prd == iq_1_2_prk |
                        wakebus_1_prd == iq_1_2_prk |
                        wakebus_2_prd == iq_1_2_prk |
                        wakebus_3_prd == iq_1_2_prk |
                        wakebus_4_prd == iq_1_2_prk |
                        wakebus_5_prd == iq_1_2_prk | iq_1_2_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_2_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_1_2_valid <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[2]) begin
        iq_1_2_valid <= 1'b1;
      end
      else if(recycle_valid_1 & recycle_index_1[2]) begin
        iq_1_2_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_1_2_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_1_2_instexi <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[2]) begin
        iq_1_2_instexi <= 1'b1;
      end
      else if(select_item_idxOH_1[2]) begin
        iq_1_2_instexi <= 1'b0;
      end
    end


    always @ (posedge clock)  begin
      if(reset) begin
        iq_1_3_prd <= `Preg_FL_Width'b0;
        iq_1_3_prj <= `Preg_FL_Width'b0;
        iq_1_3_prk <= `Preg_FL_Width'b0;
        iq_1_3_pc <= 32'b0;
        iq_1_3_op <= 22'b0;
        iq_1_3_func <= `FUNC_WIDTH'b0;
        iq_1_3_imm <= 32'b0;
        iq_1_3_rdVld <= 1'b0;
        iq_1_3_robIdx_offset <= 14'b0;
        iq_1_3_robIdx_qidx <= 3'b0;
        iq_1_3_robIdx_high <= 1'b0;
        // iq_1_3_bdbIdx_offset <= 6'b0;
        // iq_1_3_bdbIdx_qidx <= 3'b0;
        iq_1_3_rjVld <= 1'b0;
        iq_1_3_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[3])   begin
        iq_1_3_prd <= alu_enq_1_prd;
        iq_1_3_prj <= alu_enq_1_prj;
        iq_1_3_prk <= alu_enq_1_prk;
        iq_1_3_pc <= alu_enq_1_pc;
        iq_1_3_op <= alu_enq_1_op;
        iq_1_3_func <= alu_enq_1_func;
        iq_1_3_rdVld <= alu_enq_1_rdVld;
        iq_1_3_imm <= alu_enq_1_imm;
        iq_1_3_robIdx_offset <= alu_enq_1_robIdx_offset;
        iq_1_3_robIdx_qidx <= alu_enq_1_robIdx_qidx;
        iq_1_3_robIdx_high <= alu_enq_1_robIdx_high;
        // iq_1_3_bdbIdx_offset <= alu_enq_1_bdbIdx_offset;
        // iq_1_3_bdbIdx_qidx <= alu_enq_1_bdbIdx_qidx;
        iq_1_3_rjVld <= alu_enq_1_rjVld; 
        iq_1_3_rkVld <= alu_enq_1_rkVld; 
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_3_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_1_3_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[3]) begin
        iq_1_3_prjlpv <= iq_1_rjlpv_enable;
      end
      else if(select_item_idxOH_1[3]) begin
        iq_1_3_prjlpv <= 3'b0;
      end
      else if(|iq_1_3_prjlpv)   begin
        iq_1_3_prjlpv <= {iq_1_3_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_1_3_prj) begin
          iq_1_3_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_1_3_prj) begin
          iq_1_3_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_1_3_prj) begin
          iq_1_3_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_1_3_prj) begin
          iq_1_3_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_1_3_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_1_3_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[3]) begin
        iq_1_3_prklpv <= iq_1_rklpv_enable;
      end
      else if(select_item_idxOH_1[3]) begin
        iq_1_3_prklpv <= 3'b0;
      end
      else if(|iq_1_3_prklpv)   begin
        iq_1_3_prklpv <= {iq_1_3_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_1_3_prk) begin
          iq_1_3_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_1_3_prk) begin
          iq_1_3_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_1_3_prk) begin
          iq_1_3_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_1_3_prk) begin
          iq_1_3_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_3_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_1_3_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[3]) begin
        iq_1_3_rjRdy <= iq_1_rjRdy_enable;
      end
      else if(select_item_idxOH_1[3]) begin
        iq_1_3_rjRdy <= 1'b0;
      end
      else begin
        iq_1_3_rjRdy <= iq_1_3_instexi & (wakebus_0_prd == iq_1_3_prj |
                        wakebus_1_prd == iq_1_3_prj |
                        wakebus_2_prd == iq_1_3_prj |
                        wakebus_3_prd == iq_1_3_prj |
                        wakebus_4_prd == iq_1_3_prj |
                        wakebus_5_prd == iq_1_3_prj | iq_1_3_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_3_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_1_3_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[3]) begin
        iq_1_3_rkRdy <= iq_1_rkRdy_enable;
      end
      else if(select_item_idxOH_1[3]) begin
        iq_1_3_rkRdy <= 1'b0;
      end
      else begin
        iq_1_3_rkRdy <= iq_1_3_instexi & (wakebus_0_prd == iq_1_3_prk |
                        wakebus_1_prd == iq_1_3_prk |
                        wakebus_2_prd == iq_1_3_prk |
                        wakebus_3_prd == iq_1_3_prk |
                        wakebus_4_prd == iq_1_3_prk |
                        wakebus_5_prd == iq_1_3_prk | iq_1_3_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_3_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_1_3_valid <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[3]) begin
        iq_1_3_valid <= 1'b1;
      end
      else if(recycle_valid_1 & recycle_index_1[3]) begin
        iq_1_3_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_1_3_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_1_3_instexi <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[3]) begin
        iq_1_3_instexi <= 1'b1;
      end
      else if(select_item_idxOH_1[3]) begin
        iq_1_3_instexi <= 1'b0;
      end
    end




    always @ (posedge clock) begin
      if(reset) begin
        iq_1_4_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_1_4_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[4]) begin
        iq_1_4_rjRdy <= iq_1_rjRdy_enable;
      end
      else if(select_item_idxOH_1[4]) begin
        iq_1_4_rjRdy <= 1'b0;
      end
      else begin
        iq_1_4_rjRdy <= iq_1_4_instexi & (wakebus_0_prd == iq_1_4_prj |
                        wakebus_1_prd == iq_1_4_prj |
                        wakebus_2_prd == iq_1_4_prj |
                        wakebus_3_prd == iq_1_4_prj |
                        wakebus_4_prd == iq_1_4_prj |
                        wakebus_5_prd == iq_1_4_prj | iq_1_4_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_4_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_1_4_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[4]) begin
        iq_1_4_rkRdy <= iq_1_rkRdy_enable;
      end
      else if(select_item_idxOH_1[4]) begin
        iq_1_4_rkRdy <= 1'b0;
      end
      else begin
        iq_1_4_rkRdy <= iq_1_4_instexi & (wakebus_0_prd == iq_1_4_prk |
                        wakebus_1_prd == iq_1_4_prk |
                        wakebus_2_prd == iq_1_4_prk |
                        wakebus_3_prd == iq_1_4_prk |
                        wakebus_4_prd == iq_1_4_prk |
                        wakebus_5_prd == iq_1_4_prk | iq_1_4_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_4_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_1_4_valid <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[4]) begin
        iq_1_4_valid <= 1'b1;
      end
      else if(recycle_valid_1 & recycle_index_1[4]) begin
        iq_1_4_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_1_4_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_1_4_instexi <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[4]) begin
        iq_1_4_instexi <= 1'b1;
      end
      else if(select_item_idxOH_1[4]) begin
        iq_1_4_instexi <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_1_4_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_1_4_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[4]) begin
        iq_1_4_prjlpv <= iq_1_rjlpv_enable;
      end
      else if(select_item_idxOH_1[4]) begin
        iq_1_4_prjlpv <= 3'b0;
      end
      else if(|iq_1_4_prjlpv)   begin
        iq_1_4_prjlpv <= {iq_1_4_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_1_4_prj) begin
          iq_1_4_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_1_4_prj) begin
          iq_1_4_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_1_4_prj) begin
          iq_1_4_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_1_4_prj) begin
          iq_1_4_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_1_4_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_1_4_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[4]) begin
        iq_1_4_prklpv <= iq_1_rklpv_enable;
      end
      else if(select_item_idxOH_1[4]) begin
        iq_1_4_prklpv <= 3'b0;
      end
      else if(|iq_1_4_prklpv)   begin
        iq_1_4_prklpv <= {iq_1_4_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_1_4_prk) begin
          iq_1_4_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_1_4_prk) begin
          iq_1_4_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_1_4_prk) begin
          iq_1_4_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_1_4_prk) begin
          iq_1_4_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock)  begin
      if(reset) begin
        iq_1_4_prd <= `Preg_FL_Width'b0;
        iq_1_4_prj <= `Preg_FL_Width'b0;
        iq_1_4_prk <= `Preg_FL_Width'b0;
        iq_1_4_pc <= 32'b0;
        iq_1_4_op <= 22'b0;
        iq_1_4_func <= `FUNC_WIDTH'b0;
        iq_1_4_imm <= 32'b0;
        iq_1_4_rdVld <= 1'b0;
        iq_1_4_robIdx_offset <= 14'b0;
        iq_1_4_robIdx_qidx <= 3'b0;
        iq_1_4_robIdx_high <= 1'b0;
        // iq_1_4_bdbIdx_offset <= 6'b0;
        // iq_1_4_bdbIdx_qidx <= 3'b0;
        iq_1_4_rjVld <= 1'b0;
        iq_1_4_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_1 & alu_iq_index_1[4])   begin
        iq_1_4_prd <= alu_enq_1_prd;
        iq_1_4_prj <= alu_enq_1_prj;
        iq_1_4_prk <= alu_enq_1_prk;
        iq_1_4_pc <= alu_enq_1_pc;
        iq_1_4_op <= alu_enq_1_op;
        iq_1_4_func <= alu_enq_1_func;
        iq_1_4_rdVld <= alu_enq_1_rdVld;
        iq_1_4_imm <= alu_enq_1_imm;
        iq_1_4_robIdx_offset <= alu_enq_1_robIdx_offset;
        iq_1_4_robIdx_qidx <= alu_enq_1_robIdx_qidx;
        iq_1_4_robIdx_high <= alu_enq_1_robIdx_high;
        // iq_1_4_bdbIdx_offset <= alu_enq_1_bdbIdx_offset;
        // iq_1_4_bdbIdx_qidx <= alu_enq_1_bdbIdx_qidx;
        iq_1_4_rjVld <= alu_enq_1_rjVld; 
        iq_1_4_rkVld <= alu_enq_1_rkVld;
      end
    end




    always @ (posedge clock) begin
      if(reset) begin
        iq_2_0_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_2_0_valid <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[0]) begin
        iq_2_0_valid <= 1'b1;
      end
      else if(recycle_valid_2 & recycle_index_2[0]) begin
        iq_2_0_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_2_0_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_2_0_instexi <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[0]) begin
        iq_2_0_instexi <= 1'b1;
      end
      else if(select_item_idxOH_2[0]) begin
        iq_2_0_instexi <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_0_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_0_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[0]) begin
        iq_2_0_rjRdy <= iq_2_rjRdy_enable;
      end
      else if(select_item_idxOH_2[0]) begin
        iq_2_0_rjRdy <= 1'b0;
      end
      else begin
        iq_2_0_rjRdy <= iq_2_0_instexi & (wakebus_0_prd == iq_2_0_prj |
                        wakebus_1_prd == iq_2_0_prj |
                        wakebus_2_prd == iq_2_0_prj |
                        wakebus_3_prd == iq_2_0_prj |
                        wakebus_4_prd == iq_2_0_prj |
                        wakebus_5_prd == iq_2_0_prj | iq_2_0_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_0_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_0_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[0]) begin
        iq_2_0_rkRdy <= iq_2_rkRdy_enable;
      end
      else if(select_item_idxOH_2[0]) begin
        iq_2_0_rkRdy <= 1'b0;
      end
      else begin
        iq_2_0_rkRdy <= iq_2_0_instexi & (wakebus_0_prd == iq_2_0_prk |
                        wakebus_1_prd == iq_2_0_prk |
                        wakebus_2_prd == iq_2_0_prk |
                        wakebus_3_prd == iq_2_0_prk |
                        wakebus_4_prd == iq_2_0_prk |
                        wakebus_5_prd == iq_2_0_prk | iq_2_0_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_0_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_0_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[0]) begin
        iq_2_0_prjlpv <= iq_2_rjlpv_enable;
      end
      else if(select_item_idxOH_2[0]) begin
        iq_2_0_prjlpv <= 3'b0;
      end
      else if(|iq_2_0_prjlpv)   begin
        iq_2_0_prjlpv <= {iq_2_0_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_0_prj) begin
          iq_2_0_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_0_prj) begin
          iq_2_0_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_0_prj) begin
          iq_2_0_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_0_prj) begin
          iq_2_0_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_2_0_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_0_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[0]) begin
        iq_2_0_prklpv <= iq_2_rklpv_enable;
      end
      else if(select_item_idxOH_2[0]) begin
        iq_2_0_prklpv <= 3'b0;
      end
      else if(|iq_2_0_prklpv)   begin
        iq_2_0_prklpv <= {iq_2_0_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_0_prk) begin
          iq_2_0_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_0_prk) begin
          iq_2_0_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_0_prk) begin
          iq_2_0_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_0_prk) begin
          iq_2_0_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock)  begin
      if(reset) begin
        iq_2_0_prd <= `Preg_FL_Width'b0;
        iq_2_0_prj <= `Preg_FL_Width'b0;
        iq_2_0_prk <= `Preg_FL_Width'b0;
        iq_2_0_pc <= 32'b0;
        iq_2_0_op <= 22'b0;
        iq_2_0_func <= `FUNC_WIDTH'b0;
        iq_2_0_imm <= 32'b0;
        iq_2_0_rdVld <= 1'b0;
        iq_2_0_robIdx_offset <= 14'b0;
        iq_2_0_robIdx_qidx <= 3'b0;
        iq_2_0_robIdx_high <= 1'b0;
        // iq_2_0_bdbIdx_offset <= 6'b0;
        // iq_2_0_bdbIdx_qidx <= 3'b0;
        iq_2_0_rjVld <= 1'b0;
        iq_2_0_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[0])   begin
        iq_2_0_prd <= alu_enq_2_prd;
        iq_2_0_prj <= alu_enq_2_prj;
        iq_2_0_prk <= alu_enq_2_prk;
        iq_2_0_pc <= alu_enq_2_pc;
        iq_2_0_op <= alu_enq_2_op;
        iq_2_0_func <= alu_enq_2_func;
        iq_2_0_rdVld <= alu_enq_2_rdVld;
        iq_2_0_imm <= alu_enq_2_imm;
        iq_2_0_robIdx_offset <= alu_enq_2_robIdx_offset;
        // iq_2_0_bdbIdx_offset <= alu_enq_2_bdbIdx_offset;
        // iq_2_0_bdbIdx_qidx <= alu_enq_2_bdbIdx_qidx; 
        iq_2_0_rjVld <= alu_enq_2_rjVld; 
        iq_2_0_rkVld <= alu_enq_2_rkVld; 
        iq_2_0_robIdx_qidx <= alu_enq_2_robIdx_qidx;
        iq_2_0_robIdx_high <= alu_enq_2_robIdx_high;
      end
    end



    always @ (posedge clock) begin
      if(reset) begin
        iq_2_1_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_1_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[1]) begin
        iq_2_1_rjRdy <= iq_2_rjRdy_enable;
      end
      else if(select_item_idxOH_2[1]) begin
        iq_2_1_rjRdy <= 1'b0;
      end
      else begin
        iq_2_1_rjRdy <= iq_2_1_instexi & (wakebus_0_prd == iq_2_1_prj |
                        wakebus_1_prd == iq_2_1_prj |
                        wakebus_2_prd == iq_2_1_prj |
                        wakebus_3_prd == iq_2_1_prj |
                        wakebus_4_prd == iq_2_1_prj |
                        wakebus_5_prd == iq_2_1_prj | iq_2_1_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_1_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_1_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[1]) begin
        iq_2_1_rkRdy <= iq_2_rkRdy_enable;
      end
      else if(select_item_idxOH_2[1]) begin
        iq_2_1_rkRdy <= 1'b0;
      end
      else begin
        iq_2_1_rkRdy <= iq_2_1_instexi & (wakebus_0_prd == iq_2_1_prk |
                        wakebus_1_prd == iq_2_1_prk |
                        wakebus_2_prd == iq_2_1_prk |
                        wakebus_3_prd == iq_2_1_prk |
                        wakebus_4_prd == iq_2_1_prk |
                        wakebus_5_prd == iq_2_1_prk | iq_2_1_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_1_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_2_1_valid <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[1]) begin
        iq_2_1_valid <= 1'b1;
      end
      else if(recycle_valid_2 & recycle_index_2[1]) begin
        iq_2_1_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_2_1_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_2_1_instexi <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[1]) begin
        iq_2_1_instexi <= 1'b1;
      end
      else if(select_item_idxOH_2[1]) begin
        iq_2_1_instexi <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_1_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_1_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[1]) begin
        iq_2_1_prjlpv <= iq_2_rjlpv_enable;
      end
      else if(select_item_idxOH_2[1]) begin
        iq_2_1_prjlpv <= 3'b0;
      end
      else if(|iq_2_1_prjlpv)   begin
        iq_2_1_prjlpv <= {iq_2_1_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_1_prj) begin
          iq_2_1_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_1_prj) begin
          iq_2_1_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_1_prj) begin
          iq_2_1_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_1_prj) begin
          iq_2_1_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_2_1_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_1_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[1]) begin
        iq_2_1_prklpv <= iq_2_rklpv_enable;
      end
      else if(select_item_idxOH_2[1]) begin
        iq_2_1_prklpv <= 3'b0;
      end
      else if(|iq_2_1_prklpv)   begin
        iq_2_1_prklpv <= {iq_2_1_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_1_prk) begin
          iq_2_1_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_1_prk) begin
          iq_2_1_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_1_prk) begin
          iq_2_1_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_1_prk) begin
          iq_2_1_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock)  begin
      if(reset) begin
        iq_2_1_prd <= `Preg_FL_Width'b0;
        iq_2_1_prj <= `Preg_FL_Width'b0;
        iq_2_1_prk <= `Preg_FL_Width'b0;
        iq_2_1_pc <= 32'b0;
        iq_2_1_op <= 22'b0;
        iq_2_1_func <= `FUNC_WIDTH'b0;
        iq_2_1_imm <= 32'b0;
        iq_2_1_rdVld <= 1'b0;
        iq_2_1_robIdx_offset <= 14'b0;
        iq_2_1_robIdx_qidx <= 3'b0;
        iq_2_1_robIdx_high <= 1'b0;
        // iq_2_1_bdbIdx_offset <= 6'b0;
        // iq_2_1_bdbIdx_qidx <= 3'b0;
        iq_2_1_rjVld <= 1'b0;
        iq_2_1_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[1])   begin
        iq_2_1_prd <= alu_enq_2_prd;
        iq_2_1_prj <= alu_enq_2_prj;
        iq_2_1_prk <= alu_enq_2_prk;
        iq_2_1_pc <= alu_enq_2_pc;
        iq_2_1_op <= alu_enq_2_op;
        iq_2_1_func <= alu_enq_2_func;
        iq_2_1_imm <= alu_enq_2_imm;
        iq_2_1_rdVld <= alu_enq_2_rdVld;
        iq_2_1_rjVld <= alu_enq_2_rjVld; 
        iq_2_1_rkVld <= alu_enq_2_rkVld; 
        // iq_2_1_bdbIdx_qidx <= alu_enq_2_bdbIdx_qidx;
        // iq_2_1_bdbIdx_offset <= alu_enq_2_bdbIdx_offset;
        iq_2_1_robIdx_qidx <= alu_enq_2_robIdx_qidx;
        iq_2_1_robIdx_high <= alu_enq_2_robIdx_high;
        iq_2_1_robIdx_offset <= alu_enq_2_robIdx_offset;
      end
    end

   

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_2_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_2_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[2]) begin
        iq_2_2_rjRdy <= iq_2_rjRdy_enable;
      end
      else if(select_item_idxOH_2[2]) begin
        iq_2_2_rjRdy <= 1'b0;
      end
      else begin
        iq_2_2_rjRdy <= iq_2_2_instexi & (wakebus_0_prd == iq_2_2_prj |
                        wakebus_1_prd == iq_2_2_prj |
                        wakebus_2_prd == iq_2_2_prj |
                        wakebus_3_prd == iq_2_2_prj |
                        wakebus_4_prd == iq_2_2_prj |
                        wakebus_5_prd == iq_2_2_prj | iq_2_2_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_2_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_2_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[2]) begin
        iq_2_2_rkRdy <= iq_2_rkRdy_enable;
      end
      else if(select_item_idxOH_2[2]) begin
        iq_2_2_rkRdy <= 1'b0;
      end
      else begin
        iq_2_2_rkRdy <= iq_2_2_instexi & (wakebus_0_prd == iq_2_2_prk |
                        wakebus_1_prd == iq_2_2_prk |
                        wakebus_2_prd == iq_2_2_prk |
                        wakebus_3_prd == iq_2_2_prk |
                        wakebus_4_prd == iq_2_2_prk |
                        wakebus_5_prd == iq_2_2_prk | iq_2_2_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_2_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_2_2_instexi <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[2]) begin
        iq_2_2_instexi <= 1'b1;
      end
      else if(select_item_idxOH_2[2]) begin
        iq_2_2_instexi <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_2_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_2_2_valid <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[2]) begin
        iq_2_2_valid <= 1'b1;
      end
      else if(recycle_valid_2 & recycle_index_2[2]) begin
        iq_2_2_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_2_2_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_2_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[2]) begin
        iq_2_2_prjlpv <= iq_2_rjlpv_enable;
      end
      else if(select_item_idxOH_2[2]) begin
        iq_2_2_prjlpv <= 3'b0;
      end
      else if(|iq_2_2_prjlpv)   begin
        iq_2_2_prjlpv <= {iq_2_2_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_2_prj) begin
          iq_2_2_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_2_prj) begin
          iq_2_2_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_2_prj) begin
          iq_2_2_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_2_prj) begin
          iq_2_2_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_2_2_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_2_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[2]) begin
        iq_2_2_prklpv <= iq_2_rklpv_enable;
      end
      else if(select_item_idxOH_2[2]) begin
        iq_2_2_prklpv <= 3'b0;
      end
      else if(|iq_2_2_prklpv)   begin
        iq_2_2_prklpv <= {iq_2_2_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_2_prk) begin
          iq_2_2_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_2_prk) begin
          iq_2_2_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_2_prk) begin
          iq_2_2_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_2_prk) begin
          iq_2_2_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock)  begin
      if(reset) begin
        iq_2_2_prd <= `Preg_FL_Width'b0;
        iq_2_2_prj <= `Preg_FL_Width'b0;
        iq_2_2_prk <= `Preg_FL_Width'b0;
        iq_2_2_pc <= 32'b0;
        iq_2_2_op <= 22'b0;
        iq_2_2_func <= `FUNC_WIDTH'b0;
        iq_2_2_imm <= 32'b0;
        iq_2_2_rdVld <= 1'b0;
        iq_2_2_robIdx_offset <= 14'b0;
        iq_2_2_robIdx_qidx <= 3'b0;
        iq_2_2_robIdx_high <= 1'b0;
        // iq_2_2_bdbIdx_offset <= 6'b0;
        // iq_2_2_bdbIdx_qidx <= 3'b0;
        iq_2_2_rjVld <= 1'b0;
        iq_2_2_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[2])   begin
        iq_2_2_prd <= alu_enq_2_prd;
        iq_2_2_prj <= alu_enq_2_prj;
        iq_2_2_prk <= alu_enq_2_prk;
        iq_2_2_pc <= alu_enq_2_pc;
        iq_2_2_op <= alu_enq_2_op;
        iq_2_2_func <= alu_enq_2_func;
        iq_2_2_imm <= alu_enq_2_imm;
        iq_2_2_rdVld <= alu_enq_2_rdVld;
        iq_2_2_rjVld <= alu_enq_2_rjVld; 
        iq_2_2_rkVld <= alu_enq_2_rkVld; 
        // iq_2_2_bdbIdx_qidx <= alu_enq_2_bdbIdx_qidx; 
        // iq_2_2_bdbIdx_offset <= alu_enq_2_bdbIdx_offset; 
        iq_2_2_robIdx_qidx <= alu_enq_2_robIdx_qidx;
        iq_2_2_robIdx_high <= alu_enq_2_robIdx_high;
        iq_2_2_robIdx_offset <= alu_enq_2_robIdx_offset;
      end
    end




    always @ (posedge clock) begin
      if(reset) begin
        iq_2_3_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_3_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[3]) begin
        iq_2_3_rjRdy <= iq_2_rjRdy_enable;
      end
      else if(select_item_idxOH_2[3]) begin
        iq_2_3_rjRdy <= 1'b0;
      end
      else begin
        iq_2_3_rjRdy <= iq_2_3_instexi & (wakebus_0_prd == iq_2_3_prj |
                        wakebus_1_prd == iq_2_3_prj |
                        wakebus_2_prd == iq_2_3_prj |
                        wakebus_3_prd == iq_2_3_prj |
                        wakebus_4_prd == iq_2_3_prj |
                        wakebus_5_prd == iq_2_3_prj | iq_2_3_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_3_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_3_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[3]) begin
        iq_2_3_rkRdy <= iq_2_rkRdy_enable;
      end
      else if(select_item_idxOH_2[3]) begin
        iq_2_3_rkRdy <= 1'b0;
      end
      else begin
        iq_2_3_rkRdy <= iq_2_3_instexi & (wakebus_0_prd == iq_2_3_prk |
                        wakebus_1_prd == iq_2_3_prk |
                        wakebus_2_prd == iq_2_3_prk |
                        wakebus_3_prd == iq_2_3_prk |
                        wakebus_4_prd == iq_2_3_prk |
                        wakebus_5_prd == iq_2_3_prk | iq_2_3_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_3_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_2_3_instexi <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[3]) begin
        iq_2_3_instexi <= 1'b1;
      end
      else if(select_item_idxOH_2[3]) begin
        iq_2_3_instexi <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_3_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_2_3_valid <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[3]) begin
        iq_2_3_valid <= 1'b1;
      end
      else if(recycle_valid_2 & recycle_index_2[3]) begin
        iq_2_3_valid <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset)   begin
        iq_2_3_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_3_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[3]) begin
        iq_2_3_prjlpv <= iq_2_rjlpv_enable;
      end
      else if(select_item_idxOH_2[3]) begin
        iq_2_3_prjlpv <= 3'b0;
      end
      else if(|iq_2_3_prjlpv)   begin
        iq_2_3_prjlpv <= {iq_2_3_prjlpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_3_prj) begin
          iq_2_3_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_3_prj) begin
          iq_2_3_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_3_prj) begin
          iq_2_3_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_3_prj) begin
          iq_2_3_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_2_3_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_3_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[3]) begin
        iq_2_3_prklpv <= iq_2_rklpv_enable;
      end
      else if(select_item_idxOH_2[3]) begin
        iq_2_3_prklpv <= 3'b0;
      end
      else if(|iq_2_3_prklpv)   begin
        iq_2_3_prklpv <= {iq_2_3_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_3_prk) begin
          iq_2_3_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_3_prk) begin
          iq_2_3_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_3_prk) begin
          iq_2_3_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_3_prk) begin
          iq_2_3_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock)  begin
      if(reset) begin
        iq_2_3_prd <= `Preg_FL_Width'b0;
        iq_2_3_prj <= `Preg_FL_Width'b0;
        iq_2_3_prk <= `Preg_FL_Width'b0;
        iq_2_3_pc <= 32'b0;
        iq_2_3_op <= 22'b0;
        iq_2_3_func <= `FUNC_WIDTH'b0;
        iq_2_3_imm <= 32'b0;
        iq_2_3_rdVld <= 1'b0;
        iq_2_3_robIdx_offset <= 14'b0;
        iq_2_3_robIdx_qidx <= 3'b0;
        iq_2_3_robIdx_high <= 1'b0;
        // iq_2_3_bdbIdx_offset <= 6'b0;
        // iq_2_3_bdbIdx_qidx <= 3'b0;
        iq_2_3_rjVld <= 1'b0;
        iq_2_3_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[3])   begin
        iq_2_3_prd <= alu_enq_2_prd;
        iq_2_3_prj <= alu_enq_2_prj;
        iq_2_3_prk <= alu_enq_2_prk;
        iq_2_3_pc <= alu_enq_2_pc;
        iq_2_3_op <= alu_enq_2_op;
        iq_2_3_func <= alu_enq_2_func;
        iq_2_3_rdVld <= alu_enq_2_rdVld;
        iq_2_3_rjVld <= alu_enq_2_rjVld; 
        iq_2_3_rkVld <= alu_enq_2_rkVld; 
        iq_2_3_imm <= alu_enq_2_imm;
        // iq_2_3_bdbIdx_qidx <= alu_enq_2_bdbIdx_qidx; 
        // iq_2_3_bdbIdx_offset <= alu_enq_2_bdbIdx_offset; 
        // iq_2_3_bdbIdx_qidx <= alu_enq_2_bdbIdx_qidx;
        iq_2_3_robIdx_qidx <= alu_enq_2_robIdx_qidx;
        iq_2_3_robIdx_high <= alu_enq_2_robIdx_high;
        iq_2_3_robIdx_offset <= alu_enq_2_robIdx_offset;
      end
    end

    

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_4_rjRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_4_rjRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[4]) begin
        iq_2_4_rjRdy <= iq_2_rjRdy_enable;
      end
      else if(select_item_idxOH_2[4]) begin
        iq_2_4_rjRdy <= 1'b0;
      end
      else begin
        iq_2_4_rjRdy <= iq_2_4_instexi & (wakebus_0_prd == iq_2_4_prj |
                        wakebus_1_prd == iq_2_4_prj |
                        wakebus_2_prd == iq_2_4_prj |
                        wakebus_3_prd == iq_2_4_prj |
                        wakebus_4_prd == iq_2_4_prj |
                        wakebus_5_prd == iq_2_4_prj | iq_2_4_rjRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_4_rkRdy <= 1'b0;
      end
      else if(flush) begin
        iq_2_4_rkRdy <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[4]) begin
        iq_2_4_rkRdy <= iq_2_rkRdy_enable;
      end
      else if(select_item_idxOH_2[4]) begin
        iq_2_4_rkRdy <= 1'b0;
      end
      else begin
        iq_2_4_rkRdy <= iq_2_4_instexi & (wakebus_0_prd == iq_2_4_prk |
                        wakebus_1_prd == iq_2_4_prk |
                        wakebus_2_prd == iq_2_4_prk |
                        wakebus_3_prd == iq_2_4_prk |
                        wakebus_4_prd == iq_2_4_prk |
                        wakebus_5_prd == iq_2_4_prk | iq_2_4_rkRdy);
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_4_instexi <= 1'b0;
      end
      else if(flush) begin
        iq_2_4_instexi <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[4]) begin
        iq_2_4_instexi <= 1'b1;
      end
      else if(select_item_idxOH_2[4]) begin
        iq_2_4_instexi <= 1'b0;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_4_valid <= 1'b0;
      end
      else if(flush)  begin
        iq_2_4_valid <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[4]) begin
        iq_2_4_valid <= 1'b1;
      end
      else if(recycle_valid_2 & recycle_index_2[4]) begin
        iq_2_4_valid <= 1'b0;
      end
    end
    always @ (posedge clock) begin
      if(reset)   begin
        iq_2_4_prjlpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_4_prjlpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[4]) begin
        iq_2_4_prjlpv <= iq_2_rjlpv_enable;
      end
      else if(select_item_idxOH_2[4]) begin
        iq_2_4_prjlpv <= 3'b0;
      end
      else if(|iq_2_4_prjlpv)   begin
        iq_2_4_prjlpv <= {iq_2_4_prjlpv[1:0], 1'b0};
      end
      else if(wakebus_0_prd == iq_2_4_prj) begin
          iq_2_4_prjlpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_4_prj) begin
          iq_2_4_prjlpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_4_prj) begin
          iq_2_4_prjlpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_4_prj) begin
          iq_2_4_prjlpv <= wakebus_3_lpv;
      end
    end

    always @(posedge clock) begin
      if(reset) begin
        iq_2_4_prklpv <= 3'b0;
      end
      else if(flush) begin
        iq_2_4_prklpv <= 3'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[4]) begin
        iq_2_4_prklpv <= iq_2_rklpv_enable;
      end
      else if(select_item_idxOH_2[4]) begin
        iq_2_4_prklpv <= 3'b0;
      end
      else if(|iq_2_4_prklpv)   begin
        iq_2_4_prklpv <= {iq_2_4_prklpv[1:0],1'b0};
      end
      else if(wakebus_0_prd == iq_2_4_prk) begin
          iq_2_4_prklpv <= wakebus_0_lpv;
      end
      else if(wakebus_1_prd == iq_2_4_prk) begin
          iq_2_4_prklpv <= wakebus_1_lpv;
      end
      else if(wakebus_2_prd == iq_2_4_prk) begin
          iq_2_4_prklpv <= wakebus_2_lpv;
      end
      else if(wakebus_3_prd == iq_2_4_prk) begin
          iq_2_4_prklpv <= wakebus_3_lpv;
      end
    end

    always @ (posedge clock) begin
      if(reset) begin
        iq_2_4_prd <= `Preg_FL_Width'b0;
        iq_2_4_prj <= `Preg_FL_Width'b0;
        iq_2_4_prk <= `Preg_FL_Width'b0;
        iq_2_4_pc <= 32'b0;
        iq_2_4_op <= 22'b0;
        iq_2_4_func <= `FUNC_WIDTH'b0;
        iq_2_4_imm <= 32'b0;
        iq_2_4_rdVld <= 1'b0;
        iq_2_4_robIdx_offset <= 14'b0;
        iq_2_4_robIdx_qidx <= 3'b0;
        iq_2_4_robIdx_high <= 1'b0;
        // iq_2_4_bdbIdx_offset <= 6'b0;
        // iq_2_4_bdbIdx_qidx <= 3'b0;
        iq_2_4_rjVld <= 1'b0;
        iq_2_4_rkVld <= 1'b0;
      end
      else if(iq_enq_valid_2 & alu_iq_index_2[4])   begin
        iq_2_4_prd <= alu_enq_2_prd;
        iq_2_4_prj <= alu_enq_2_prj;
        iq_2_4_prk <= alu_enq_2_prk;
        iq_2_4_pc <= alu_enq_2_pc;
        iq_2_4_op <= alu_enq_2_op;
        iq_2_4_func <= alu_enq_2_func;
        iq_2_4_rdVld <= alu_enq_2_rdVld;
        iq_2_4_rjVld <= alu_enq_2_rjVld; 
        iq_2_4_rkVld <= alu_enq_2_rkVld; 
        iq_2_4_imm <= alu_enq_2_imm;
        // iq_2_4_bdbIdx_qidx <= alu_enq_2_bdbIdx_qidx; 
        // iq_2_4_bdbIdx_offset <= alu_enq_2_bdbIdx_offset; 
        // iq_2_4_bdbIdx_qidx <= alu_enq_2_bdbIdx_qidx; 
        iq_2_4_robIdx_qidx <= alu_enq_2_robIdx_qidx;
        iq_2_4_robIdx_high <= alu_enq_2_robIdx_high;
        iq_2_4_robIdx_offset <= alu_enq_2_robIdx_offset;
      end
    end

    assign iq_0_0_req = iq_0_0_instexi & (~iq_0_0_rjVld | iq_0_0_rjRdy) & (~iq_0_0_rkVld | iq_0_0_rkRdy);
    assign iq_0_1_req = iq_0_1_instexi & (~iq_0_1_rjVld | iq_0_1_rjRdy) & (~iq_0_1_rkVld | iq_0_1_rkRdy);
    assign iq_0_2_req = iq_0_2_instexi & (~iq_0_2_rjVld | iq_0_2_rjRdy) & (~iq_0_2_rkVld | iq_0_2_rkRdy);
    assign iq_0_3_req = iq_0_3_instexi & (~iq_0_3_rjVld | iq_0_3_rjRdy) & (~iq_0_3_rkVld | iq_0_3_rkRdy);
    assign iq_0_4_req = iq_0_4_instexi & (~iq_0_4_rjVld | iq_0_4_rjRdy) & (~iq_0_4_rkVld | iq_0_4_rkRdy);
    assign iq_1_0_req = iq_1_0_instexi & (~iq_1_0_rjVld | iq_1_0_rjRdy) & (~iq_1_0_rkVld | iq_1_0_rkRdy);
    assign iq_1_1_req = iq_1_1_instexi & (~iq_1_1_rjVld | iq_1_1_rjRdy) & (~iq_1_1_rkVld | iq_1_1_rkRdy);
    assign iq_1_2_req = iq_1_2_instexi & (~iq_1_2_rjVld | iq_1_2_rjRdy) & (~iq_1_2_rkVld | iq_1_2_rkRdy);
    assign iq_1_3_req = iq_1_3_instexi & (~iq_1_3_rjVld | iq_1_3_rjRdy) & (~iq_1_3_rkVld | iq_1_3_rkRdy);
    assign iq_1_4_req = iq_1_4_instexi & (~iq_1_4_rjVld | iq_1_4_rjRdy) & (~iq_1_4_rkVld | iq_1_4_rkRdy);
    assign iq_2_0_req = iq_2_0_instexi & (~iq_2_0_rjVld | iq_2_0_rjRdy) & (~iq_2_0_rkVld | iq_2_0_rkRdy);
    assign iq_2_1_req = iq_2_1_instexi & (~iq_2_1_rjVld | iq_2_1_rjRdy) & (~iq_2_1_rkVld | iq_2_1_rkRdy);
    assign iq_2_2_req = iq_2_2_instexi & (~iq_2_2_rjVld | iq_2_2_rjRdy) & (~iq_2_2_rkVld | iq_2_2_rkRdy);
    assign iq_2_3_req = iq_2_3_instexi & (~iq_2_3_rjVld | iq_2_3_rjRdy) & (~iq_2_3_rkVld | iq_2_3_rkRdy);
    assign iq_2_4_req = iq_2_4_instexi & (~iq_2_4_rjVld | iq_2_4_rjRdy) & (~iq_2_4_rkVld | iq_2_4_rkRdy);

    Recycle  Recycle_inst_IQ_0 (
    .valid_0(iq_0_0_valid),
    .valid_1(iq_0_1_valid),
    .valid_2(iq_0_2_valid),
    .valid_3(iq_0_3_valid),
    .valid_4(iq_0_4_valid),
    .exi_0(iq_0_0_instexi),
    .exi_1(iq_0_1_instexi),
    .exi_2(iq_0_2_instexi),
    .exi_3(iq_0_3_instexi),
    .exi_4(iq_0_4_instexi),
    .recycle_valid(recycle_valid_0),
    .recycle_bits(recycle_index_0)
  );

  Recycle  Recycle_inst_IQ_1 (
    .valid_0(iq_1_0_valid),
    .valid_1(iq_1_1_valid),
    .valid_2(iq_1_2_valid),
    .valid_3(iq_1_3_valid),
    .valid_4(iq_1_4_valid),
    .exi_0(iq_1_0_instexi),
    .exi_1(iq_1_1_instexi),
    .exi_2(iq_1_2_instexi),
    .exi_3(iq_1_3_instexi),
    .exi_4(iq_1_4_instexi),
    .recycle_valid(recycle_valid_1),
    .recycle_bits(recycle_index_1)
  );

  Recycle  Recycle_inst_IQ_2 (
    .valid_0(iq_2_0_valid),
    .valid_1(iq_2_1_valid),
    .valid_2(iq_2_2_valid),
    .valid_3(iq_2_3_valid),
    .valid_4(iq_2_4_valid),
    .exi_0(iq_2_0_instexi),
    .exi_1(iq_2_1_instexi),
    .exi_2(iq_2_2_instexi),
    .exi_3(iq_2_3_instexi),
    .exi_4(iq_2_4_instexi),
    .recycle_valid(recycle_valid_2),
    .recycle_bits(recycle_index_2)
  );
  
    arbitration  arbitration_IQ_0 (
    .clock(clock),
    .reset(reset),
    .flush(flush),
    .req_0(iq_0_0_req),
    .req_1(iq_0_1_req),
    .req_2(iq_0_2_req),
    .req_3(iq_0_3_req),
    .req_4(iq_0_4_req),
    .rdVld_0(iq_0_0_rdVld),
    .rdVld_1(iq_0_1_rdVld),
    .rdVld_2(iq_0_2_rdVld),
    .rdVld_3(iq_0_3_rdVld),
    .rdVld_4(iq_0_4_rdVld),

    .rob_idx_offset_0(iq_0_0_robIdx_offset),
    .rob_idx_offset_1(iq_0_1_robIdx_offset),
    .rob_idx_offset_2(iq_0_2_robIdx_offset),
    .rob_idx_offset_3(iq_0_3_robIdx_offset),
    .rob_idx_offset_4(iq_0_4_robIdx_offset),

    .rob_idx_qidx_0(iq_0_0_robIdx_qidx),
    .rob_idx_qidx_1(iq_0_1_robIdx_qidx),
    .rob_idx_qidx_2(iq_0_2_robIdx_qidx),
    .rob_idx_qidx_3(iq_0_3_robIdx_qidx),
    .rob_idx_qidx_4(iq_0_4_robIdx_qidx),
    .rob_idx_high_0(iq_0_0_robIdx_high),
    .rob_idx_high_1(iq_0_1_robIdx_high),
    .rob_idx_high_2(iq_0_2_robIdx_high),
    .rob_idx_high_3(iq_0_3_robIdx_high),
    .rob_idx_high_4(iq_0_4_robIdx_high),

    .prd_0(iq_0_0_prd),
    .prd_1(iq_0_1_prd),
    .prd_2(iq_0_2_prd),
    .prd_3(iq_0_3_prd),
    .prd_4(iq_0_4_prd),
    .wakeup_prd(wakebus_0_prd),
    .wakeup_lpv(wakebus_0_lpv),
    .select_item_idxOH(select_item_idxOH_0),
    .grant(grant_0)
  );

  arbitration  arbitration_IQ_1 (
    .clock(clock),
    .reset(reset),
    .flush(flush),
    .req_0(iq_1_0_req),
    .req_1(iq_1_1_req),
    .req_2(iq_1_2_req),
    .req_3(iq_1_3_req),
    .req_4(iq_1_4_req),
    .rdVld_0(iq_1_0_rdVld),
    .rdVld_1(iq_1_1_rdVld),
    .rdVld_2(iq_1_2_rdVld),
    .rdVld_3(iq_1_3_rdVld),
    .rdVld_4(iq_1_4_rdVld),

    .rob_idx_offset_0(iq_1_0_robIdx_offset),
    .rob_idx_offset_1(iq_1_1_robIdx_offset),
    .rob_idx_offset_2(iq_1_2_robIdx_offset),
    .rob_idx_offset_3(iq_1_3_robIdx_offset),
    .rob_idx_offset_4(iq_1_4_robIdx_offset),

    .rob_idx_qidx_0(iq_1_0_robIdx_qidx),
    .rob_idx_qidx_1(iq_1_1_robIdx_qidx),
    .rob_idx_qidx_2(iq_1_2_robIdx_qidx),
    .rob_idx_qidx_3(iq_1_3_robIdx_qidx),
    .rob_idx_qidx_4(iq_1_4_robIdx_qidx),
    .rob_idx_high_0(iq_1_0_robIdx_high),
    .rob_idx_high_1(iq_1_1_robIdx_high),
    .rob_idx_high_2(iq_1_2_robIdx_high),
    .rob_idx_high_3(iq_1_3_robIdx_high),
    .rob_idx_high_4(iq_1_4_robIdx_high),

    .prd_0(iq_1_0_prd),
    .prd_1(iq_1_1_prd),
    .prd_2(iq_1_2_prd),
    .prd_3(iq_1_3_prd),
    .prd_4(iq_1_4_prd),
    .wakeup_prd(wakebus_1_prd),
    .wakeup_lpv(wakebus_1_lpv),
    .select_item_idxOH(select_item_idxOH_1),
    .grant(grant_1)
  );

  arbitration  arbitration_IQ_2 (
    .clock(clock),
    .reset(reset),
    .flush(flush),
    .req_0(iq_2_0_req),
    .req_1(iq_2_1_req),
    .req_2(iq_2_2_req),
    .req_3(iq_2_3_req),
    .req_4(iq_2_4_req),
    .rdVld_0(iq_2_0_rdVld),
    .rdVld_1(iq_2_1_rdVld),
    .rdVld_2(iq_2_2_rdVld),
    .rdVld_3(iq_2_3_rdVld),
    .rdVld_4(iq_2_4_rdVld),

    .rob_idx_offset_0(iq_2_0_robIdx_offset),
    .rob_idx_offset_1(iq_2_1_robIdx_offset),
    .rob_idx_offset_2(iq_2_2_robIdx_offset),
    .rob_idx_offset_3(iq_2_3_robIdx_offset),
    .rob_idx_offset_4(iq_2_4_robIdx_offset),

    .rob_idx_qidx_0(iq_2_0_robIdx_qidx),
    .rob_idx_qidx_1(iq_2_1_robIdx_qidx),
    .rob_idx_qidx_2(iq_2_2_robIdx_qidx),
    .rob_idx_qidx_3(iq_2_3_robIdx_qidx),
    .rob_idx_qidx_4(iq_2_4_robIdx_qidx),
    .rob_idx_high_0(iq_2_0_robIdx_high),
    .rob_idx_high_1(iq_2_1_robIdx_high),
    .rob_idx_high_2(iq_2_2_robIdx_high),
    .rob_idx_high_3(iq_2_3_robIdx_high),
    .rob_idx_high_4(iq_2_4_robIdx_high),

    .prd_0(iq_2_0_prd),
    .prd_1(iq_2_1_prd),
    .prd_2(iq_2_2_prd),
    .prd_3(iq_2_3_prd),
    .prd_4(iq_2_4_prd),
    .wakeup_prd(wakebus_2_prd),
    .wakeup_lpv(wakebus_2_lpv),
    .select_item_idxOH(select_item_idxOH_2),
    .grant(grant_2)
  );
  


    FList  FList_inst (
    .clock(clock),
    .reset(reset),
    .flush(flush),
    .io_enq_0_valid(recycle_valid_0),
    .io_enq_0_bits(recycle_index_0),
    .io_enq_1_valid(recycle_valid_1),
    .io_enq_1_bits(recycle_index_1),
    .io_enq_2_valid(recycle_valid_2),
    .io_enq_2_bits(recycle_index_2),
    .alldeqvalid(alu_enq_ready),    //output connected
    .io_deq_0_ready(alu_enq_0_valid),    //input connected
    .io_deq_0_bits(alu_iq_index_0),    //output
    .io_deq_1_ready(alu_enq_1_valid),    //input connected
    .io_deq_1_bits(alu_iq_index_1),    //output
    .io_deq_2_ready(alu_enq_2_valid),    //input connected
    .io_deq_2_bits(alu_iq_index_2)    //output
  );

  assign alu_deq_0_valid = |grant_0;
  assign alu_deq_1_valid = |grant_1;
  assign alu_deq_2_valid = |grant_2;
  assign alu_deq_0_pc = {32{grant_0[0]}} & iq_0_0_pc |
                        {32{grant_0[1]}} & iq_0_1_pc |
                        {32{grant_0[2]}} & iq_0_2_pc |
                        {32{grant_0[3]}} & iq_0_3_pc |
                        {32{grant_0[4]}} & iq_0_4_pc;
  assign alu_deq_1_pc = {32{grant_1[0]}} & iq_1_0_pc |
                        {32{grant_1[1]}} & iq_1_1_pc |
                        {32{grant_1[2]}} & iq_1_2_pc |
                        {32{grant_1[3]}} & iq_1_3_pc |
                        {32{grant_1[4]}} & iq_1_4_pc;
  assign alu_deq_2_pc = {32{grant_2[0]}} & iq_2_0_pc |
                        {32{grant_2[1]}} & iq_2_1_pc |
                        {32{grant_2[2]}} & iq_2_2_pc |
                        {32{grant_2[3]}} & iq_2_3_pc |
                        {32{grant_2[4]}} & iq_2_4_pc;

  assign alu_deq_0_op = {22{grant_0[0]}} & iq_0_0_op |
                        {22{grant_0[1]}} & iq_0_1_op |
                        {22{grant_0[2]}} & iq_0_2_op |
                        {22{grant_0[3]}} & iq_0_3_op |
                        {22{grant_0[4]}} & iq_0_4_op;
  assign alu_deq_1_op = {22{grant_1[0]}} & iq_1_0_op |
                        {22{grant_1[1]}} & iq_1_1_op |
                        {22{grant_1[2]}} & iq_1_2_op |
                        {22{grant_1[3]}} & iq_1_3_op |
                        {22{grant_1[4]}} & iq_1_4_op;
  assign alu_deq_2_op = {22{grant_2[0]}} & iq_2_0_op |
                        {22{grant_2[1]}} & iq_2_1_op |
                        {22{grant_2[2]}} & iq_2_2_op |
                        {22{grant_2[3]}} & iq_2_3_op |
                        {22{grant_2[4]}} & iq_2_4_op;
  assign alu_deq_0_func = {`FUNC_WIDTH{grant_0[0]}} & iq_0_0_func |
                          {`FUNC_WIDTH{grant_0[1]}} & iq_0_1_func |
                          {`FUNC_WIDTH{grant_0[2]}} & iq_0_2_func |
                          {`FUNC_WIDTH{grant_0[3]}} & iq_0_3_func |
                          {`FUNC_WIDTH{grant_0[4]}} & iq_0_4_func;
  assign alu_deq_1_func = {`FUNC_WIDTH{grant_1[0]}} & iq_1_0_func |
                          {`FUNC_WIDTH{grant_1[1]}} & iq_1_1_func |
                          {`FUNC_WIDTH{grant_1[2]}} & iq_1_2_func |
                          {`FUNC_WIDTH{grant_1[3]}} & iq_1_3_func |
                          {`FUNC_WIDTH{grant_1[4]}} & iq_1_4_func;           
  assign alu_deq_2_func = {`FUNC_WIDTH{grant_2[0]}} & iq_2_0_func |
                          {`FUNC_WIDTH{grant_2[1]}} & iq_2_1_func |
                          {`FUNC_WIDTH{grant_2[2]}} & iq_2_2_func |
                          {`FUNC_WIDTH{grant_2[3]}} & iq_2_3_func |
                          {`FUNC_WIDTH{grant_2[4]}} & iq_2_4_func;                   
  assign alu_deq_0_imm = {32{grant_0[0]}} & iq_0_0_imm |
                         {32{grant_0[1]}} & iq_0_1_imm |
                         {32{grant_0[2]}} & iq_0_2_imm |
                         {32{grant_0[3]}} & iq_0_3_imm |
                         {32{grant_0[4]}} & iq_0_4_imm;                  
  assign alu_deq_1_imm = {32{grant_1[0]}} & iq_1_0_imm |
                         {32{grant_1[1]}} & iq_1_1_imm |
                         {32{grant_1[2]}} & iq_1_2_imm |
                         {32{grant_1[3]}} & iq_1_3_imm |
                         {32{grant_1[4]}} & iq_1_4_imm;                
  assign alu_deq_2_imm = {32{grant_2[0]}} & iq_2_0_imm |
                          {32{grant_2[1]}} & iq_2_1_imm |
                          {32{grant_2[2]}} & iq_2_2_imm |
                          {32{grant_2[3]}} & iq_2_3_imm |
                          {32{grant_2[4]}} & iq_2_4_imm;        
  assign alu_deq_0_prd =  {`Preg_FL_Width{grant_0[0]}} & iq_0_0_prd |
                          {`Preg_FL_Width{grant_0[1]}} & iq_0_1_prd |
                          {`Preg_FL_Width{grant_0[2]}} & iq_0_2_prd |
                          {`Preg_FL_Width{grant_0[3]}} & iq_0_3_prd |
                          {`Preg_FL_Width{grant_0[4]}} & iq_0_4_prd;    
  assign alu_deq_1_prd =  {`Preg_FL_Width{grant_1[0]}} & iq_1_0_prd |
                          {`Preg_FL_Width{grant_1[1]}} & iq_1_1_prd |
                          {`Preg_FL_Width{grant_1[2]}} & iq_1_2_prd |
                          {`Preg_FL_Width{grant_1[3]}} & iq_1_3_prd |
                          {`Preg_FL_Width{grant_1[4]}} & iq_1_4_prd;                        
  assign alu_deq_2_prd =  {`Preg_FL_Width{grant_2[0]}} & iq_2_0_prd |                          
                          {`Preg_FL_Width{grant_2[1]}} & iq_2_1_prd |
                          {`Preg_FL_Width{grant_2[2]}} & iq_2_2_prd |
                          {`Preg_FL_Width{grant_2[3]}} & iq_2_3_prd |
                          {`Preg_FL_Width{grant_2[4]}} & iq_2_4_prd;
  assign alu_deq_0_prj =  {`Preg_FL_Width{grant_0[0]}} & iq_0_0_prj |
                          {`Preg_FL_Width{grant_0[1]}} & iq_0_1_prj |
                          {`Preg_FL_Width{grant_0[2]}} & iq_0_2_prj |
                          {`Preg_FL_Width{grant_0[3]}} & iq_0_3_prj |
                          {`Preg_FL_Width{grant_0[4]}} & iq_0_4_prj;              
  assign alu_deq_1_prj =  {`Preg_FL_Width{grant_1[0]}} & iq_1_0_prj |
                          {`Preg_FL_Width{grant_1[1]}} & iq_1_1_prj |
                          {`Preg_FL_Width{grant_1[2]}} & iq_1_2_prj |
                          {`Preg_FL_Width{grant_1[3]}} & iq_1_3_prj |
                          {`Preg_FL_Width{grant_1[4]}} & iq_1_4_prj;           
  assign alu_deq_2_prj =  {`Preg_FL_Width{grant_2[0]}} & iq_2_0_prj |
                          {`Preg_FL_Width{grant_2[1]}} & iq_2_1_prj |
                          {`Preg_FL_Width{grant_2[2]}} & iq_2_2_prj |
                          {`Preg_FL_Width{grant_2[3]}} & iq_2_3_prj |
                          {`Preg_FL_Width{grant_2[4]}} & iq_2_4_prj;                  
  assign alu_deq_0_prk =  {`Preg_FL_Width{grant_0[0]}} & iq_0_0_prk |                
                          {`Preg_FL_Width{grant_0[1]}} & iq_0_1_prk |
                          {`Preg_FL_Width{grant_0[2]}} & iq_0_2_prk |
                          {`Preg_FL_Width{grant_0[3]}} & iq_0_3_prk |
                          {`Preg_FL_Width{grant_0[4]}} & iq_0_4_prk;                 
  assign alu_deq_1_prk =  {`Preg_FL_Width{grant_1[0]}} & iq_1_0_prk |        
                          {`Preg_FL_Width{grant_1[1]}} & iq_1_1_prk |
                          {`Preg_FL_Width{grant_1[2]}} & iq_1_2_prk |
                          {`Preg_FL_Width{grant_1[3]}} & iq_1_3_prk |
                          {`Preg_FL_Width{grant_1[4]}} & iq_1_4_prk;                
  assign alu_deq_2_prk =  {`Preg_FL_Width{grant_2[0]}} & iq_2_0_prk |
                          {`Preg_FL_Width{grant_2[1]}} & iq_2_1_prk |
                          {`Preg_FL_Width{grant_2[2]}} & iq_2_2_prk |
                          {`Preg_FL_Width{grant_2[3]}} & iq_2_3_prk |
                          {`Preg_FL_Width{grant_2[4]}} & iq_2_4_prk;                 
  assign alu_deq_0_rdVld = {grant_0[0]} & iq_0_0_rdVld |
                            {grant_0[1]} & iq_0_1_rdVld |
                            {grant_0[2]} & iq_0_2_rdVld |
                            {grant_0[3]} & iq_0_3_rdVld |
                            {grant_0[4]} & iq_0_4_rdVld;
  assign alu_deq_1_rdVld = {grant_1[0]} & iq_1_0_rdVld |
                            {grant_1[1]} & iq_1_1_rdVld |
                            {grant_1[2]} & iq_1_2_rdVld |
                            {grant_1[3]} & iq_1_3_rdVld |
                            {grant_1[4]} & iq_1_4_rdVld;  
  assign alu_deq_2_rdVld = {grant_2[0]} & iq_2_0_rdVld |
                            {grant_2[1]} & iq_2_1_rdVld |
                            {grant_2[2]} & iq_2_2_rdVld |
                            {grant_2[3]} & iq_2_3_rdVld |
                            {grant_2[4]} & iq_2_4_rdVld;                  

  // assign alu_deq_0_bdbIdx_offset = {6{grant_0[0]}} & iq_0_0_bdbIdx_offset |
  //                                  {6{grant_0[1]}} & iq_0_1_bdbIdx_offset |
  //                                  {6{grant_0[2]}} & iq_0_2_bdbIdx_offset |
  //                                  {6{grant_0[3]}} & iq_0_3_bdbIdx_offset |
  //                                  {6{grant_0[4]}} & iq_0_4_bdbIdx_offset;

  // assign alu_deq_1_bdbIdx_offset = {6{grant_1[0]}} & iq_1_0_bdbIdx_offset |
  //                                  {6{grant_1[1]}} & iq_1_1_bdbIdx_offset |
  //                                  {6{grant_1[2]}} & iq_1_2_bdbIdx_offset |
  //                                  {6{grant_1[3]}} & iq_1_3_bdbIdx_offset |
  //                                  {6{grant_1[4]}} & iq_1_4_bdbIdx_offset;
  // assign alu_deq_2_bdbIdx_offset = {6{grant_2[0]}} & iq_2_0_bdbIdx_offset |
  //                                  {6{grant_2[1]}} & iq_2_1_bdbIdx_offset |
  //                                  {6{grant_2[2]}} & iq_2_2_bdbIdx_offset |
  //                                  {6{grant_2[3]}} & iq_2_3_bdbIdx_offset |
  //                                  {6{grant_2[4]}} & iq_2_4_bdbIdx_offset;
  // assign alu_deq_0_bdbIdx_qidx = {3{grant_0[0]}} & iq_0_0_bdbIdx_qidx |
  //                                 {3{grant_0[1]}} & iq_0_1_bdbIdx_qidx |
  //                                 {3{grant_0[2]}} & iq_0_2_bdbIdx_qidx |
  //                                 {3{grant_0[3]}} & iq_0_3_bdbIdx_qidx |
  //                                 {3{grant_0[4]}} & iq_0_4_bdbIdx_qidx;                         
  // assign alu_deq_1_bdbIdx_qidx = {3{grant_1[0]}} & iq_1_0_bdbIdx_qidx |
  //                                 {3{grant_1[1]}} & iq_1_1_bdbIdx_qidx |
  //                                 {3{grant_1[2]}} & iq_1_2_bdbIdx_qidx |
  //                                 {3{grant_1[3]}} & iq_1_3_bdbIdx_qidx |
  //                                 {3{grant_1[4]}} & iq_1_4_bdbIdx_qidx;
  // assign alu_deq_2_bdbIdx_qidx = {3{grant_2[0]}} & iq_2_0_bdbIdx_qidx |
  //                                 {3{grant_2[1]}} & iq_2_1_bdbIdx_qidx |
  //                                 {3{grant_2[2]}} & iq_2_2_bdbIdx_qidx |
  //                                 {3{grant_2[3]}} & iq_2_3_bdbIdx_qidx |
  //                                 {3{grant_2[4]}} & iq_2_4_bdbIdx_qidx;
assign alu_deq_0_robIdx_offset = {14{grant_0[0]}} & iq_0_0_robIdx_offset |
                                   {14{grant_0[1]}} & iq_0_1_robIdx_offset |
                                   {14{grant_0[2]}} & iq_0_2_robIdx_offset |
                                   {14{grant_0[3]}} & iq_0_3_robIdx_offset |
                                   {14{grant_0[4]}} & iq_0_4_robIdx_offset;
  assign alu_deq_1_robIdx_offset = {14{grant_1[0]}} & iq_1_0_robIdx_offset |
                                   {14{grant_1[1]}} & iq_1_1_robIdx_offset |
                                   {14{grant_1[2]}} & iq_1_2_robIdx_offset |
                                   {14{grant_1[3]}} & iq_1_3_robIdx_offset |
                                   {14{grant_1[4]}} & iq_1_4_robIdx_offset;
  assign alu_deq_2_robIdx_offset = {14{grant_2[0]}} & iq_2_0_robIdx_offset |
                                   {14{grant_2[1]}} & iq_2_1_robIdx_offset |
                                   {14{grant_2[2]}} & iq_2_2_robIdx_offset |
                                   {14{grant_2[3]}} & iq_2_3_robIdx_offset |
                                   {14{grant_2[4]}} & iq_2_4_robIdx_offset;
 assign alu_deq_0_robIdx_qidx = {3{grant_0[0]}} & iq_0_0_robIdx_qidx |
                                  {3{grant_0[1]}} & iq_0_1_robIdx_qidx |
                                  {3{grant_0[2]}} & iq_0_2_robIdx_qidx |
                                  {3{grant_0[3]}} & iq_0_3_robIdx_qidx |
                                  {3{grant_0[4]}} & iq_0_4_robIdx_qidx;                         
  assign alu_deq_1_robIdx_qidx = {3{grant_1[0]}} & iq_1_0_robIdx_qidx |
                                  {3{grant_1[1]}} & iq_1_1_robIdx_qidx |
                                  {3{grant_1[2]}} & iq_1_2_robIdx_qidx |
                                  {3{grant_1[3]}} & iq_1_3_robIdx_qidx |
                                  {3{grant_1[4]}} & iq_1_4_robIdx_qidx;

  assign alu_deq_2_robIdx_qidx = {3{grant_2[0]}} & iq_2_0_robIdx_qidx |
                                  {3{grant_2[1]}} & iq_2_1_robIdx_qidx |
                                  {3{grant_2[2]}} & iq_2_2_robIdx_qidx |
                                  {3{grant_2[3]}} & iq_2_3_robIdx_qidx |
                                  {3{grant_2[4]}} & iq_2_4_robIdx_qidx;

assign alu_deq_0_prjlpv = {3{grant_0[0]}} & iq_0_0_prjlpv |
                          {3{grant_0[1]}} & iq_0_1_prjlpv |
                          {3{grant_0[2]}} & iq_0_2_prjlpv |
                          {3{grant_0[3]}} & iq_0_3_prjlpv |
                          {3{grant_0[4]}} & iq_0_4_prjlpv;              
  assign alu_deq_1_prjlpv = {3{grant_1[0]}} & iq_1_0_prjlpv |
                          {3{grant_1[1]}} & iq_1_1_prjlpv |
                          {3{grant_1[2]}} & iq_1_2_prjlpv |
                          {3{grant_1[3]}} & iq_1_3_prjlpv |
                          {3{grant_1[4]}} & iq_1_4_prjlpv;           
  assign alu_deq_2_prjlpv = {3{grant_2[0]}} & iq_2_0_prjlpv |
                          {3{grant_2[1]}} & iq_2_1_prjlpv |
                          {3{grant_2[2]}} & iq_2_2_prjlpv |
                          {3{grant_2[3]}} & iq_2_3_prjlpv |
                          {3{grant_2[4]}} & iq_2_4_prjlpv;
  assign alu_deq_0_prklpv = {3{grant_0[0]}} & iq_0_0_prklpv |
                          {3{grant_0[1]}} & iq_0_1_prklpv |
                          {3{grant_0[2]}} & iq_0_2_prklpv |
                          {3{grant_0[3]}} & iq_0_3_prklpv |
                          {3{grant_0[4]}} & iq_0_4_prklpv;  
  assign alu_deq_1_prklpv = {3{grant_1[0]}} & iq_1_0_prklpv |
                          {3{grant_1[1]}} & iq_1_1_prklpv |
                          {3{grant_1[2]}} & iq_1_2_prklpv |
                          {3{grant_1[3]}} & iq_1_3_prklpv |
                          {3{grant_1[4]}} & iq_1_4_prklpv;
  assign alu_deq_2_prklpv = {3{grant_2[0]}} & iq_2_0_prklpv |
                          {3{grant_2[1]}} & iq_2_1_prklpv |
                          {3{grant_2[2]}} & iq_2_2_prklpv |
                          {3{grant_2[3]}} & iq_2_3_prklpv |
                          {3{grant_2[4]}} & iq_2_4_prklpv;
  

endmodule
