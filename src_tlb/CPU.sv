`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/17 09:22:41
// Design Name: 
// Module Name: CPU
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

module CPU(
    input logic clock,
    input logic reset,
    input logic [7:0] intrpt,

    //AXI inferface
    output logic [3:0]   arid,
    output logic [31:0]  araddr,
    output logic [7:0]   arlen,
    output logic [2:0]   arsize,
    output logic [1:0]   arburst,
    output logic [1:0]   arlock,
    output logic [3:0]   arcache,
    output logic [2:0]   arprot,
    output logic         arvalid,
    input  logic         arready,
    //读数据通道
    input  logic [3:0]   rid,
    input  logic [31:0]  rdata,
    input  logic [1:0]   rresp,
    input  logic         rlast,
    input  logic         rvalid,
    output logic         rready,
    //写地址通道
    output logic [3:0]   awid,
    output logic [31:0]  awaddr,
    output logic [7:0]   awlen,
    output logic [2:0]   awsize,
    output logic [1:0]   awburst,
    output logic [1:0]   awlock,
    output logic [3:0]   awcache,
    output logic [2:0]   awprot,
    output logic         awvalid,
    input  logic         awready,
    //写数据通道
    output logic [3:0]   wid,
    output logic [31:0]  wdata,
    output logic [3:0]   wstrb,
    output logic         wlast,
    output logic         wvalid,
    input  logic         wready,
    //写响应通道
    input  logic [3:0]   bid,
    input  logic [1:0]   bresp,
    input  logic         bvalid,
    output logic         bready,

    // debug signals
    output logic [31:0] debug0_wb_pc,
    output logic [31:0] debug1_wb_pc,
    output logic [4:0] debug0_wb_rf_wnum,
    output logic [4:0] debug1_wb_rf_wnum,
    output logic [31:0] debug0_wb_rf_wdata,
    output logic [31:0] debug1_wb_rf_wdata,
    output logic debug0_wb_rf_wen,
    output logic debug1_wb_rf_wen,
    output logic debug0_valid,
    output logic debug1_valid,
    output logic [21:0] debug0_wb_op,
    output logic [21:0] debug1_wb_op,
    output logic [`FUNC_WIDTH-1:0] debug0_wb_func,
    output logic [`FUNC_WIDTH-1:0] debug1_wb_func,
    output logic [31:0] debug0_wb_inst,
    output logic [31:0] debug1_wb_inst

      `ifdef DIFFTEST_EN
      ,
    output inst_valid_diff,
    output cnt_inst_diff,
    output [63:0]timer_64_diff,

    output inst_ld_en_diff,
    output [31:0]ld_paddr_diff,
    output [31:0]ld_vaddr_diff,
    output inst_st_en_diff,
    output [31:0]st_paddr_diff,
    output [31:0]st_vaddr_diff,
    output [31:0]st_data_diff,
    
    output csr_rstat_en_diff,
    output [31:0]csr_data_diff,
    output excp_flush_diff,
    output ertn_flush_diff,
    output tlbfill_en_diff,
    output [31:0]ws_csr_ecode_diff,
    output [31:0]rand_index_diff,

    output [31:0] csr_crmd_diff_0,
    output [31:0] csr_prmd_diff_0,
    output [31:0] csr_ecfg_diff_0,
    output [31:0] csr_estat_diff_0,
    output [31:0] csr_era_diff_0,
    output [31:0] csr_badv_diff_0,
    output [31:0] csr_eentry_diff_0,
    output [31:0] csr_tlbidx_diff_0,
    output [31:0] csr_tlbehi_diff_0,
    output [31:0] csr_tlbelo0_diff_0,
    output [31:0] csr_tlbelo1_diff_0,
    output [31:0] csr_asid_diff_0,
    output [31:0] csr_pgdl_diff_0,
    output [31:0] csr_pgdh_diff_0,
    output [31:0] csr_save0_diff_0,
    output [31:0] csr_save1_diff_0,
    output [31:0] csr_save2_diff_0,
    output [31:0] csr_save3_diff_0,
    output [31:0] csr_tid_diff_0,
    output [31:0] csr_tcfg_diff_0,
    output [31:0] csr_tval_diff_0,
    output [31:0] csr_ticlr_diff_0,
    output [31:0] csr_llbctl_diff_0,
    output [31:0] csr_tlbrentry_diff_0,
    output [31:0] csr_dmw0_diff_0,
    output [31:0] csr_dmw1_diff_0,
    output logic [6:0]reg_logic[0:31],
    output logic [31:0] pregs[0:67],
    output time_jumpEn,
    output csr_rstat,
    output excp_valid,
    output [31:0] exceptionPC,
    output [31:0] exceptioninst,

  output logic ld_en_0,
  output logic ld_en_1,
  output logic [31:0] ld_vaddr_0,
  output logic [31:0] ld_vaddr_1,
  output logic [31:0] ld_paddr_0,
  output logic [31:0] ld_paddr_1
    `endif
  );
    logic llbit;
    logic [1:0] plv;
    logic interrupt_en;
    logic stall_fq;
    assign interrupt_en = |(intrpt);
    logic time_jumpEn;  //TODO:

    // fte_dsp signals
    logic dis_stall_reg;
    logic fte_dsp_inst_valid_0;
    logic fte_dsp_inst_valid_1;
    logic fte_dsp_inst_valid_2;

    logic [31:0] io_pc_0;
    logic [31:0] io_pc_1;
    logic [31:0] io_pc_2;

    logic [21:0] io_op_0;
    logic [21:0] io_op_1;
    logic [21:0] io_op_2;

    logic [31:0] io_inst_0;
    logic [31:0] io_inst_1;
    logic [31:0] io_inst_2;

    logic [`FUNC_WIDTH-1:0] io_func_0;
    logic [`FUNC_WIDTH-1:0] io_func_1;
    logic [`FUNC_WIDTH-1:0] io_func_2;

    logic [31:0] io_imm_0;
    logic [31:0] io_imm_1;
    logic [31:0] io_imm_2;

    logic io_rdVld_0;
    logic io_rdVld_1;
    logic io_rdVld_2;

    logic [4:0] io_rd_0;
    logic [4:0] io_rd_1;
    logic [4:0] io_rd_2;

    logic [`Preg_FL_Width-1:0] io_prd_0;
    logic [`Preg_FL_Width-1:0] io_prd_1;
    logic [`Preg_FL_Width-1:0] io_prd_2;


    logic [`Preg_FL_Width-1:0] io_pprd_0;
    logic [`Preg_FL_Width-1:0] io_pprd_1;
    logic [`Preg_FL_Width-1:0] io_pprd_2;

    logic io_rjVld_0;
    logic io_rjVld_1;
    logic io_rjVld_2;

    logic io_rkVld_0;
    logic io_rkVld_1;
    logic io_rkVld_2;

    logic [`Preg_FL_Width-1:0] io_prk_0;
    logic [`Preg_FL_Width-1:0] io_prk_1;
    logic [`Preg_FL_Width-1:0] io_prk_2;

    logic [`Preg_FL_Width-1:0] io_prj_0;
    logic [`Preg_FL_Width-1:0] io_prj_1;
    logic [`Preg_FL_Width-1:0] io_prj_2;

    logic [31:0] predicted_nextpc_0;
    logic [31:0] predicted_nextpc_1;
    logic [31:0] predicted_nextpc_2;

    logic [31:0] io_badv_0;
    logic [31:0] io_badv_1;
    logic [31:0] io_badv_2;

    logic [`EXCEPT_WIDTH-1:0] exception_0;
    logic [`EXCEPT_WIDTH-1:0] exception_1;
    logic [`EXCEPT_WIDTH-1:0] exception_2;

    // priv signals
    logic has_int;
    logic [31:0] eentry;
    logic [63:0] timer_64;
    logic [31:0] timer_tid;
    logic llbit_set;
    logic handling_cacop;
    logic [5:0] ecode_cmt;
    logic [8:0] esubcode_cmt;
    logic [31:0] era_cmt;
    logic [31:0] era_jump;
    logic ertn_cmt;
    logic [31:0] dmw0_out;
    logic [31:0] dmw1_out;
    logic [1:0] datf_out;
    logic [1:0] datm_out;

    // free list signals
    logic fte_rnm_fList_enq_0_valid;
    logic [`Preg_FL_Width-1:0] fte_rnm_fList_enq_0_bits;
    logic fte_rnm_fList_enq_1_valid;
    logic [`Preg_FL_Width-1:0] fte_rnm_fList_enq_1_bits;
  

    // srat signals
    logic fte_rnm_srat_rdVld_0;
    logic fte_rnm_srat_rdVld_1;
    logic [`Preg_FL_Width-1:0] fte_rnm_srat_prd_0;
    logic [`Preg_FL_Width-1:0] fte_rnm_srat_prd_1;
    logic [4:0] fte_rnm_srat_rd_0;
    logic [4:0] fte_rnm_srat_rd_1;

    assign debug0_wb_rf_wnum = fte_rnm_srat_rd_0;
    assign debug1_wb_rf_wnum = fte_rnm_srat_rd_1;
    assign debug0_wb_rf_wen = fte_rnm_srat_rdVld_0;
    assign debug1_wb_rf_wen = fte_rnm_srat_rdVld_1;


    // fetch queue signals
    logic fte_fq_flush;

    // dsp_bke signals
    logic alu_ready;
    logic mul_ready;
    logic branch_ready;
    logic ld_st_ready;
    logic alu_0_req;
    logic alu_1_req;
    logic alu_2_req;
    logic mul_0_req;
    logic mul_1_req;
    logic mul_2_req;
    logic branch_0_req;
    logic branch_1_req;
    logic branch_2_req;
    logic ld_st_0_req;
    logic ld_st_1_req;
    logic ld_st_2_req;

    logic [31:0] dsp_bke_pc_0;
    logic [31:0] dsp_bke_pc_1;
    logic [31:0] dsp_bke_pc_2;

    logic [21:0] dsp_bke_op_0;
    logic [21:0] dsp_bke_op_1;
    logic [21:0] dsp_bke_op_2;

    logic [`FUNC_WIDTH-1:0] dsp_bke_func_0;
    logic [`FUNC_WIDTH-1:0] dsp_bke_func_1;
    logic [`FUNC_WIDTH-1:0] dsp_bke_func_2;

    logic [31:0] dsp_bke_imm_0;
    logic [31:0] dsp_bke_imm_1;
    logic [31:0] dsp_bke_imm_2;

    logic dsp_bke_rjVld_0;
    logic dsp_bke_rjVld_1;
    logic dsp_bke_rjVld_2;

    logic dsp_bke_rdVld_0;
    logic dsp_bke_rdVld_1;
    logic dsp_bke_rdVld_2;

    logic [`Preg_FL_Width-1:0] dsp_bke_prj_0;
    logic [`Preg_FL_Width-1:0] dsp_bke_prj_1;
    logic [`Preg_FL_Width-1:0] dsp_bke_prj_2;

    logic [`Preg_FL_Width-1:0] dsp_bke_prk_0;
    logic [`Preg_FL_Width-1:0] dsp_bke_prk_1;
    logic [`Preg_FL_Width-1:0] dsp_bke_prk_2;

    logic dsp_bke_rkVld_0;
    logic dsp_bke_rkVld_1;
    logic dsp_bke_rkVld_2;

    logic [`Preg_FL_Width-1:0] dsp_bke_prd_0;
    logic [`Preg_FL_Width-1:0] dsp_bke_prd_1;
    logic [`Preg_FL_Width-1:0] dsp_bke_prd_2;

    logic [`Preg_FL_Width-1:0] wakebus_0_prd;
    logic [2:0] wakebus_0_lpv;
    logic [`Preg_FL_Width-1:0] wakebus_1_prd;
    logic [2:0] wakebus_1_lpv;
    logic [`Preg_FL_Width-1:0] wakebus_2_prd;
    logic [2:0] wakebus_2_lpv;
    logic [`Preg_FL_Width-1:0] wakebus_3_prd;
    logic [2:0] wakebus_3_lpv;
    logic [`Preg_FL_Width-1:0] wakebus_4_prd;
    logic [`Preg_FL_Width-1:0] wakebus_5_prd;

    logic prj_0_ready;
    logic prj_1_ready;
    logic prj_2_ready;
    logic prk_0_ready;
    logic prk_1_ready;
    logic prk_2_ready;
    logic [2:0] prj_0_lpv;
    logic [2:0] prj_1_lpv;
    logic [2:0] prj_2_lpv;
    logic [2:0] prk_0_lpv;
    logic [2:0] prk_1_lpv;
    logic [2:0] prk_2_lpv;

    // cmt_dsp signals
    logic ROB_stall;
    logic BDB_stall;
    logic rob_enq_ready;
    logic bdb_enq_ready;

    logic cmt_0_valid;
    logic cmt_1_valid;
    logic cmt_2_valid;
    
    logic cmt_bdb_0_valid;
    logic cmt_bdb_1_valid;
    logic cmt_bdb_2_valid;

    logic [31:0] dsp_cmt_pc_0;
    logic [31:0] dsp_cmt_pc_1;
    logic [31:0] dsp_cmt_pc_2;

    logic [21:0] dsp_cmt_op_0;
    logic [21:0] dsp_cmt_op_1;
    logic [21:0] dsp_cmt_op_2;

    logic [`FUNC_WIDTH-1:0] dsp_cmt_func_0;
    logic [`FUNC_WIDTH-1:0] dsp_cmt_func_1;
    logic [`FUNC_WIDTH-1:0] dsp_cmt_func_2;

    logic [31:0] dsp_cmt_imm_0;
    logic [31:0] dsp_cmt_imm_1;
    logic [31:0] dsp_cmt_imm_2;

    logic dsp_cmt_rdVld_0;
    logic dsp_cmt_rdVld_1;
    logic dsp_cmt_rdVld_2;

    logic [`Preg_FL_Width-1:0] dsp_cmt_prj_0;
    logic [`Preg_FL_Width-1:0] dsp_cmt_prj_1;
    logic [`Preg_FL_Width-1:0] dsp_cmt_prj_2;

    logic [`Preg_FL_Width-1:0] dsp_cmt_prk_0;
    logic [`Preg_FL_Width-1:0] dsp_cmt_prk_1;
    logic [`Preg_FL_Width-1:0] dsp_cmt_prk_2;

    logic [`Preg_FL_Width-1:0] dsp_cmt_prd_0;
    logic [`Preg_FL_Width-1:0] dsp_cmt_prd_1;
    logic [`Preg_FL_Width-1:0] dsp_cmt_prd_2;

    logic [`EXCEPT_WIDTH-1:0] dsp_cmt_except_0;
    logic [`EXCEPT_WIDTH-1:0] dsp_cmt_except_1;
    logic [`EXCEPT_WIDTH-1:0] dsp_cmt_except_2;

    logic [31:0] dsp_cmt_bdb_offset_0;  //TODO:
    logic [31:0] dsp_cmt_bdb_offset_1;  //TODO:
    logic [31:0] dsp_cmt_bdb_offset_2;  //TODO:

    logic [`Preg_FL_Width-1:0] dsp_cmt_pprd_0;
    logic [`Preg_FL_Width-1:0] dsp_cmt_pprd_1;
    logic [`Preg_FL_Width-1:0] dsp_cmt_pprd_2;

    logic [4:0] dsp_cmt_rd_0;
    logic [4:0] dsp_cmt_rd_1;
    logic [4:0] dsp_cmt_rd_2;

    logic [31:0] dsp_cmt_badv_0;
    logic [31:0] dsp_cmt_badv_1;
    logic [31:0] dsp_cmt_badv_2;

    logic [31:0] dsp_cmt_inst_0;
    logic [31:0] dsp_cmt_inst_1;
    logic [31:0] dsp_cmt_inst_2;
    assign ROB_stall = ~rob_enq_ready;
    assign BDB_stall = ~bdb_enq_ready;

    // cmt_bke signals
    logic [13:0] dsp_bke_robIdx_offset_0;   //TODO:
    logic [13:0] dsp_bke_robIdx_offset_1;   //TODO:
    logic [13:0] dsp_bke_robIdx_offset_2;   //TODO:

    logic [2:0] dsp_bke_robIdx_qidx_0;
    logic [2:0] dsp_bke_robIdx_qidx_1;
    logic [2:0] dsp_bke_robIdx_qidx_2;

    logic dsp_bke_robIdx_high_0;
    logic dsp_bke_robIdx_high_1;
    logic dsp_bke_robIdx_high_2;

    //logic cmt_badv_wen;

    logic [5:0] dsp_bke_bdbIdx_offset_0;
    logic [5:0] dsp_bke_bdbIdx_offset_1;
    logic [5:0] dsp_bke_bdbIdx_offset_2;

    logic [2:0] dsp_bke_bdbIdx_qidx_0;
    logic [2:0] dsp_bke_bdbIdx_qidx_1;
    logic [2:0] dsp_bke_bdbIdx_qidx_2;

    logic [13:0] cmt_robIdx_offset_0;
    logic [13:0] cmt_robIdx_offset_1;
    logic [13:0] cmt_robIdx_offset_2;
    logic [13:0] cmt_robIdx_offset_3;
    logic [13:0] cmt_robIdx_offset_4;
    logic [13:0] cmt_robIdx_offset_5;
    logic [2:0] cmt_robIdx_qidx_0;
    logic [2:0] cmt_robIdx_qidx_1;
    logic [2:0] cmt_robIdx_qidx_2;
    logic [2:0] cmt_robIdx_qidx_3;
    logic [2:0] cmt_robIdx_qidx_4;
    logic [2:0] cmt_robIdx_qidx_5;
    logic cmt_wen_0;
    logic cmt_wen_1;
    logic cmt_wen_2;
    logic cmt_wen_3;
    logic cmt_wen_4;
    logic cmt_wen_5;
    logic cmt_wdata_complete_0;
    logic cmt_wdata_complete_1;
    logic cmt_wdata_complete_2;
    logic cmt_wdata_complete_3;
    logic cmt_wdata_complete_4;
    logic cmt_wdata_complete_5;
    logic cmt_wdata_nxtCmtEn_0;
    logic cmt_wdata_nxtCmtEn_1;
    logic cmt_wdata_nxtCmtEn_2;
    logic cmt_wdata_nxtCmtEn_3;
    logic cmt_wdata_nxtCmtEn_4;
    logic cmt_wdata_nxtCmtEn_5;
    logic [`EXCEPT_WIDTH-1:0] cmt_wdata_except_5;
    logic [`Preg_FL_Width-1:0] cmt_rf_prj_6;
    logic [`Preg_FL_Width-1:0] cmt_rf_prk_6;
    logic [`Preg_FL_Width-1:0] cmt_rf_prd_6;
    logic cmt_rf_rdVld_6;
    logic [31:0] cmt_rf_prjdata_6;
    logic [31:0] cmt_rf_prkdata_6;
    logic [31:0] cmt_rf_prddata_6;
    logic cmt_pass_mul;
    logic cmt_pass_ls;

    // cmt_bke branch signals
    logic [5:0] rf_bdb_ridx_offset;
    logic [2:0] rf_bdb_ridx_qidx;
    logic [31:0] rf_bdb_rdata_offset;
    logic [5:0] cmt_bdb_widx_offset_3;
    logic [2:0] cmt_bdb_widx_qidx_3;
    logic [31:0] cmt_bdb_wdata_offset_3;
    logic cmt_bdb_wdata_jumpEn_3;
    logic cmt_bdb_wdata_predFail_3;
    logic cmt_bdb_wen_3;
  
    // dcache signals
    logic dcache_miss_0;
    logic dcache_miss_1;
    logic stfulln;
    logic drdata_valid;
    logic [31:0] drdata;
    logic [31:0] vaddr;
    logic [31:0] dwdata;
    logic rply;
    logic [21:0] mem_op;
    logic [`FUNC_WIDTH-1:0] mem_func;
    logic [13:0] mem_robIdx_offset;
    logic [2:0] mem_robIdx_qidx;
    logic mem_islatest;
    logic mem_valid;
    logic [`EXCEPT_WIDTH-1:0] mem_except;
    logic st_finish;
    logic bke_sb_stCmt;
    logic [13:0] bke_deq_st_offset;
    logic [2:0] bke_deq_st_qidx;
    `ifdef  DIFFTEST_EN
    logic [31:0] badv_in;
    `endif
    //logic badv_enable;
    logic [31:0] cmt_badv_5;


    // csr signals
    logic [13:0] csr_idx;
    logic [31:0] csr_wdata;
    logic csr_wen;
    logic [31:0] csr_rdata;
    logic badv_wen;
    logic [31:0] badv_wdata;

    // flush signals
    logic dsp_flush;
    logic fte_rnm_srat_flush;
    logic fte_rnm_fList_flush;
    logic excp_flush;
    logic bke_sb_flush;
    logic fte_npc_flush;
    logic bke_flush_0;
    logic bke_flush_1;
    logic bke_flush_2;
    logic bke_flush_3;
    logic bke_flush_4;
    logic bke_flush_5;
    logic flush_pre;
    logic flush_frontend;
    assign flush_frontend = flush_pre | fte_npc_flush;

  // branch signals
    logic [31:0] fte_npc_jumpTgt;

    // icache signals
    logic r_cache_valid;
    logic icache_miss_0;
    logic icache_miss_1;
    logic icache_miss_2;
    logic icache_miss_3;
    logic icache_miss_4;
    logic [31:0] inst_0;
    logic [31:0] inst_1;
    logic [31:0] inst_2;
    logic [31:0] inst_3;
    logic [31:0] pc;
    logic inst_req;

    logic [13:0] cpucfg_addr0;
    logic [31:0] cpucfg_data0;
    logic [13:0] cpucfg_addr1;
    logic [31:0] cpucfg_data1;
    logic [13:0] cpucfg_addr2;
    logic [31:0] cpucfg_data2;

    logic [31:0] cmt_btb_jumpTgt;
    logic [31:0] cmt_pc;
    logic cmt_flush_;
    logic [1:0] cmt_predType;
    logic cmt_jumpEn;
    logic [1:0] io_jumpType_0;
    logic [1:0] io_jumpType_1;
    logic [1:0] io_jumpType_2;

    logic [31:0] io_jumpTgt_0;
    logic [31:0] io_jumpTgt_1;
    logic [31:0] io_jumpTgt_2;

    logic [1:0] dsp_cmt_predType_0;
    logic [1:0] dsp_cmt_predType_1;
    logic [1:0] dsp_cmt_predType_2;

    logic asid_change;
    logic [9:0] asid_asid;
    // logic [31:0] asid_in;
    logic pg_out;
    logic da_out;

    // tlb signals
    logic tlb_instr_valid;
    logic [4:0] invtlb_op;
    logic tlb_excep_valid;
    logic [`EXCEPT_WIDTH-1:0] tlb_excep;
    logic [18:0] vppn_out;

    logic [31:0] TLBIDX;
    logic [31:0] TLBELO1;
    logic [31:0] TLBELO2;
    logic [5:0] ESTATE_Ecode;

    logic [31:0] TLBIDX_data;
    logic [31:0] TLBEHI_data;
    logic [31:0] TLBELO0_data;
    logic [31:0] TLBELO1_data;

    logic [9:0] ASID_data;
    logic tlbrd;

    logic [4:0] rand_index;
    logic tlbsrch_found;
    logic tlbsrch;
    logic [3:0] match_entry_tlbsrch;

    logic [31:0] tlbrentry_out;
    logic excp_tlbrefill;
    logic [18:0] excp_tlb_vppn;
    logic excp_tlb;

    csr_reg  csr_reg_inst (
    .clk(clock),
    .rst(reset),

    .rd_addr(csr_idx),
    .wr_addr(csr_idx),
    .wr_data(csr_wdata),
    .csr_wr_en(csr_wen),
    .rd_data(csr_rdata),

    .tlbidx_in(TLBIDX_data),
    .tlbrd_en(tlbrd),

    .eentry_out(eentry),
    .era_out(era_jump),
    .timer_64_out(timer_64),
    .tid_out(timer_tid),
    .llbit_out(llbit),

    // .lladdr_out(),
    // .ctag_out(),
    .asid_out(asid_asid),
    .vppn_out(vppn_out),
    // .tlbehi_out(),//
    .tlbelo0_out(TLBELO1),
    .tlbelo1_out(TLBELO2),
    .tlbidx_out(TLBIDX),
    .rand_index(rand_index),
    .dmw0_out(dmw0_out),
    .dmw1_out(dmw1_out),
    .tlbrentry_out(tlbrentry_out),//

    .plv_out(plv),
    .ecode_out(ESTATE_Ecode),
    .datf_out(datf_out),
    .datm_out(datm_out),
    .pg_out(pg_out),
    .da_out(da_out),
    .excp_flush(excp_flush),
    .excp_tlbrefill(excp_tlbrefill),

    .ertn(ertn_cmt),
    .ecode_in(ecode_cmt),
    .esubcode_in(esubcode_cmt),
    .era_in(era_cmt),

    .badv_error_in(badv_wen),
    .badv_addr_in(badv_wdata),
    .llbit_set_in(llbit_set),

    .cpucfg_addr0(cpucfg_addr0),
    .cpucfg_data0(cpucfg_data0),
    .cpucfg_addr1(cpucfg_addr1),
    .cpucfg_data1(cpucfg_data1),
    .cpucfg_addr2(cpucfg_addr2),
    .cpucfg_data2(cpucfg_data2),
    
    .tlbsrch_in(tlbsrch),
    .tlbsrch_found(tlbsrch_found),
    .tlbsrch_index(match_entry_tlbsrch),
    .tlbehi_in(TLBEHI_data),
    .excp_tlb_vppn(excp_tlb_vppn),
    .excp_tlb(excp_tlb),
    .tlbelo0_in(TLBELO0_data),
    .tlbelo1_in(TLBELO1_data),
    .asid_in(ASID_data),

    .interrupt_en(interrupt_en),
    .interrupt(intrpt),
    .asid_change(asid_change),
    // .is_privileged(is_privileged),
    .has_int(has_int)

    `ifdef DIFFTEST_EN
    ,
    .rand_index_diff(rand_index_diff),
    .csr_ecfg_diff_0(csr_ecfg_diff_0),
    .csr_estat_diff_0(csr_estat_diff_0),
    .csr_crmd_diff_0(csr_crmd_diff_0),
    .csr_era_diff_0(csr_era_diff_0),
    .csr_badv_diff_0(csr_badv_diff_0),
    .csr_eentry_diff_0(csr_eentry_diff_0),
    .csr_tlbidx_diff_0(csr_tlbidx_diff_0),
    .csr_prmd_diff_0(csr_prmd_diff_0),
    .csr_tlbehi_diff_0(csr_tlbehi_diff_0),
    .csr_tlbelo0_diff_0(csr_tlbelo0_diff_0),
    .csr_tlbelo1_diff_0(csr_tlbelo1_diff_0),
    .csr_asid_diff_0(csr_asid_diff_0),
    .csr_pgdl_diff_0(csr_pgdl_diff_0),
    .csr_pgdh_diff_0(csr_pgdh_diff_0),
    .csr_save0_diff_0(csr_save0_diff_0),
    .csr_save1_diff_0(csr_save1_diff_0),
    .csr_save2_diff_0(csr_save2_diff_0),
    .csr_save3_diff_0(csr_save3_diff_0),
    .csr_tid_diff_0(csr_tid_diff_0),
    .csr_tcfg_diff_0(csr_tcfg_diff_0),
    .csr_tval_diff_0(csr_tval_diff_0),
    .csr_ticlr_diff_0(csr_ticlr_diff_0),
    .csr_llbctl_diff_0(csr_llbctl_diff_0),
    .csr_tlbrentry_diff_0(csr_tlbrentry_diff_0),
    .csr_dmw0_diff_0(csr_dmw0_diff_0),
    .csr_dmw1_diff_0(csr_dmw1_diff_0)
    `endif
  );
    

    Frontend  Frontend_inst (

    // priv signals
        .llbit(llbit),  //y
        .plv(plv),      //y

    // general signals
        .clock(clock),  //y
        .reset(reset),  //y

    // branch signals
        .flush_npc(fte_npc_flush),  //y
        .br_dest(fte_npc_jumpTgt),  //y

    // cache signals
        .r_cache_valid(r_cache_valid),
        .tlb_excep_valid(tlb_excep_valid),
        .tlb_excep(tlb_excep),
        .icache_miss_0(icache_miss_0),
        .icache_miss_1(icache_miss_1),
        .icache_miss_2(icache_miss_2),
        .icache_miss_3(icache_miss_3),
        .icache_miss_4(icache_miss_4),
        .inst_0(inst_0),
        .inst_1(inst_1),
        .inst_2(inst_2),
        .inst_3(inst_3),
        .pc(pc),    //output
        .stall_fq(stall_fq),  //y
        .flush_pre(flush_pre),  //y
        .inst_req(inst_req),  //y
        .handling_cacop(handling_cacop_i),

    // dispatch signals
        .dis_stall(dis_stall_reg),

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

        .io_deq_valid_0_select(fte_dsp_inst_valid_0),
        .io_deq_valid_1_select(fte_dsp_inst_valid_1),
        .io_deq_valid_2_select(fte_dsp_inst_valid_2),

        // commit signals
        .fl_enq_valid_0(fte_rnm_fList_enq_0_valid),
        .fl_enq_valid_1(fte_rnm_fList_enq_1_valid),

        .fl_enq_bits_0(fte_rnm_fList_enq_0_bits),
        .fl_enq_bits_1(fte_rnm_fList_enq_1_bits),


        
        .cmt_rdVld_0(fte_rnm_srat_rdVld_0),
        .cmt_rdVld_1(fte_rnm_srat_rdVld_1),
        .cmt_rd_0(fte_rnm_srat_rd_0),
        .cmt_rd_1(fte_rnm_srat_rd_1),
        .cmt_prd_0(fte_rnm_srat_prd_0),
        .cmt_prd_1(fte_rnm_srat_prd_1),
        .cmt_srat_flush(fte_rnm_srat_flush),
        .cmt_fl_flush(fte_rnm_fList_flush),
        .cmt_fq_flush(fte_fq_flush)

        ,

        .io_jumpType_0(io_jumpType_0),
        .io_jumpType_1(io_jumpType_1),
        .io_jumpType_2(io_jumpType_2),

        .io_jumpTgt_0(io_jumpTgt_0),
        .io_jumpTgt_1(io_jumpTgt_1),
        .io_jumpTgt_2(io_jumpTgt_2),

        .cmt_btb_jumpTgt(cmt_btb_jumpTgt),
        .cmt_pc(cmt_pc),
        .cmt_flush(cmt_flush_),
        .cmt_predType(cmt_predType),
        .cmt_jumpEn(cmt_jumpEn)

        `ifdef DIFFTEST_EN
        ,
        .reg_logic(reg_logic)
        `endif
      );


      Dispatcher  Dispatcher_inst (

    // general signals
    .clock(clock),  //y
    .reset(reset),  //y
    .flush(dsp_flush),  //y

    // frontend signals
    .inst_valid_0(fte_dsp_inst_valid_0),  //y
    .inst_valid_1(fte_dsp_inst_valid_1),  //y
    .inst_valid_2(fte_dsp_inst_valid_2),  //y

    .io_pc_0(io_pc_0),  //y
    .io_pc_1(io_pc_1),  //y
    .io_pc_2(io_pc_2),  //y

    .io_op_0(io_op_0),  //y
    .io_op_1(io_op_1),  //y
    .io_op_2(io_op_2),  //y

    .io_func_0(io_func_0),  //y
    .io_func_1(io_func_1),  //y
    .io_func_2(io_func_2),  //y

    .io_imm_0(io_imm_0),    //y
    .io_imm_1(io_imm_1),    //y
    .io_imm_2(io_imm_2),    //y

    .io_rdVld_0(io_rdVld_0),    //y
    .io_rdVld_1(io_rdVld_1),    //y
    .io_rdVld_2(io_rdVld_2),    //y

    .io_rd_0(io_rd_0),  //y
    .io_rd_1(io_rd_1),  //y
    .io_rd_2(io_rd_2),  //y

    .io_preg_0(io_prd_0),   //y
    .io_preg_1(io_prd_1),   //y
    .io_preg_2(io_prd_2),   //y

    .io_Opreg_0(io_pprd_0), //y
    .io_Opreg_1(io_pprd_1), //y
    .io_Opreg_2(io_pprd_2), //y

    .io_rjVld_0(io_rjVld_0),    //y
    .io_rjVld_1(io_rjVld_1),    //y
    .io_rjVld_2(io_rjVld_2),    //y
    .dis_stall_reg(dis_stall_reg),  //y
    .io_prj_0(io_prj_0),    //y
    .io_prj_1(io_prj_1),    //y
    .io_prj_2(io_prj_2),    //y
    .io_rkVld_0(io_rkVld_0),    //y
    .io_rkVld_1(io_rkVld_1),    //y
    .io_rkVld_2(io_rkVld_2),    //y
    .io_prk_0(io_prk_0),    //y
    .io_prk_1(io_prk_1),    //y
    .io_prk_2(io_prk_2),    //y
    .io_except_0(exception_0),  //y
    .io_except_1(exception_1),  //y
    .io_except_2(exception_2),  //y


    .io_bdb_offset_0(predicted_nextpc_0),   //y
    .io_bdb_offset_1(predicted_nextpc_1),   //y
    .io_bdb_offset_2(predicted_nextpc_2),   //y

    .io_badv_0(io_badv_0),  //y
    .io_badv_1(io_badv_1),  //y
    .io_badv_2(io_badv_2),  //y

    .io_inst_0(io_inst_0),  //y
    .io_inst_1(io_inst_1),  //y
    .io_inst_2(io_inst_2),  //y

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

    .dsp_bke_prk_0(dsp_bke_prk_0),
    .dsp_bke_prk_1(dsp_bke_prk_1),
    .dsp_bke_prk_2(dsp_bke_prk_2),

    .dsp_bke_rkVld_0(dsp_bke_rkVld_0),
    .dsp_bke_rkVld_1(dsp_bke_rkVld_1),
    .dsp_bke_rkVld_2(dsp_bke_rkVld_2),

    .dsp_bke_prd_0(dsp_bke_prd_0),
    .dsp_bke_prd_1(dsp_bke_prd_1),
    .dsp_bke_prd_2(dsp_bke_prd_2),


    .ROB_stall(ROB_stall),
    .BDB_stall(BDB_stall),

    .cmt_0_valid(cmt_0_valid),
    .cmt_1_valid(cmt_1_valid),
    .cmt_2_valid(cmt_2_valid),

    .cmt_bdb_0_valid(cmt_bdb_0_valid),
    .cmt_bdb_1_valid(cmt_bdb_1_valid),
    .cmt_bdb_2_valid(cmt_bdb_2_valid),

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


    .wakeBus_0_prd(wakebus_0_prd),
    .wakeBus_0_lpv(wakebus_0_lpv),
    .wakeBus_1_prd(wakebus_1_prd),
    .wakeBus_1_lpv(wakebus_1_lpv),
    .wakeBus_2_prd(wakebus_2_prd),
    .wakeBus_2_lpv(wakebus_2_lpv),
    .wakeBus_3_prd(wakebus_3_prd),
    .wakeBus_3_lpv(wakebus_3_lpv),
    .wakeBus_4_prd(wakebus_4_prd),
    .wakeBus_4_lpv(3'b0),
    .wakeBus_5_prd(wakebus_5_prd),
    .wakeBus_5_lpv(3'b0),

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
    .prk_2_lpv(prk_2_lpv)

    ,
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

`ifdef DIFFTEST_EN
  logic [31:0] bke_rob_wdata_5_vaddr;
  `endif

  backend  backend_inst (
    .clock(clock),
    .reset(reset),
    .bke_flush_0(bke_flush_0),
    .bke_flush_1(bke_flush_1),
    .bke_flush_2(bke_flush_2),
    .bke_flush_3(bke_flush_3),
    .bke_flush_4(bke_flush_4),
    .bke_flush_5(bke_flush_5),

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

    .dsp_bke_rdVld_0(dsp_bke_rdVld_0),
    .dsp_bke_rdVld_1(dsp_bke_rdVld_1),
    .dsp_bke_rdVld_2(dsp_bke_rdVld_2),

    .dsp_bke_rjVld_0(dsp_bke_rjVld_0),
    .dsp_bke_rjVld_1(dsp_bke_rjVld_1),
    .dsp_bke_rjVld_2(dsp_bke_rjVld_2),

    .dsp_bke_prj_0(dsp_bke_prj_0),
    .dsp_bke_prj_1(dsp_bke_prj_1),
    .dsp_bke_prj_2(dsp_bke_prj_2),

    .dsp_bke_prk_0(dsp_bke_prk_0),
    .dsp_bke_prk_1(dsp_bke_prk_1),
    .dsp_bke_prk_2(dsp_bke_prk_2),

    .dsp_bke_rkVld_0(dsp_bke_rkVld_0),
    .dsp_bke_rkVld_1(dsp_bke_rkVld_1),
    .dsp_bke_rkVld_2(dsp_bke_rkVld_2),

    .dsp_bke_prd_0(dsp_bke_prd_0),
    .dsp_bke_prd_1(dsp_bke_prd_1),
    .dsp_bke_prd_2(dsp_bke_prd_2),

    .prj_0_ready(prj_0_ready),
    .prj_1_ready(prj_1_ready),
    .prj_2_ready(prj_2_ready),
    .prk_0_ready(prk_0_ready),
    .prk_1_ready(prk_1_ready),
    .prk_2_ready(prk_2_ready),
    .prj_0_lpv(prj_0_lpv),
    .prj_1_lpv(prj_1_lpv),
    .prj_2_lpv(prj_2_lpv),
    .prk_0_lpv(prk_0_lpv),
    .prk_1_lpv(prk_1_lpv),
    .prk_2_lpv(prk_2_lpv),

    .dsp_bke_robIdx_offset_0(dsp_bke_robIdx_offset_0),
    .dsp_bke_robIdx_offset_1(dsp_bke_robIdx_offset_1),
    .dsp_bke_robIdx_offset_2(dsp_bke_robIdx_offset_2),
    .dsp_bke_robIdx_qidx_0(dsp_bke_robIdx_qidx_0),
    .dsp_bke_robIdx_qidx_1(dsp_bke_robIdx_qidx_1),
    .dsp_bke_robIdx_qidx_2(dsp_bke_robIdx_qidx_2),
    .dsp_bke_robIdx_high_0(dsp_bke_robIdx_high_0),
    .dsp_bke_robIdx_high_1(dsp_bke_robIdx_high_1),
    .dsp_bke_robIdx_high_2(dsp_bke_robIdx_high_2),
    
    .dsp_bke_bdbIdx_offset_0(dsp_bke_bdbIdx_offset_0),
    .dsp_bke_bdbIdx_offset_1(dsp_bke_bdbIdx_offset_1),
    .dsp_bke_bdbIdx_offset_2(dsp_bke_bdbIdx_offset_2),
    .dsp_bke_bdbIdx_qidx_0(dsp_bke_bdbIdx_qidx_0),
    .dsp_bke_bdbIdx_qidx_1(dsp_bke_bdbIdx_qidx_1),
    .dsp_bke_bdbIdx_qidx_2(dsp_bke_bdbIdx_qidx_2),

    .cpucfg_addr0(cpucfg_addr0),
    .cpucfg_data0(cpucfg_data0),
    .cpucfg_addr1(cpucfg_addr1),
    .cpucfg_data1(cpucfg_data1),
    .cpucfg_addr2(cpucfg_addr2),
    .cpucfg_data2(cpucfg_data2),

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

    // commit signals
    .cmt_robIdx_offset_0(cmt_robIdx_offset_0),
    .cmt_robIdx_offset_1(cmt_robIdx_offset_1),
    .cmt_robIdx_offset_2(cmt_robIdx_offset_2),
    .cmt_robIdx_offset_3(cmt_robIdx_offset_3),
    .cmt_robIdx_offset_4(cmt_robIdx_offset_4),
    .cmt_robIdx_offset_5(cmt_robIdx_offset_5),
    .cmt_robIdx_qidx_0(cmt_robIdx_qidx_0),
    .cmt_robIdx_qidx_1(cmt_robIdx_qidx_1),
    .cmt_robIdx_qidx_2(cmt_robIdx_qidx_2),
    .cmt_robIdx_qidx_3(cmt_robIdx_qidx_3),
    .cmt_robIdx_qidx_4(cmt_robIdx_qidx_4),
    .cmt_robIdx_qidx_5(cmt_robIdx_qidx_5),
    .cmt_wen_0(cmt_wen_0),
    .cmt_wen_1(cmt_wen_1),
    .cmt_wen_2(cmt_wen_2),
    .cmt_wen_3(cmt_wen_3),
    .cmt_wen_4(cmt_wen_4),
    .cmt_wen_5(cmt_wen_5),
    .cmt_wdata_complete_0(cmt_wdata_complete_0),
    .cmt_wdata_complete_1(cmt_wdata_complete_1),
    .cmt_wdata_complete_2(cmt_wdata_complete_2),
    .cmt_wdata_complete_3(cmt_wdata_complete_3),
    .cmt_wdata_complete_4(cmt_wdata_complete_4),
    .cmt_wdata_complete_5(cmt_wdata_complete_5),
    .cmt_wdata_nxtCmtEn_0(cmt_wdata_nxtCmtEn_0),
    .cmt_wdata_nxtCmtEn_1(cmt_wdata_nxtCmtEn_1),
    .cmt_wdata_nxtCmtEn_2(cmt_wdata_nxtCmtEn_2),
    .cmt_wdata_nxtCmtEn_3(cmt_wdata_nxtCmtEn_3),
    .cmt_wdata_nxtCmtEn_4(cmt_wdata_nxtCmtEn_4),
    .cmt_wdata_nxtCmtEn_5(cmt_wdata_nxtCmtEn_5),
    .cmt_except_5(cmt_wdata_except_5),
    .cmt_badv_5(cmt_badv_5),
    // .cmt_badv_wen(cmt_badv_wen),
    .cmt_pass_mul(cmt_pass_mul),
    .cmt_pass_ls(cmt_pass_ls),
    .cmt_rf_prj_6(cmt_rf_prj_6),
    .cmt_rf_prk_6(cmt_rf_prk_6),
    .cmt_rf_prd_6(cmt_rf_prd_6),
    .cmt_rf_rdVld_6(cmt_rf_rdVld_6),
    .cmt_rf_prjdata_6(cmt_rf_prjdata_6),
    .cmt_rf_prkdata_6(cmt_rf_prkdata_6),
    .cmt_rf_prddata_6(cmt_rf_prddata_6),

    // branch signals
    .rf_bdb_ridx_offset(rf_bdb_ridx_offset),
    .rf_bdb_ridx_qidx(rf_bdb_ridx_qidx),
    .rf_bdb_rdata_offset(rf_bdb_rdata_offset),
    .cmt_bdb_widx_offset_3(cmt_bdb_widx_offset_3),
    .cmt_bdb_widx_qidx_3(cmt_bdb_widx_qidx_3),
    .cmt_bdb_wen_3(cmt_bdb_wen_3),
    .cmt_bdb_wdata_offset_3(cmt_bdb_wdata_offset_3),
    .cmt_bdb_wdata_jumpEn_3(cmt_bdb_wdata_jumpEn_3),
    .cmt_bdb_wdata_predFail_3(cmt_bdb_wdata_predFail_3),

    // dcache signals
    .dcache_miss_0(dcache_miss_0),
    .dcache_miss_1(dcache_miss_1),
    .stfulln(stfulln),
    .rdata_valid(drdata_valid),
    .rdata(drdata),
    .vaddr(vaddr),
    .wdata(dwdata),
    .rply(rply),
    .mem_op(mem_op),
    .mem_func(mem_func),
    .mem_robIdx_offset(mem_robIdx_offset),
    .mem_robIdx_qidx(mem_robIdx_qidx),
    .mem_islatest(mem_islatest),
    .mem_valid(mem_valid),
    .mem_except(mem_except),
    .st_finish(st_finish),
    `ifdef DIFFTEST_EN
    .badv_in(badv_in),
    `endif
    // .badv_enable(badv_enable),

    .debug0_rf_num(fte_rnm_srat_prd_0),
    .debug1_rf_num(fte_rnm_srat_prd_1),
    .debug0_rf_data(debug0_wb_rf_wdata),
    .debug1_rf_data(debug1_wb_rf_wdata)

    `ifdef DIFFTEST_EN
    ,
    .pregs(pregs),
    // TODO:1. 添加vaddr端口，output
    .cmt_vaddr_5(bke_rob_wdata_5_vaddr)
    `endif
  );

  // wire [31:0] probe0;
  // wire [31:0] probe1;
  // wire [31:0] probe2;
  // wire [31:0] probe3;
  // wire probe4;
  // wire probe5;
  // wire probe6;
  // wire probe7;
  // wire [31:0] probe8;
  // wire [31:0] probe9;
  // wire [31:0] probe10;

  // ila_0 ila_0_inst (
  //   .clk(clock),
  //   .probe0(probe0),
  //   .probe1(probe1),
  //   .probe2(probe2),
  //   .probe3(probe3),
  //   .probe4(probe4),
  //   .probe5(probe5),
  //   .probe6(probe6),
  //   .probe7(probe7),
  //   .probe8(probe8),
  //   .probe9(probe9),
  //   .probe10(probe10)
  // );
    
  Commit  Commit_inst (
    .clock(clock),
    .reset(reset),

    .has_int(has_int),
    .eentry(eentry),
    .timer_64(timer_64),
    .timer_tid(timer_tid),
    .llbit_set(llbit_set),
    .handling_cacop(handling_cacop),


    .excep_flush(excp_flush),
    .ecode_out(ecode_cmt),
    .esubcode_out(esubcode_cmt),
    .era_out(era_cmt),
    .era_jump(era_jump),
    .ertn(ertn_cmt),


    .fte_rnm_fList_enq_0_valid(fte_rnm_fList_enq_0_valid),
    .fte_rnm_fList_enq_0_bits(fte_rnm_fList_enq_0_bits),
    .fte_rnm_fList_enq_1_valid(fte_rnm_fList_enq_1_valid),
    .fte_rnm_fList_enq_1_bits(fte_rnm_fList_enq_1_bits),
    .fte_rnm_fList_flush(fte_rnm_fList_flush),

    .fte_rnm_srat_rdVld_0(fte_rnm_srat_rdVld_0),
    .fte_rnm_srat_rdVld_1(fte_rnm_srat_rdVld_1),
    .fte_rnm_srat_rd_0(fte_rnm_srat_rd_0),
    .fte_rnm_srat_rd_1(fte_rnm_srat_rd_1),
    .fte_rnm_srat_prd_0(fte_rnm_srat_prd_0),
    .fte_rnm_srat_prd_1(fte_rnm_srat_prd_1),
    .fte_rnm_srat_flush(fte_rnm_srat_flush),


    .fte_npc_flush(fte_npc_flush),
    // .fte_npc_jumpEn(fte_npc_jumpEn),
    .fte_npc_jumpTgt(fte_npc_jumpTgt),

    .fte_fq_flush(fte_fq_flush),


    .bke_widx_0_offset(cmt_robIdx_offset_0),
    .bke_widx_0_qidx(cmt_robIdx_qidx_0),
    .bke_widx_1_offset(cmt_robIdx_offset_1),
    .bke_widx_1_qidx(cmt_robIdx_qidx_1),
    .bke_widx_2_offset(cmt_robIdx_offset_2),
    .bke_widx_2_qidx(cmt_robIdx_qidx_2),
    .bke_widx_3_offset(cmt_robIdx_offset_3),
    .bke_widx_3_qidx(cmt_robIdx_qidx_3),
    .bke_widx_4_offset(cmt_robIdx_offset_4),
    .bke_widx_4_qidx(cmt_robIdx_qidx_4),
    .bke_widx_5_offset(cmt_robIdx_offset_5),
    .bke_widx_5_qidx(cmt_robIdx_qidx_5),
    .bke_rob_wen_0(cmt_wen_0),
    .bke_rob_wen_1(cmt_wen_1),
    .bke_rob_wen_2(cmt_wen_2),
    .bke_rob_wen_3(cmt_wen_3),
    .bke_rob_wen_4(cmt_wen_4),
    .bke_rob_wen_5(cmt_wen_5),
    .bke_rob_wdata_0_complete(cmt_wdata_complete_0),
    .bke_rob_wdata_0_nxtCmtEn(cmt_wdata_nxtCmtEn_0),
    .bke_rob_wdata_1_complete(cmt_wdata_complete_1),
    .bke_rob_wdata_1_nxtCmtEn(cmt_wdata_nxtCmtEn_1),
    .bke_rob_wdata_2_complete(cmt_wdata_complete_2),
    .bke_rob_wdata_2_nxtCmtEn(cmt_wdata_nxtCmtEn_2),
    .bke_rob_wdata_3_complete(cmt_wdata_complete_3),
    .bke_rob_wdata_3_nxtCmtEn(cmt_wdata_nxtCmtEn_3),
    .bke_rob_wdata_4_complete(cmt_wdata_complete_4),
    .bke_rob_wdata_4_nxtCmtEn(cmt_wdata_nxtCmtEn_4),
    .bke_rob_wdata_5_complete(cmt_wdata_complete_5),
    .bke_rob_wdata_5_nxtCmtEn(cmt_wdata_nxtCmtEn_5),
    .bke_rob_wdata_5_excep(cmt_wdata_except_5),
    .bke_rob_wdata_5_badv(cmt_badv_5),
    // .bke_rob_wen_badv(cmt_badv_wen),
    .cmt_pass_mul(cmt_pass_mul),
    .cmt_pass_ls(cmt_pass_ls),
    // TODO: 2. 添加vaddr端口，input
    `ifdef DIFFTEST_EN
    .bke_rob_wdata_5_vaddr(bke_rob_wdata_5_vaddr),
    `endif

    // branch signals
    .bke_bdb_ridx_0_offset(rf_bdb_ridx_offset),
    .bke_bdb_ridx_0_qidx(rf_bdb_ridx_qidx),
    .bke_bdb_rdata_0_offset(rf_bdb_rdata_offset),
    .bke_bdb_widx_0_offset(cmt_bdb_widx_offset_3),
    .bke_bdb_widx_0_qidx(cmt_bdb_widx_qidx_3),
    .bke_bdb_wen_0(cmt_bdb_wen_3),
    .bke_bdb_wdata_0_offset(cmt_bdb_wdata_offset_3),
    .bke_bdb_wdata_0_jumpEn(cmt_bdb_wdata_jumpEn_3),
    .bke_bdb_wdata_0_predFail(cmt_bdb_wdata_predFail_3),


    .bke_sb_stCmt(bke_sb_stCmt),
    .bke_sb_flush(bke_sb_flush),
    .bke_deq_st_offset(bke_deq_st_offset),
    .bke_deq_st_qidx(bke_deq_st_qidx),

    .bke_flush_0(bke_flush_0),
    .bke_flush_1(bke_flush_1),
    .bke_flush_2(bke_flush_2),
    .bke_flush_3(bke_flush_3),
    .bke_flush_4(bke_flush_4),
    .bke_flush_5(bke_flush_5),

    .rob_enq_ready(rob_enq_ready),
    .dsp_rob_enq_0_valid(cmt_0_valid),
    .dsp_rob_enq_0_bits_excep(dsp_cmt_except_0),
    .dsp_rob_enq_0_bits_rdVld(dsp_cmt_rdVld_0),
    .dsp_rob_enq_0_bits_rd(dsp_cmt_rd_0),
    .dsp_rob_enq_0_bits_prd(dsp_cmt_prd_0),
    .dsp_rob_enq_0_bits_pprd(dsp_cmt_pprd_0),
    .dsp_rob_enq_0_bits_pc(dsp_cmt_pc_0),
    .dsp_rob_enq_0_bits_op(dsp_cmt_op_0),
    .dsp_rob_enq_0_bits_func(dsp_cmt_func_0),
    .dsp_rob_enq_0_bits_imm(dsp_cmt_imm_0),
    .dsp_rob_enq_0_bits_prj(dsp_cmt_prj_0),
    .dsp_rob_enq_0_bits_prk(dsp_cmt_prk_0),
    .dsp_rob_enq_0_bits_badv(dsp_cmt_badv_0),
    .dsp_rob_enq_0_bits_inst(dsp_cmt_inst_0),

    .dsp_rob_enq_1_valid(cmt_1_valid),
    .dsp_rob_enq_1_bits_excep(dsp_cmt_except_1),
    .dsp_rob_enq_1_bits_rdVld(dsp_cmt_rdVld_1),
    .dsp_rob_enq_1_bits_rd(dsp_cmt_rd_1),
    .dsp_rob_enq_1_bits_prd(dsp_cmt_prd_1),
    .dsp_rob_enq_1_bits_pprd(dsp_cmt_pprd_1),
    .dsp_rob_enq_1_bits_pc(dsp_cmt_pc_1),
    .dsp_rob_enq_1_bits_op(dsp_cmt_op_1),
    .dsp_rob_enq_1_bits_func(dsp_cmt_func_1),
    .dsp_rob_enq_1_bits_imm(dsp_cmt_imm_1),
    .dsp_rob_enq_1_bits_prj(dsp_cmt_prj_1),
    .dsp_rob_enq_1_bits_prk(dsp_cmt_prk_1),
    .dsp_rob_enq_1_bits_badv(dsp_cmt_badv_1),
    .dsp_rob_enq_1_bits_inst(dsp_cmt_inst_1),
    

    .dsp_rob_enq_2_valid(cmt_2_valid),
    .dsp_rob_enq_2_bits_excep(dsp_cmt_except_2),
    .dsp_rob_enq_2_bits_rdVld(dsp_cmt_rdVld_2),
    .dsp_rob_enq_2_bits_rd(dsp_cmt_rd_2),
    .dsp_rob_enq_2_bits_prd(dsp_cmt_prd_2),
    .dsp_rob_enq_2_bits_pprd(dsp_cmt_pprd_2),
    .dsp_rob_enq_2_bits_pc(dsp_cmt_pc_2),
    .dsp_rob_enq_2_bits_op(dsp_cmt_op_2),
    .dsp_rob_enq_2_bits_func(dsp_cmt_func_2),
    .dsp_rob_enq_2_bits_imm(dsp_cmt_imm_2),
    .dsp_rob_enq_2_bits_prj(dsp_cmt_prj_2),
    .dsp_rob_enq_2_bits_prk(dsp_cmt_prk_2),
    .dsp_rob_enq_2_bits_badv(dsp_cmt_badv_2),
    .dsp_rob_enq_2_bits_inst(dsp_cmt_inst_2),

  
    .dsp_rob_enqIdx_0_offset(dsp_bke_robIdx_offset_0),
    .dsp_rob_enqIdx_0_qidx(dsp_bke_robIdx_qidx_0),
    .dsp_rob_enqIdx_0_high(dsp_bke_robIdx_high_0),

    .dsp_rob_enqIdx_1_offset(dsp_bke_robIdx_offset_1),
    .dsp_rob_enqIdx_1_qidx(dsp_bke_robIdx_qidx_1),
    .dsp_rob_enqIdx_1_high(dsp_bke_robIdx_high_1),
    
    .dsp_rob_enqIdx_2_offset(dsp_bke_robIdx_offset_2),
    .dsp_rob_enqIdx_2_qidx(dsp_bke_robIdx_qidx_2),
    .dsp_rob_enqIdx_2_high(dsp_bke_robIdx_high_2),

    .bdb_enq_ready(bdb_enq_ready),
    .dsp_bdb_enq_0_valid(cmt_bdb_0_valid),
    .dsp_bdb_enq_0_bits_offset(dsp_cmt_bdb_offset_0),
    .dsp_bdb_enq_1_valid(cmt_bdb_1_valid),
    .dsp_bdb_enq_1_bits_offset(dsp_cmt_bdb_offset_1),
    .dsp_bdb_enq_2_valid(cmt_bdb_2_valid),
    .dsp_bdb_enq_2_bits_offset(dsp_cmt_bdb_offset_2),

    .dsp_bdb_enqIdx_0_offset(dsp_bke_bdbIdx_offset_0),
    .dsp_bdb_enqIdx_0_qidx(dsp_bke_bdbIdx_qidx_0),
    .dsp_bdb_enqIdx_1_offset(dsp_bke_bdbIdx_offset_1),
    .dsp_bdb_enqIdx_1_qidx(dsp_bke_bdbIdx_qidx_1),
    .dsp_bdb_enqIdx_2_offset(dsp_bke_bdbIdx_offset_2),
    .dsp_bdb_enqIdx_2_qidx(dsp_bke_bdbIdx_qidx_2),

    .dsp_flush(dsp_flush),
    .cmt_prd(cmt_rf_prd_6),
    .cmt_result(cmt_rf_prddata_6),
    .cmt_wen_prd(cmt_rf_rdVld_6),
    .cmt_src_prj(cmt_rf_prj_6),
    .cmt_src_prk(cmt_rf_prk_6),
    .cmt_src_prj_data(cmt_rf_prjdata_6),
    .cmt_src_prk_data(cmt_rf_prkdata_6),


    .csr_idx(csr_idx),
    .csr_rdata(csr_rdata),
    .csr_wdata(csr_wdata),
    .csr_wen(csr_wen),
    .badv_wen(badv_wen),
    .badv_wdata(badv_wdata),

    .deq_0_bits_pc(debug0_wb_pc),
    .deq_1_bits_pc(debug1_wb_pc),
    .deq_0_bits_op(debug0_wb_op),
    .deq_1_bits_op(debug1_wb_op),
    .deq_0_bits_inst(debug0_wb_inst),
    .deq_1_bits_inst(debug1_wb_inst),
    .deq_0_bits_func(debug0_wb_func),
    .deq_1_bits_func(debug1_wb_func),
    .deq_0_valid(debug0_valid),
    .deq_1_valid(debug1_valid),
    .time_jumpEn(time_jumpEn),
    .cmt_btb_jumpTgt(cmt_btb_jumpTgt),
    .cmt_pc(cmt_pc),
    // .cmt_flush(cmt_flush),
    .cmt_predType(cmt_predType),
    .cmt_jumpEn(cmt_jumpEn),
    .cmt_flush_(cmt_flush_),

    .dsp_bdb_enq_0_bits_predType(dsp_cmt_predType_0),
    .dsp_bdb_enq_1_bits_predType(dsp_cmt_predType_1),
    .dsp_bdb_enq_2_bits_predType(dsp_cmt_predType_2),

    .tlb_instr_valid(tlb_instr_valid),
    .invtlb_op(invtlb_op),
    .excp_tlb(excp_tlb),                //TODO:
    .excp_tlbrefill(excp_tlbrefill),    //TODO:
    .excp_tlb_vppn(excp_tlb_vppn),      //TODO:
    .tlbrentry(tlbrentry_out)           //TODO:

    `ifdef DIFFTEST_EN
    , 
    .csr_rstat(csr_rstat),
    .excp_valid(excp_valid),
    .exceptionPC(exceptionPC),
    .exceptioninst(exceptioninst),

    .ld_en_0(ld_en_0),
    .ld_en_1(ld_en_1),
    .ld_vaddr_0(ld_vaddr_0),
    .ld_vaddr_1(ld_vaddr_1),
    .ld_paddr_0(ld_paddr_0),
    .ld_paddr_1(ld_paddr_1)
    `endif
  );

  logic refill_enable_d, replace_enable_d, refill_enable_i;
  logic [127:0] axi_rdata_d, axi_wdata_d;
  logic [511:0] axi_rdata_i;
  logic [31:0] axi_read_addr_d, axi_write_addr_d, axi_read_addr_i;
  logic read_willing_d, write_willing_d, read_willing_i;
  logic i_arready, d_arready;
  logic [2:0] d_rsize, d_wsize;
  logic [7:0] d_rlen, d_wlen, i_rlen;
  logic [3:0] d_wstrb;
  logic uncache_i, uncache_d;
  logic [19:0] paddr_i, paddr_d, vaddr_i, vaddr_d;
  logic handling_cacop_i, handling_cacop_d;

  assign handling_cacop = handling_cacop_i | handling_cacop_d;

  logic d_valid, i_valid;
  logic cacop_en_icache;
  logic [1:0] cacop_code_icache;
  logic [6:0] tlb_exception_i, tlb_exception_d;
  logic tlb_exception_found_i, tlb_exception_found_d;
  logic [1:0] cacop_way_icache;
  logic [5:0] cacop_index_icache;
  logic op;

  assign d_valid = mem_valid;
  assign i_valid = inst_req;

  logic valid_tlb_i, valid_tlb_d;

  dcache_top  dcache_top_inst (
    .clk(clock),
    .rstn(~reset),
    .code(mem_op[13:0]),
    .valid(d_valid),
    .addr(vaddr),
    .flush(bke_sb_flush),
    .wdata(dwdata),
    .commit(bke_sb_stCmt),
    .uncache_buf1_infer(uncache_d),
    .ptag_buf1_infer(paddr_d),
    .cacop_code(mem_func),
    .refill_enable(refill_enable_d),
    .replace_enable(replace_enable_d),
    .axi_rdata(axi_rdata_d),

    .rob_idx_in(mem_robIdx_qidx),
    .rob_offset_in(mem_robIdx_offset),

    .rob_idx_lookup(bke_deq_st_qidx),
    .rob_offset_lookup(bke_deq_st_offset),
    .uncache_load_is_latest(mem_islatest),
    .lower_read_willing(d_arready),
    .lower_write_willing(awready),
    .miss_icache(icache_miss_0),
    .axi_wdata(axi_wdata_d),
    .axi_write_addr(axi_write_addr_d),
    .axi_read_addr(axi_read_addr_d),
    .rdata(drdata),
    .read_willing(read_willing_d),
    .write_willing(write_willing_d),
    .rdata_valid(drdata_valid),
    .miss0(dcache_miss_0),
    .miss1(dcache_miss_1),
    .mem_exception(mem_except),
    .tlb_exception(tlb_exception_d),
    .tlb_exception_found(tlb_exception_found_d),
    .enq_ready(stfulln),
    .handling_cacop(handling_cacop_d),
    .replay_uncache_load(rply),
    .fake_store_finish(st_finish),
    .d_rsize(d_rsize),
    .d_rlen(d_rlen),
    .d_wsize(d_wsize),
    .d_wlen(d_wlen),
    .d_wstrb(d_wstrb),
    .tag_buf1_infer(vaddr_d),
    `ifdef DIFFTEST_EN
    .error_badv_addr(badv_in),
    `endif
    // .exception_ALE_buf2(badv_enable),
    .cacop_en_icache(cacop_en_icache),
    .cacop_code_commit(cacop_code_icache),
    .cacop_way_icache(cacop_way_icache),
    .cacop_index_icache(cacop_index_icache),
    .valid_tlb(valid_tlb_d),
    .op(op)
  );

  icache # (
  .I_CACHE_LINE_NUM(64),
  .I_CACHE_LINE_SIZE(4)
)
icache_inst (
  .clk(clock),
  .rstn(~reset),
  .valid(i_valid),
  .addr(pc),
  .flush(flush_frontend),
  .stall(stall_fq),
  .axi_rdata(axi_rdata_i),
  .cacop_en(cacop_en_icache),
  .cacop_code(cacop_code_icache),
  .refill_enable(refill_enable_i),
  .instr1(inst_0),
  .instr2(inst_1),
  .instr3(inst_2),
  .instr4(inst_3),
  .instr_valid(r_cache_valid),
  .read_willing(read_willing_i),
  //.axi_write_addr(axi_write_addr_i),
  .axi_read_addr(axi_read_addr_i),
  .handling_cacop(handling_cacop_i),
  .miss0(icache_miss_0),
  .miss1(icache_miss_1),
  .miss2(icache_miss_2),
  .miss3(icache_miss_3),
  .miss4(icache_miss_4),
  .i_rlen(i_rlen),
  .lower_read_willing(i_arready),
  .ptag_buf1(paddr_i),
  .vtag_buf1(vaddr_i),
  .uncache(uncache_i),
  .cacop_way(cacop_way_icache),
  .cacop_index(cacop_index_icache),
  .tlb_exception(tlb_exception_i),
  .tlb_exception_found(tlb_exception_found_i),
  .tlb_exception_buf2(tlb_excep),    //TODO:
  .tlb_exception_found_buf2(tlb_excep_valid),
  .valid_tlb(valid_tlb_i)
);

axi_arbitrate  axi_arbitrate_inst (
  .clk(clock),
  .rstn(~reset),
  .i_read_willing(read_willing_i),
  .i_raddr(axi_read_addr_i),
  .i_rdata(axi_rdata_i),
  .i_refill_enable(refill_enable_i),
  .i_rlen(i_rlen),
  .d_read_willing(read_willing_d),
  .d_raddr(axi_read_addr_d),
  .d_rdata(axi_rdata_d),
  .d_refill_enable(refill_enable_d),
  .d_rsize(d_rsize),
  .d_rlen(d_rlen),
  .d_write_willing(write_willing_d),
  .d_waddr(axi_write_addr_d),
  .d_wdata(axi_wdata_d),
  .d_wlen(d_wlen),
  .d_wsize(d_wsize),
  .d_wstrb(d_wstrb),
  .d_replace_enable(replace_enable_d),
  .arid(arid),
  .araddr(araddr),
  .arlen(arlen),
  .arsize(arsize),
  .arburst(arburst),
  .arlock(arlock),
  .arcache(arcache),
  .arprot(arprot),
  .arvalid(arvalid),
  .arready(arready),
  .rid(rid),
  .rdata(rdata),
  .rresp(rresp),
  .rlast(rlast),
  .rvalid(rvalid),
  .rready(rready),
  .awid(awid),
  .awaddr(awaddr),
  .awlen(awlen),
  .awsize(awsize),
  .awburst(awburst),
  .awlock(awlock),
  .awcache(awcache),
  .awprot(awprot),
  .awvalid(awvalid),
  .awready(awready),
  .wid(wid),
  .wdata(wdata),
  .wstrb(wstrb),
  .wlast(wlast),
  .wvalid(wvalid),
  .wready(wready),
  .bid(bid),
  .bresp(bresp),
  .bvalid(bvalid),
  .bready(bready),
  .i_arready(i_arready),
  .d_arready(d_arready)
);

  mmu # (
    .WIDTH(20)
  )
  mmu_inst (
    .clk(clock),
    .rstn(~reset),
    .vaddr_i(vaddr_i),
    .vaddr_d(vaddr_d),
    .tlb_instr_valid(tlb_instr_valid), //TODO:
    .csr_asid_changed(asid_change),
    .TLBEHI_VPPN(vppn_out),
    .TLBIDX(TLBIDX),
    .TLBELO1(TLBELO1),
    .TLBELO2(TLBELO2),
    .ESTATE_Ecode(ESTATE_Ecode),
    .ASID_ASID(asid_asid),
    .rand_index(rand_index[3:0]), 
    .rj_data(cmt_rf_prjdata_6),   //TODO:
    .rk_data(cmt_rf_prkdata_6),   //TODO:
    .invtlb_op(invtlb_op), //TODO:
    .func(debug0_wb_func),    //TODO:
    .CRMD_DA(da_out),
    .CRMD_PG(pg_out),
    .CRMD_DATF(datf_out),
    .CRMD_DATM(datm_out),
    .DMW0_PSEG(dmw0_out[27:25]),
    .DMW1_PSEG(dmw1_out[27:25]),
    .DMW0_MAT(dmw0_out[5:4]),
    .DMW1_MAT(dmw1_out[5:4]),
    .DMW0_VSEG(dmw0_out[31:29]),
    .DMW1_VSEG(dmw1_out[31:29]),
    .CRMD_PLV(plv),
    .DMW0_PLV0(dmw0_out[0]),
    .DMW1_PLV0(dmw1_out[0]),
    .DMW0_PLV3(dmw0_out[3]),
    .DMW1_PLV3(dmw1_out[3]),
    .tlbsrch(tlbsrch),
    .tlbrd(tlbrd),
    .TLBIDX_data(TLBIDX_data),
    .TLBEHI_data(TLBEHI_data),
    .TLBELO0_data(TLBELO0_data),
    .TLBELO1_data(TLBELO1_data),
    .ASID_data(ASID_data),
    .tlbsrch_found(tlbsrch_found),
    .match_entry_tlbsrch(match_entry_tlbsrch),
    .mem_exception_i(tlb_exception_i),
    .mem_exception_d(tlb_exception_d),
    .tlb_exception_found_i(tlb_exception_found_i),
    .tlb_exception_found_d(tlb_exception_found_d),
    .uncache_i(uncache_i),
    .uncache_d(uncache_d),
    .paddr_i(paddr_i),
    .paddr_d(paddr_d),
    .valid_i(valid_tlb_i),
    .valid_d(valid_tlb_d),
    .op(op)
  );


//debug0_pc, debug1_pc;            2*32
  //debug0_valid, debug1_valid;    2*1
  //debug0_wen,debug1_wen          2*1
  //debug0_wdata, debug1_wdata     2*32
  //debug0_num, debug1_num,       2*5
  //vaddr                          32
  //wdata                          32
  //rdata                          32
  //valid_sb                       1
  //valid_infer                    1
  //enq_addr,enq_data              2*32
  //miss_infer, miss_commit        2*1
  //pc                             32
  //npc_flush                      1
  //npc_pr                         32

// (* mark_debug = "true" *)wire [31:0]  probe0_debug0_wb_pc;
// (* mark_debug = "true" *)wire [31:0]  probe1_debug1_wb_pc;
// (* mark_debug = "true" *)wire [0:0]  probe2_debug0_valid;
// (* mark_debug = "true" *)wire [0:0]  probe3_debug1_valid;
// (* mark_debug = "true" *)wire [0:0]  probe4_debug0_wb_rf_wen;
// (* mark_debug = "true" *)wire [0:0]  probe5_debug1_wb_rf_wen;
// (* mark_debug = "true" *)wire [31:0]  probe6_debug0_wb_rf_wdata; 
// (* mark_debug = "true" *)wire [31:0]  probe7_debug1_wb_rf_wdata;
// (* mark_debug = "true" *)wire [4:0]  probe8_debug0_wb_rf_wnum;
// (* mark_debug = "true" *)wire [4:0]  probe9_debug1_wb_rf_wnum;
// (* mark_debug = "true" *)wire [31:0]  probe10_vaddr; 
// (* mark_debug = "true" *)wire [31:0]  probe11_dwdata;
// (* mark_debug = "true" *)wire [31:0]  probe12_drdata;
// (* mark_debug = "true" *)wire [0:0]  probe13_valid_sb;
// (* mark_debug = "true" *)wire [0:0]  probe14_valid_infer;
// (* mark_debug = "true" *)wire [31:0]  probe15_dcache_enq_addr; 
// (* mark_debug = "true" *)wire [31:0]  probe16_dcache_enq_data;
// (* mark_debug = "true" *)wire [0:0]  probe17_dcache_miss_infer;
// (* mark_debug = "true" *)wire [0:0]  probe18_dcache_miss_commit;
// (* mark_debug = "true" *)wire [31:0]  probe19_Frontend_inst_pc; 
// (* mark_debug = "true" *)wire [0:0]  probe20_Frontend__npc_flush;
// (* mark_debug = "true" *)wire [31:0]  probe21_Frontend_npc_pr; 
// (* mark_debug = "true" *)wire [0:0]  probe22_drdata_valid;

// (* mark_debug = "true" *)wire [31:0]  probe23_debug0_inst;
// (* mark_debug = "true" *)wire [31:0]  probe24_debug1_inst;
// (* mark_debug = "true" *)wire [0:0]  probe25_mmu_uncache_d;
// (* mark_debug = "true" *)wire probe26_lspipline_inst_valid;
// (* mark_debug = "true" *)wire probe27_flush;

// assign probe0_debug0_wb_pc = debug0_wb_pc;
// assign probe1_debug1_wb_pc = debug1_wb_pc;
// assign probe2_debug0_valid = debug0_valid;
// assign probe3_debug1_valid = debug1_valid;
// assign probe4_debug0_wb_rf_wen = debug0_wb_rf_wen;
// assign probe5_debug1_wb_rf_wen = debug1_wb_rf_wen;
// assign probe6_debug0_wb_rf_wdata = debug0_wb_rf_wdata;
// assign probe7_debug1_wb_rf_wdata = debug1_wb_rf_wdata;
// assign probe8_debug0_wb_rf_wnum = debug0_wb_rf_wnum;
// assign probe9_debug1_wb_rf_wnum = debug1_wb_rf_wnum;
// assign probe10_vaddr = vaddr;
// assign probe11_dwdata = dwdata;
// assign probe12_drdata = drdata;
// assign probe13_valid_sb = dcache_top_inst.valid_sb;
// assign probe14_valid_infer = dcache_top_inst.valid_infer;
// assign probe15_dcache_enq_addr = dcache_top_inst.store_buffer_inst.enq_addr;
// assign probe16_dcache_enq_data = dcache_top_inst.store_buffer_inst.enq_data;
// assign probe17_dcache_miss_infer = dcache_top_inst.dcache_inst.miss_infer;
// assign probe18_dcache_miss_commit = dcache_top_inst.dcache_inst.miss_commit;
// assign probe19_Frontend_inst_pc = Frontend_inst.predict_inst.pc;
// assign probe20_Frontend__npc_flush = Frontend_inst.predict_inst.npc_flush;
// assign probe21_Frontend_npc_pr = Frontend_inst.predict_inst.npc_pr;
// assign probe22_drdata_valid = drdata_valid;

// assign probe23_debug0_inst = debug0_wb_inst;
// assign probe24_debug1_inst = debug1_wb_inst;
// assign probe25_mmu_uncache_d = mmu_inst.uncache_d;
// assign probe26_lspipline_inst_valid = backend_inst.LSPipeline_inst.inst_valid;
// assign probe27_flush = dsp_flush;



//   ila_0 your_instance_name (
// 	.clk(clock), // input wire clk


// 	.probe0(probe0_debug0_wb_pc), // input wire [31:0]  probe0  
// 	.probe1(probe1_debug1_wb_pc), // input wire [31:0]  probe1 
// 	.probe2(probe2_debug0_valid), // input wire [0:0]  probe2 
// 	.probe3(probe3_debug1_valid), // input wire [0:0]  probe3 
// 	.probe4(probe4_debug0_wb_rf_wen), // input wire [0:0]  probe4 
// 	.probe5(probe5_debug1_wb_rf_wen), // input wire [0:0]  probe5 
// 	.probe6(probe6_debug0_wb_rf_wdata), // input wire [31:0]  probe6 
// 	.probe7(probe7_debug1_wb_rf_wdata), // input wire [31:0]  probe7 
// 	.probe8(probe8_debug0_wb_rf_wnum), // input wire [4:0]  probe8 
// 	.probe9(probe9_debug1_wb_rf_wnum), // input wire [4:0]  probe9 
// 	.probe10(probe10_vaddr), // input wire [31:0]  probe10 
// 	.probe11(probe11_dwdata), // input wire [31:0]  probe11 
// 	.probe12(probe12_drdata), // input wire [31:0]  probe12 
// 	.probe13(probe13_valid_sb), // input wire [0:0]  probe13 
// 	.probe14(probe14_valid_infer), // input wire [0:0]  probe14 
// 	.probe15(probe15_dcache_enq_addr), // input wire [31:0]  probe15 
// 	.probe16(probe16_dcache_enq_data), // input wire [31:0]  probe16 
// 	.probe17(probe17_dcache_miss_infer), // input wire [0:0]  probe17 
// 	.probe18(probe18_dcache_miss_commit), // input wire [0:0]  probe18 
// 	.probe19(probe19_Frontend_inst_pc), // input wire [31:0]  probe19 
// 	.probe20(probe20_Frontend__npc_flush), // input wire [0:0]  probe20 
// 	.probe21(probe21_Frontend_npc_pr), // input wire [31:0]  probe21 
// 	.probe22(probe22_drdata_valid), // input wire [0:0]  probe22
//   .probe23(probe23_debug0_inst), // input wire [0:0]  probe23 
//   .probe24(probe24_debug1_inst), // input wire [0:0]  probe24 
//   .probe25(probe25_mmu_uncache_d), // input wire [31:0]  probe25 
//   .probe26(probe26_lspipline_inst_valid), // input wire  probe26
//   .probe27(probe27_flush) //
// );


endmodule
