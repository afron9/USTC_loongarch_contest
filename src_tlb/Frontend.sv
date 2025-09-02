`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/17 08:51:26
// Design Name: 
// Module Name: Frontend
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
module Frontend(

// priv signals
input logic llbit,
input logic [1:0] plv,

// general signals
input logic clock,
input logic reset,
input logic flush_npc, // flush from backend
input logic [31:0] br_dest, // branch destination


// cache signals
input logic r_cache_valid,
// TODO:添加tlb异常端口
input logic tlb_excep_valid,
input logic [`EXCEPT_WIDTH-1:0] tlb_excep,
input logic icache_miss_0,
input logic icache_miss_1,
input logic icache_miss_2,
input logic icache_miss_3,
input logic icache_miss_4,
input logic [31:0] inst_0,
input logic [31:0] inst_1,
input logic [31:0] inst_2,
input logic [31:0] inst_3,
output logic [31:0] pc,
output logic stall_fq,
output logic flush_pre,
output logic inst_req,
input  logic handling_cacop,

// dispatch signals
input logic dis_stall,
output logic [31:0] io_pc_0,
output logic [31:0] io_pc_1,
output logic [31:0] io_pc_2,

output logic [21:0] io_op_0,
output logic [21:0] io_op_1,
output logic [21:0] io_op_2,

output logic [`FUNC_WIDTH-1:0] io_func_0,
output logic [`FUNC_WIDTH-1:0] io_func_1,
output logic [`FUNC_WIDTH-1:0] io_func_2,

output logic [31:0] io_imm_0,
output logic [31:0] io_imm_1,
output logic [31:0] io_imm_2,

output logic io_rdVld_0,
output logic io_rdVld_1,
output logic io_rdVld_2,

output logic [4:0] io_rd_0,
output logic [4:0] io_rd_1,
output logic [4:0] io_rd_2,

output logic [`Preg_FL_Width-1:0] io_prd_0,
output logic [`Preg_FL_Width-1:0] io_prd_1,
output logic [`Preg_FL_Width-1:0] io_prd_2,

output logic [`Preg_FL_Width-1:0] io_pprd_0,
output logic [`Preg_FL_Width-1:0] io_pprd_1,
output logic [`Preg_FL_Width-1:0] io_pprd_2,

output logic io_rjVld_0,
output logic io_rjVld_1,
output logic io_rjVld_2,

output logic io_rkVld_0,
output logic io_rkVld_1,
output logic io_rkVld_2,

output logic [`Preg_FL_Width-1:0] io_prk_0,
output logic [`Preg_FL_Width-1:0] io_prk_1,
output logic [`Preg_FL_Width-1:0] io_prk_2,

output logic [`Preg_FL_Width-1:0] io_prj_0,
output logic [`Preg_FL_Width-1:0] io_prj_1,
output logic [`Preg_FL_Width-1:0] io_prj_2,

output logic [31:0] predicted_nextpc_0,
output logic [31:0] predicted_nextpc_1,
output logic [31:0] predicted_nextpc_2,

output logic [`EXCEPT_WIDTH-1:0] exception_0,
output logic [`EXCEPT_WIDTH-1:0] exception_1,
output logic [`EXCEPT_WIDTH-1:0] exception_2,

output logic [31:0] io_badv_0,
output logic [31:0] io_badv_1,
output logic [31:0] io_badv_2,

output logic [31:0] io_inst_0,
output logic [31:0] io_inst_1,
output logic [31:0] io_inst_2,

output logic io_deq_valid_0_select,
output logic io_deq_valid_1_select,
output logic io_deq_valid_2_select,

// signals related to commit
input logic fl_enq_valid_0,
input logic fl_enq_valid_1,

input logic [`Preg_FL_Width-1:0] fl_enq_bits_0,
input logic [`Preg_FL_Width-1:0] fl_enq_bits_1,

input logic cmt_rdVld_0,
input logic cmt_rdVld_1,
input logic [4:0] cmt_rd_0,
input logic [4:0] cmt_rd_1,
input logic [`Preg_FL_Width-1:0] cmt_prd_0,
input logic [`Preg_FL_Width-1:0] cmt_prd_1,
input logic cmt_srat_flush,
input logic cmt_fl_flush,
input logic cmt_fq_flush

  ,
    input [31:0] cmt_btb_jumpTgt,
    input [31:0] cmt_pc,
    input cmt_flush,
    input [1:0] cmt_predType,
    input cmt_jumpEn,
    output logic [1:0] io_jumpType_0,
    output logic [1:0] io_jumpType_1,
    output logic [1:0] io_jumpType_2,

    output logic [31:0] io_jumpTgt_0,
    output logic [31:0] io_jumpTgt_1,
    output logic [31:0] io_jumpTgt_2

    `ifdef DIFFTEST_EN
    ,
    output logic [6:0]reg_logic[0:31]
    `endif


    );
    // tlb exception instructions
    logic [31:0] inst_0_true;
    assign inst_0_true = {32{tlb_excep_valid}} & {25'h1ffffff,tlb_excep} | {32{~tlb_excep_valid}} & inst_0;

   


   
    logic [31:0] pre_dest;
    logic [31:0] npc;

    logic flush;
    logic [31:0] pc_out_1;
    logic [31:0] pc_out_2;
    assign flush = flush_npc | flush_pre;



    wire[31:0]npc_pr;
    wire npc_flush;

    logic [31:0] btb_jumpTgt_0;
    logic [31:0] btb_jumpTgt_1;
    logic [31:0] btb_jumpTgt_2;
    logic [31:0] btb_jumpTgt_3;

    logic [31:0] btb_jumpTgt_0_T1;
    logic [31:0] btb_jumpTgt_1_T1;
    logic [31:0] btb_jumpTgt_2_T1;
    logic [31:0] btb_jumpTgt_3_T1;

    logic [31:0] btb_jumpTgt_0_T2;
    logic [31:0] btb_jumpTgt_1_T2;
    logic [31:0] btb_jumpTgt_2_T2;
    logic [31:0] btb_jumpTgt_3_T2;

    logic [31:0] btb_jumpTgt_0_T3;
    logic [31:0] btb_jumpTgt_1_T3;
    logic [31:0] btb_jumpTgt_2_T3;
    logic [31:0] btb_jumpTgt_3_T3;

    logic [31:0] btb_jumpTgt_0_out;
    logic [31:0] btb_jumpTgt_1_out;
    logic [31:0] btb_jumpTgt_2_out;
    logic [31:0] btb_jumpTgt_3_out;

    logic [3:0] pc_validMask;
    logic [3:0] pc_validMask_T1;
    logic [3:0] pc_validMask_T2;
    logic [3:0] pc_validMask_T3;
    logic pd_gs_isBr_0;
    logic pd_gs_isBr_1;
    logic pd_gs_isBr_2;
    logic pd_gs_isBr_3;
    logic pd_gs_jumpEn_0;
    logic pd_gs_jumpEn_1;
    logic pd_gs_jumpEn_2;
    logic pd_gs_jumpEn_3;
    logic [1:0] pd_ras_predType;
    logic [31:0] pd_ras_pc;
    logic pd_flush;





    predict  predict_inst (
    .clk(clock),
    .rst(reset),
    .pc(npc),
    .btb_jumpTgt_0(btb_jumpTgt_0),
    .btb_jumpTgt_1(btb_jumpTgt_1),
    .btb_jumpTgt_2(btb_jumpTgt_2),
    .btb_jumpTgt_3(btb_jumpTgt_3),
    .pc_validMask(pc_validMask),
    .npc_flush(npc_flush),
    .npc_pr(npc_pr),
    .pd_gs_isBr_0(pd_gs_isBr_0),
    .pd_gs_isBr_1(pd_gs_isBr_1),
    .pd_gs_isBr_2(pd_gs_isBr_2),
    .pd_gs_isBr_3(pd_gs_isBr_3),
    .pd_gs_jumpEn_0(pd_gs_jumpEn_0),
    .pd_gs_jumpEn_1(pd_gs_jumpEn_1),
    .pd_gs_jumpEn_2(pd_gs_jumpEn_2),
    .pd_gs_jumpEn_3(pd_gs_jumpEn_3),
    .pd_ras_predType(pd_ras_predType),
    .pd_ras_pc(pd_ras_pc),
    .pd_flush(pd_flush),
    .cmt_btb_jumpTgt(cmt_btb_jumpTgt),
    .cmt_pc(cmt_pc),
    .cmt_flush(cmt_flush),
    .cmt_predType(cmt_predType),
    .cmt_jumpEn(cmt_jumpEn),
    .Stall(stall_fq)
  );
    

    fronted_back  fronted_back_inst (
    .llbit(llbit),
    .plv(plv),

    .clock(clock),
    .reset(reset),
    .r_cache_valid(r_cache_valid),
    .miss(icache_miss_0),
    .flush(flush_npc),


    .pc(pc_out_2),
    .inst_0(inst_0_true),
    .inst_1(inst_1),
    .inst_2(inst_2),
    .inst_3(inst_3),
    .tlb_excep_valid(tlb_excep_valid),   // TODO:添加tlb异常端口，同时处理Inst
    // TODO:添加tlb异常端口，同时处理Inst


    .flush_pre(flush_pre),      //output
    .pre_dest(pre_dest),        //output 


    .stall_fq(stall_fq),        //output
    .dis_stall(dis_stall),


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


    .io_prd_0(io_prd_0),
    .io_prd_1(io_prd_1),
    .io_prd_2(io_prd_2),


    .io_pprd_0(io_pprd_0),
    .io_pprd_1(io_pprd_1),
    .io_pprd_2(io_pprd_2),


    .io_rjVld_0(io_rjVld_0),
    .io_rjVld_1(io_rjVld_1),
    .io_rjVld_2(io_rjVld_2),


    .io_rkVld_0(io_rkVld_0),
    .io_rkVld_1(io_rkVld_1),
    .io_rkVld_2(io_rkVld_2),


    .io_prk_0(io_prk_0),
    .io_prk_1(io_prk_1),
    .io_prk_2(io_prk_2),


    .io_prj_0(io_prj_0),
    .io_prj_1(io_prj_1),
    .io_prj_2(io_prj_2),


    .predicted_nextpc_0(predicted_nextpc_0),
    .predicted_nextpc_1(predicted_nextpc_1),
    .predicted_nextpc_2(predicted_nextpc_2),


    .exception_0(exception_0),
    .exception_1(exception_1),
    .exception_2(exception_2),

    .io_badv_0(io_badv_0),
    .io_badv_1(io_badv_1),
    .io_badv_2(io_badv_2),

    .io_inst_0(io_inst_0),
    .io_inst_1(io_inst_1),
    .io_inst_2(io_inst_2),


    .io_deq_valid_0(io_deq_valid_0_select),
    .io_deq_valid_1(io_deq_valid_1_select),
    .io_deq_valid_2(io_deq_valid_2_select),


    .fl_enq_valid_0(fl_enq_valid_0),
    .fl_enq_valid_1(fl_enq_valid_1),


    .fl_enq_bits_0(fl_enq_bits_0),
    .fl_enq_bits_1(fl_enq_bits_1),


    .cmt_rdVld_0(cmt_rdVld_0),          //input
    .cmt_rdVld_1(cmt_rdVld_1),          //input
    .cmt_rd_0(cmt_rd_0),                //input
    .cmt_rd_1(cmt_rd_1),                //input
    .cmt_prd_0(cmt_prd_0),              //input
    .cmt_prd_1(cmt_prd_1),              //input
    .cmt_srat_flush(cmt_srat_flush),              //input
    .cmt_fl_flush(cmt_fl_flush),
    .cmt_fq_flush(cmt_fq_flush)

    ,
    .btb_jumpTgt_0(btb_jumpTgt_0_out),
    .btb_jumpTgt_1(btb_jumpTgt_1_out),
    .btb_jumpTgt_2(btb_jumpTgt_2_out),
    .btb_jumpTgt_3(btb_jumpTgt_3_out),
    .pc_validMask(pc_validMask_T3),

    .pd_gs_isBr_0(pd_gs_isBr_0),
    .pd_gs_isBr_1(pd_gs_isBr_1),
    .pd_gs_isBr_2(pd_gs_isBr_2),
    .pd_gs_isBr_3(pd_gs_isBr_3),
    .pd_gs_jumpEn_0(pd_gs_jumpEn_0),
    .pd_gs_jumpEn_1(pd_gs_jumpEn_1),
    .pd_gs_jumpEn_2(pd_gs_jumpEn_2),
    .pd_gs_jumpEn_3(pd_gs_jumpEn_3),

    .pd_ras_predType(pd_ras_predType),
    .pd_ras_pc(pd_ras_pc),
    // output [31:0] pd_ras_returnOffset,
    .pd_flush(pd_flush),

    .io_jumpType_0(io_jumpType_0),
    .io_jumpType_1(io_jumpType_1),
    .io_jumpType_2(io_jumpType_2),

    .io_jumpTgt_0(io_jumpTgt_0),
    .io_jumpTgt_1(io_jumpTgt_1),
    .io_jumpTgt_2(io_jumpTgt_2)

    `ifdef DIFFTEST_EN
    ,
    .reg_logic(reg_logic)
    `endif
  );


  npc # (
    .initial_addr_next(32'h1c000010)
  )
  npc_inst (
    .clk(clock),
    .reset(reset),
    .handling_cacop(handling_cacop),
    .stall(stall_fq),
    .miss(icache_miss_1),
    .br_dest(br_dest),
    .pre_dest(pre_dest),
    .flush_br(flush_npc),
    .flush_pre(flush_pre),
    .npc(npc)
    ,
    .npc_pr(npc_pr),
    .pd_predType(pd_ras_predType),
    .npc_flush(npc_flush)
    // .npc_flush(1'b0)
  );

  pc # (
    .initial_addr(32'h1c000000)
  )
  pc_inst (
    .clk(clock),
    .reset(reset),
    .handling_cacop(handling_cacop),
    .npc(npc),
    .stall(stall_fq),
    .flush(flush),
    .miss(icache_miss_2),
    .pc(pc),
    .inst_req(inst_req)
    ,
    
    .btb_jumpTgt_0(btb_jumpTgt_0),
    .btb_jumpTgt_1(btb_jumpTgt_1),
    .btb_jumpTgt_2(btb_jumpTgt_2),
    .btb_jumpTgt_3(btb_jumpTgt_3),
    .btb_jumpTgt_0_out(btb_jumpTgt_0_T1),
    .btb_jumpTgt_1_out(btb_jumpTgt_1_T1),
    .btb_jumpTgt_2_out(btb_jumpTgt_2_T1),
    .btb_jumpTgt_3_out(btb_jumpTgt_3_T1),
    .pc_validMask(pc_validMask),
    .pc_validMask_out(pc_validMask_T1)
  );

  pc1  pc1_inst (
    .clk(clock),
    .reset(reset),
    .handling_cacop(handling_cacop),
    .pc_in(pc),
    .stall(stall_fq),
    .flush(flush),
    .miss(icache_miss_3),
    .pc_out(pc_out_1)
        ,
    
    .btb_jumpTgt_0(btb_jumpTgt_0_T1),
    .btb_jumpTgt_1(btb_jumpTgt_1_T1),
    .btb_jumpTgt_2(btb_jumpTgt_2_T1),
    .btb_jumpTgt_3(btb_jumpTgt_3_T1),
    .btb_jumpTgt_0_out(btb_jumpTgt_0_T2),
    .btb_jumpTgt_1_out(btb_jumpTgt_1_T2),
    .btb_jumpTgt_2_out(btb_jumpTgt_2_T2),
    .btb_jumpTgt_3_out(btb_jumpTgt_3_T2),
    .pc_validMask(pc_validMask_T1),
    .pc_validMask_out(pc_validMask_T2)
  );

  
  pc1  pc1_inst_1 (
    .clk(clock),
    .reset(reset),
    .handling_cacop(handling_cacop),
    .pc_in(pc_out_1),
    .stall(stall_fq),
    .flush(flush),
    .miss(icache_miss_4),  
    .pc_out(pc_out_2)

    ,
    .btb_jumpTgt_0(btb_jumpTgt_0_T2),
    .btb_jumpTgt_1(btb_jumpTgt_1_T2),
    .btb_jumpTgt_2(btb_jumpTgt_2_T2),
    .btb_jumpTgt_3(btb_jumpTgt_3_T2),
    .btb_jumpTgt_0_out(btb_jumpTgt_0_T3),
    .btb_jumpTgt_1_out(btb_jumpTgt_1_T3),
    .btb_jumpTgt_2_out(btb_jumpTgt_2_T3),
    .btb_jumpTgt_3_out(btb_jumpTgt_3_T3),
    .pc_validMask(pc_validMask_T2),
    .pc_validMask_out(pc_validMask_T3)
  );


  always @(*) begin
    case (pc_out_2[3:2])
      2'b00: begin
        btb_jumpTgt_0_out = btb_jumpTgt_0_T3;
        btb_jumpTgt_1_out = btb_jumpTgt_1_T3;
        btb_jumpTgt_2_out = btb_jumpTgt_2_T3;
        btb_jumpTgt_3_out = btb_jumpTgt_3_T3;
      end
      2'b01: begin
        btb_jumpTgt_0_out = 32'b0;
        btb_jumpTgt_1_out = btb_jumpTgt_0_T3;
        btb_jumpTgt_2_out = btb_jumpTgt_1_T3;
        btb_jumpTgt_3_out = btb_jumpTgt_2_T3;
      end
      2'b10: begin
        btb_jumpTgt_0_out = 32'b0;
        btb_jumpTgt_1_out = 32'b0;
        btb_jumpTgt_2_out = btb_jumpTgt_0_T3;
        btb_jumpTgt_3_out = btb_jumpTgt_1_T3;
      end
      2'b11: begin
        btb_jumpTgt_0_out = 32'b0;
        btb_jumpTgt_1_out = 32'b0;
        btb_jumpTgt_2_out = 32'b0;
        btb_jumpTgt_3_out = btb_jumpTgt_0_T3;
      end
      default: begin
        btb_jumpTgt_0_out = 32'b0;
        btb_jumpTgt_1_out = 32'b0;
        btb_jumpTgt_2_out = 32'b0;
        btb_jumpTgt_3_out = 32'b0;
      end
    endcase
  end
endmodule
