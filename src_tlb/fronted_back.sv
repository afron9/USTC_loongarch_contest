`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/02 15:10:32
// Design Name: 
// Module Name: fronted_back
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

module fronted_back(
  input logic llbit,
  input logic [1:0] plv,
  input logic clock,
  input logic reset,

  input logic r_cache_valid,    //input ICache read valid 
  input logic miss,             //input ICache miss
  input logic flush,            //input flush from backend
  input logic [31:0] pc,        //input 1st PC in the inst_pkg
  // TODO:添加tlb异常端口
  input logic [31:0] inst_0,    //input 1st instruction
  input logic [31:0] inst_1,    //input 2nd instruction
  input logic [31:0] inst_2,    //input 3rd instruction
  input logic [31:0] inst_3,    //input 4th instruction
  input logic tlb_excep_valid,  //input tlb exception valid
  output logic flush_pre,        //output flush instructions before Icache
  output logic [31:0] pre_dest,  //output branch destination found in predecode
  output logic stall_fq,         //output fetch instructions again

  // signals related to dispatch
  input logic dis_stall,              //input stall from dispatch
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

  output logic [4:0] io_rd_0,    //output rd of instruction 0
  output logic [4:0] io_rd_1,    //output rd of instruction 1
  output logic [4:0] io_rd_2,    //output rd of instruction 2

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

  output logic [31:0] predicted_nextpc_0,  //output predicted next pc of instruction 0
  output logic [31:0] predicted_nextpc_1,  //output predicted next pc of instruction 1
  output logic [31:0] predicted_nextpc_2,  //output predicted next pc of instruction 2

  output logic [`EXCEPT_WIDTH-1:0] exception_0,    //output exception of instruction 0
  output logic [`EXCEPT_WIDTH-1:0] exception_1,    //output exception of instruction 1
  output logic [`EXCEPT_WIDTH-1:0] exception_2,    //output exception of instruction 2

  output logic [31:0] io_badv_0,
  output logic [31:0] io_badv_1,
  output logic [31:0] io_badv_2,

  output logic [31:0] io_inst_0,
  output logic [31:0] io_inst_1,
  output logic [31:0] io_inst_2,

  output logic io_deq_valid_0,
  output logic io_deq_valid_1,
  output logic io_deq_valid_2,


  // signals related to commit 
  input logic fl_enq_valid_0,     //free list 入队请求
  input logic fl_enq_valid_1,     //free List 入队请求
 

  input logic [`Preg_FL_Width-1:0] fl_enq_bits_0,   //Free List 0入队物理寄存器号
  input logic [`Preg_FL_Width-1:0] fl_enq_bits_1,   //Free List 1入队物理寄存器号


  
  input logic cmt_rdVld_0,
  input logic cmt_rdVld_1,
  input logic [4:0] cmt_rd_0,    //input rd of instruction 0
  input logic [4:0] cmt_rd_1,    //input rd of instruction 1
  input logic [`Preg_FL_Width-1:0] cmt_prd_0,   //input Preg of instruction 0
  input logic [`Preg_FL_Width-1:0] cmt_prd_1,   //input Preg of instruction 1
  input logic cmt_srat_flush,          //input flush signal
  input logic cmt_fl_flush,
  input logic cmt_fq_flush            //input flush signal for fetch queue

  ,
    input [31:0] btb_jumpTgt_0,
    input [31:0] btb_jumpTgt_1,
    input [31:0] btb_jumpTgt_2,
    input [31:0] btb_jumpTgt_3,
    input [3:0] pc_validMask,

    output pd_gs_isBr_0,
    output pd_gs_isBr_1,
    output pd_gs_isBr_2,
    output pd_gs_isBr_3,
    output pd_gs_jumpEn_0,
    output pd_gs_jumpEn_1,
    output pd_gs_jumpEn_2,
    output pd_gs_jumpEn_3,
    output [1:0] pd_ras_predType,
    output [31:0] pd_ras_pc,
    output pd_flush,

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

    // predecode
    logic [`Fetch_Queue_Width-1:0] fq_data_0;
    logic [`Fetch_Queue_Width-1:0] fq_data_1;
    logic [`Fetch_Queue_Width-1:0] fq_data_2;
    logic [`Fetch_Queue_Width-1:0] fq_data_3;
    logic enq_ready;
    logic enq_valid_0;
    logic enq_valid_1;
    logic enq_valid_2;
    logic enq_valid_3;

    // Fetch Queue
    // logic io_deq_valid_0;
    // logic io_deq_valid_1;
    // logic io_deq_valid_2;
    // logic io_deq_valid_3;

    logic [`Fetch_Queue_Width-1:0] enq_bits_0;
    logic [`Fetch_Queue_Width-1:0] enq_bits_1;
    logic [`Fetch_Queue_Width-1:0] enq_bits_2;
    logic [`Fetch_Queue_Width-1:0] enq_bits_3;

    logic [`Fetch_Queue_Width-1:0] deq_bits_0;
    logic [`Fetch_Queue_Width-1:0] deq_bits_1;
    logic [`Fetch_Queue_Width-1:0] deq_bits_2;

    logic deq_valid_0;
    logic deq_valid_1;
    logic deq_valid_2;

    assign io_deq_valid_0 = deq_valid_0 & deq_ready;
    assign io_deq_valid_1 = deq_valid_1 & deq_ready;
    assign io_deq_valid_2 = deq_valid_2 & deq_ready;
    // logic [`Fetch_Queue_Width-1:0] deq_bits_3;
    
    // logic [`Fetch_Queue_Width-1:0] deq_bits_0_select;   //当前周期被选中的指令0
    // logic [`Fetch_Queue_Width-1:0] deq_bits_1_select;   //当前周期被选中的指令1
    // logic [`Fetch_Queue_Width-1:0] deq_bits_2_select;   //当前周期被选中的指令2
    // logic deq_ready_0;
    // logic deq_ready_1;
    // logic deq_ready_2;
    // logic deq_ready_3;
    logic deq_ready;

    // Free List
    logic [`Preg_FL_Width-1:0] fl_deq_bits_0;   //output Preg 0
    logic [`Preg_FL_Width-1:0] fl_deq_bits_1;   //output Preg 1
    logic [`Preg_FL_Width-1:0] fl_deq_bits_2;   //output Preg 2
    logic fl_deq_valid;     //output free list not empty
    logic fl_0_ok;
    logic fl_1_ok;
    logic fl_2_ok;
    logic fl_deq_ready_0;
    logic fl_deq_ready_1;
    logic fl_deq_ready_2;
    // logic fl_enq_ready_0;
    // logic fl_enq_ready_1;
    // logic fl_enq_ready_2;
    logic freelist_enq_valid_0;
    logic freelist_enq_valid_1;
    logic freelist_enq_valid_2;
    logic [`Preg_FL_Width-1:0] freelist_enq_bits_0;
    logic [`Preg_FL_Width-1:0] freelist_enq_bits_1;
    logic [`Preg_FL_Width-1:0] freelist_enq_bits_2;
    logic [1:0] counter;
    logic [2:0] enq_Ptr_0;
    logic [2:0] enq_Ptr_1;
    logic [2:0] commit_Ptr_0;
    logic [2:0] commit_Ptr_1;
    logic [2:0] commit_Ptr_2;
    logic [2:0] casez_tmp;
    logic [2:0] casez_tmp_0;
   
    logic [2:0] casez_tmp_1;
    logic [2:0] casez_tmp_2;
    logic [2:0] casez_tmp_3;

    logic fl_enq_valid_0_phy;
    logic fl_enq_valid_1_phy;
    logic [`Preg_FL_Width-1:0] fl_enq_bits_0_phy;
    logic [`Preg_FL_Width-1:0] fl_enq_bits_1_phy;
    assign fl_enq_valid_0_phy = fl_enq_valid_0 | fl_enq_valid_1;
    assign fl_enq_valid_1_phy = fl_enq_valid_0 & fl_enq_valid_1;

    assign fl_enq_bits_0_phy = {`Preg_FL_Width{fl_enq_valid_0}} & fl_enq_bits_0 |
                                {`Preg_FL_Width{fl_enq_valid_1 & ~fl_enq_valid_0}} & fl_enq_bits_1;
    assign fl_enq_bits_1_phy = {`Preg_FL_Width{fl_enq_valid_0 & fl_enq_valid_1}} & fl_enq_bits_1;


 

    // RAT signals
    logic rdVld_0;
    logic rdVld_1;
    logic rdVld_2;
    logic [`Preg_FL_Width-1:0] prj_0;
    logic [`Preg_FL_Width-1:0] prj_1;
    logic [`Preg_FL_Width-1:0] prj_2;
    logic [`Preg_FL_Width-1:0] prk_0;
    logic [`Preg_FL_Width-1:0] prk_1;
    logic [`Preg_FL_Width-1:0] prk_2;
    logic [`Preg_FL_Width-1:0] pprd_0;
    logic [`Preg_FL_Width-1:0] pprd_1;
    logic [`Preg_FL_Width-1:0] pprd_2;
    logic [`Preg_FL_Width-1:0] Psrc_rj_0;
    logic [`Preg_FL_Width-1:0] Psrc_rj_1;
    logic [`Preg_FL_Width-1:0] Psrc_rj_2;
    logic [`Preg_FL_Width-1:0] Psrc_rk_0;
    logic [`Preg_FL_Width-1:0] Psrc_rk_1;
    logic [`Preg_FL_Width-1:0] Psrc_rk_2; 
    logic [`Preg_FL_Width-1:0] OPreg_0;
    logic [`Preg_FL_Width-1:0] OPreg_1;
    logic [`Preg_FL_Width-1:0] OPreg_2;

    // Decoder
  logic [31:0] imm_0;
  logic [31:0] imm_1;
  logic [31:0] imm_2;
  logic [`FUNC_WIDTH-1:0] func_0;
  logic [`FUNC_WIDTH-1:0] func_1;
  logic [`FUNC_WIDTH-1:0] func_2;
  logic [21:0] op_0;
  logic [21:0] op_1;
  logic [21:0] op_2;

  assign stall_fq = ~enq_ready;

    Clusterpredecode  Clusterpredecode_inst (
      .clock(clock),
      .reset(reset),
      .r_cache_valid(r_cache_valid),    //input ICache read valid yes
      .miss(miss),                      //input ICache miss yes
      .flush(flush),                    //input flush from backend yes
      .pc(pc),                          //input 1st PC in the inst_pkg yes
      .inst_0(inst_0),                  //input 1st instruction yes
      .inst_1(inst_1),                  //input 2nd instruction yes
      .inst_2(inst_2),                  //input 3rd instruction yes
      .inst_3(inst_3),                  //input 4th instruction yes
      .flush_pre(flush_pre),            //output flush instructions before Icache yes
      .pre_dest(pre_dest),              //output branch destination found in predecode yes
      .tlb_excep_valid(tlb_excep_valid),
      // TODO: 添加tlb异常端口

      .fq_data_0(fq_data_0),            //output 1st fetch Queue msg yes
      .fq_data_1(fq_data_1),            //output 2nd fetch Queue msg yes
      .fq_data_2(fq_data_2),            //output 3rd fetch Queue msg yes
      .fq_data_3(fq_data_3),            //output 4th fetch Queue msg yes   

      .enq_ready(enq_ready),            //input fetch queue not full yes
      .enq_valid_0(enq_valid_0),        //output 1st instruction valid yes
      .enq_valid_1(enq_valid_1),        //output 2nd instruction valid yes
      .enq_valid_2(enq_valid_2),        //output 3rd instruction valid yes
      .enq_valid_3(enq_valid_3)        //output 4th instruction valid yes

      ,
      .pc_validMask(pc_validMask),
      .btb_jumpTgt_0(btb_jumpTgt_0),
      .btb_jumpTgt_1(btb_jumpTgt_1),
      .btb_jumpTgt_2(btb_jumpTgt_2),
      .btb_jumpTgt_3(btb_jumpTgt_3),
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
      .pd_flush(pd_flush)
    );

    // fq_data 
    // 0: rdVld；1：rkVld；2：rjVld:
    //[7:3] rd; [12:8] rk; [17:13] rj;[47:18] op_pre; [48:79] inst; [80:111] pc

// Fetch Queue
    fq  fq_inst (
    // input signals
    .clock(clock),      
    .reset(reset),
    .flush(cmt_fq_flush),                    //input flush from backend yes

    // predecode interface
    .enq_valid_0(enq_valid_0),      //input 1st instruction valid yes
    .enq_bits_0(enq_bits_0),         //yes
    .enq_valid_1(enq_valid_1),      //input 2nd instruction valid yes
    .enq_bits_1(enq_bits_1),         //yes
    .enq_valid_2(enq_valid_2),      //input 3rd instruction valid yes
    .enq_bits_2(enq_bits_2),         //yes
    .enq_valid_3(enq_valid_3),      //input 4th instruction valid yes
    .enq_bits_3(enq_bits_3),         //yes
    .enq_ready(enq_ready),          //output fetch queue not full yes

    // rnm & decoder interface
    .io_deq_valid_0(deq_valid_0), //output fetch queue 0 not empty yes
    .io_deq_valid_1(deq_valid_1), //output fetch queue 1 not empty yes
    .io_deq_valid_2(deq_valid_2), //output fetch queue 2 not empty yes
    // .io_deq_valid_3(io_deq_valid_3), //output fetch queue 3 not empty yes
    .io_deq_bits_0(deq_bits_0),         //yes
    .io_deq_bits_1(deq_bits_1),         //yes
    .io_deq_bits_2(deq_bits_2),         //yes
    // .deq_bits_3(deq_bits_3),         //yes
    // .deq_ready_0(deq_ready_0),      //input ready to rnm & decode no
    // .deq_ready_1(deq_ready_1),      //input ready to rnm & decode no
    // .deq_ready_2(deq_ready_2),      //input ready to rnm & decode no
    // .deq_ready_3(deq_ready_3)       //input ready to rnm & decode no
    .deq_ready(deq_ready)            //input ready to rnm & decode no
  );

  // deq_ready需要的条件: 1. free list not full; 2. dispatch ok
  assign enq_bits_0 = fq_data_0;
  assign enq_bits_1 = fq_data_1;
  assign enq_bits_2 = fq_data_2;
  assign enq_bits_3 = fq_data_3;


  // logic [3:0] mask;
  // logic circle_1;
  // logic circle_2;
  // logic circle_3;
  // logic circle_4;
  logic fl_rdVld_select_0;
  logic fl_rdVld_select_1;
  logic fl_rdVld_select_2;
  logic rjVld_select_0;
  logic rjVld_select_1;
  logic rjVld_select_2;
  logic rkVld_select_0;
  logic rkVld_select_1;
  logic rkVld_select_2;
  logic [4:0] rj_select_0;
  logic [4:0] rj_select_1;
  logic [4:0] rj_select_2;
  logic [4:0] rk_select_0;
  logic [4:0] rk_select_1;
  logic [4:0] rk_select_2;
  logic [4:0] rd_select_0;
  logic [4:0] rd_select_1;
  logic [4:0] rd_select_2;

  logic [62:0] inst_select_0;
  logic [62:0] inst_select_1;
  logic [62:0] inst_select_2;
  logic [31:0] pc_select_0;
  logic [31:0] pc_select_1; 
  logic [31:0] pc_select_2;
  logic rj_1_eq_rd_0;
  logic rk_1_eq_rd_0;
  logic rj_2_eq_rd_0;
  logic rk_2_eq_rd_0;
  logic rj_2_eq_rd_1;
  logic rk_2_eq_rd_1;
  logic rd_1_eq_rd_0;
  logic rd_2_eq_rd_0;
  logic rd_2_eq_rd_1;
 
  logic fl_ok;

  logic [31:0] badv_0;
  logic [31:0] badv_1;
  logic [31:0] badv_2;

  logic tlb_excep_valid_0;
  logic tlb_excep_valid_1;
  logic tlb_excep_valid_2;


  // always @ (posedge clock) begin
    // if(reset) begin
      // mask <= 4'b1110;
    // end
    // else begin
      // mask <= {mask[2:0], mask[3]};
    // end
  // end
  // fq_data 
    // 0: rdVld；1：rkVld；2：rjVld:
    //[7:3] rd; [12:8] rk; [17:13] rj;[47:18] op_pre; [48:79] inst; [80:111] pc
  assign rj_1_eq_rd_0 = rjVld_select_1 & fl_rdVld_select_0 & ~(|(rj_select_1 ^ rd_select_0));
  assign rk_1_eq_rd_0 = rkVld_select_1 & fl_rdVld_select_0 & ~(|(rk_select_1 ^ rd_select_0));
  assign rj_2_eq_rd_0 = rjVld_select_2 & fl_rdVld_select_0 & ~(|(rj_select_2 ^ rd_select_0));
  assign rk_2_eq_rd_0 = rkVld_select_2 & fl_rdVld_select_0 & ~(|(rk_select_2 ^ rd_select_0));
  assign rj_2_eq_rd_1 = rjVld_select_2 & fl_rdVld_select_1 & ~(|(rj_select_2 ^ rd_select_1));
  assign rk_2_eq_rd_1 = rkVld_select_2 & fl_rdVld_select_1 & ~(|(rk_select_2 ^ rd_select_1));
  assign rd_1_eq_rd_0 = fl_rdVld_select_1 & fl_rdVld_select_0 & ~(|(rd_select_1 ^ rd_select_0));
  assign rd_2_eq_rd_0 = fl_rdVld_select_2 & fl_rdVld_select_0 & ~(|(rd_select_2 ^ rd_select_0));
  assign rd_2_eq_rd_1 = fl_rdVld_select_2 & fl_rdVld_select_1 & ~(|(rd_select_2 ^ rd_select_1));

  assign Psrc_rj_0 = prj_0;
  assign Psrc_rk_0 = prk_0;
  assign Psrc_rj_1 = rj_1_eq_rd_0 ? fl_deq_bits_0 : prj_1;
  assign Psrc_rk_1 = rk_1_eq_rd_0 ? fl_deq_bits_0 : prk_1;
  assign Psrc_rj_2 = rj_2_eq_rd_1 ? fl_deq_bits_1 :
                     rj_2_eq_rd_0 ? fl_deq_bits_0 : prj_2;
  assign Psrc_rk_2 = rk_2_eq_rd_1 ? fl_deq_bits_1 :
                     rk_2_eq_rd_0 ? fl_deq_bits_0 : prk_2;

  assign OPreg_0 = pprd_0;
  assign OPreg_1 = rd_1_eq_rd_0 ? fl_deq_bits_0:
                    pprd_1;
  assign OPreg_2 = rd_2_eq_rd_1 ? fl_deq_bits_1 :
                   rd_2_eq_rd_0 ? fl_deq_bits_0 : pprd_2;

  // assign circle_1 = mask[3] & mask[2] & mask[1] & ~mask[0];
  // assign circle_2 = mask[3] & mask[2] & ~mask[1] & mask[0];
  // assign circle_3 = mask[3] & ~mask[2] & mask[1] & mask[0];
  // assign circle_4 = ~mask[3] & mask[2] & mask[1] & mask[0];

  assign fl_rdVld_select_0 = deq_bits_0[0];
  assign fl_rdVld_select_1 = deq_bits_1[0];
  assign fl_rdVld_select_2 = deq_bits_2[0];

  assign rkVld_select_0 = deq_bits_0[1];
  assign rkVld_select_1 = deq_bits_1[1];
  assign rkVld_select_2 = deq_bits_2[1];
  
  assign rjVld_select_0 = deq_bits_0[2];
  assign rjVld_select_1 = deq_bits_1[2];
  assign rjVld_select_2 = deq_bits_2[2];

  assign rd_select_0 = deq_bits_0[7:3];
  assign rd_select_1 = deq_bits_1[7:3];
  assign rd_select_2 = deq_bits_2[7:3];

  assign rk_select_0 = deq_bits_0[12:8];
  assign rk_select_1 = deq_bits_1[12:8];
  assign rk_select_2 = deq_bits_2[12:8];

  assign rj_select_0 = deq_bits_0[17:13];  
  assign rj_select_1 = deq_bits_1[17:13];
  assign rj_select_2 = deq_bits_2[17:13];

  assign inst_select_0 = deq_bits_0[80:18];
  assign inst_select_1 = deq_bits_1[80:18];
  assign inst_select_2 = deq_bits_2[80:18];

  assign pc_select_0 = deq_bits_0[112:81];
  assign pc_select_1 = deq_bits_1[112:81];
  assign pc_select_2 = deq_bits_2[112:81];

  assign io_jumpType_0 = deq_bits_0[146:145];
  assign io_jumpType_1 = deq_bits_1[146:145];
  assign io_jumpType_2 = deq_bits_2[146:145];

  assign io_jumpTgt_0 = deq_bits_0[144:113];
  assign io_jumpTgt_1 = deq_bits_1[144:113];
  assign io_jumpTgt_2 = deq_bits_2[144:113];

  assign tlb_excep_valid_0 = deq_bits_0[147];
  assign tlb_excep_valid_1 = deq_bits_1[147];
  assign tlb_excep_valid_2 = deq_bits_2[147];

  assign io_pc_0 = pc_select_0;
  assign io_pc_1 = pc_select_1;
  assign io_pc_2 = pc_select_2;

  assign io_op_0 = op_0;
  assign io_op_1 = op_1;
  assign io_op_2 = op_2;

  assign io_func_0 = func_0;
  assign io_func_1 = func_1;
  assign io_func_2 = func_2;

  assign io_imm_0 = imm_0;
  assign io_imm_1 = imm_1;
  assign io_imm_2 = imm_2;

  assign io_rd_0 = rd_select_0;
  assign io_rd_1 = rd_select_1;
  assign io_rd_2 = rd_select_2;

  assign io_prd_0 = fl_deq_bits_0;
  assign io_prd_1 = fl_deq_bits_1;
  assign io_prd_2 = fl_deq_bits_2;

  assign io_pprd_0 = OPreg_0;
  assign io_pprd_1 = OPreg_1;
  assign io_pprd_2 = OPreg_2;

  assign io_rjVld_0 = rjVld_select_0;
  assign io_rjVld_1 = rjVld_select_1;
  assign io_rjVld_2 = rjVld_select_2;

  assign io_rkVld_0 = rkVld_select_0;
  assign io_rkVld_1 = rkVld_select_1;
  assign io_rkVld_2 = rkVld_select_2;

  assign io_prk_0 = Psrc_rk_0;
  assign io_prk_1 = Psrc_rk_1;
  assign io_prk_2 = Psrc_rk_2;

  assign io_prj_0 = Psrc_rj_0;
  assign io_prj_1 = Psrc_rj_1;
  assign io_prj_2 = Psrc_rj_2;

  assign io_rdVld_0 = fl_rdVld_select_0;
  assign io_rdVld_1 = fl_rdVld_select_1;
  assign io_rdVld_2 = fl_rdVld_select_2;


  // assign deq_bits_0_select = {`Fetch_Queue_Width{circle_1}} & deq_bits_0 |
                            //  {`Fetch_Queue_Width{circle_2}} & deq_bits_3 |
                            //  {`Fetch_Queue_Width{circle_3}} & deq_bits_2 |
                            //  {`Fetch_Queue_Width{circle_4}} & deq_bits_1;

  // assign deq_bits_1_select = {`Fetch_Queue_Width{circle_1}} & deq_bits_1 |
                            //  {`Fetch_Queue_Width{circle_2}} & deq_bits_0 |
                            //  {`Fetch_Queue_Width{circle_3}} & deq_bits_3 |
                            //  {`Fetch_Queue_Width{circle_4}} & deq_bits_2;

  // assign deq_bits_2_select = {`Fetch_Queue_Width{circle_1}} & deq_bits_2 |
                            //  {`Fetch_Queue_Width{circle_2}} & deq_bits_1 |
                            //  {`Fetch_Queue_Width{circle_3}} & deq_bits_0 |
                            //  {`Fetch_Queue_Width{circle_4}} & deq_bits_3;

  // assign io_deq_valid_0_select = circle_1 & io_deq_valid_0 & deq_bits_0[`Fetch_Queue_Width-1] |
                                //  circle_2 & io_deq_valid_3 & deq_bits_3[`Fetch_Queue_Width-1] |
                                //  circle_3 & io_deq_valid_2 & deq_bits_2[`Fetch_Queue_Width-1] |
                                //  circle_4 & io_deq_valid_1 & deq_bits_1[`Fetch_Queue_Width-1];

  // assign io_deq_valid_1_select = circle_1 & io_deq_valid_1 & deq_bits_1[`Fetch_Queue_Width-1]|
                                //  circle_2 & io_deq_valid_0 & deq_bits_0[`Fetch_Queue_Width-1] |
                                //  circle_3 & io_deq_valid_3 & deq_bits_3[`Fetch_Queue_Width-1] |
                                //  circle_4 & io_deq_valid_2 & deq_bits_2[`Fetch_Queue_Width-1];

  // assign io_deq_valid_2_select = circle_1 & io_deq_valid_2 & deq_bits_2[`Fetch_Queue_Width-1]|
                                //  circle_2 & io_deq_valid_1 & deq_bits_1[`Fetch_Queue_Width-1] |
                                //  circle_3 & io_deq_valid_0 & deq_bits_0[`Fetch_Queue_Width-1] |
                                //  circle_4 & io_deq_valid_3 & deq_bits_3[`Fetch_Queue_Width-1];

                        



 assign fl_deq_ready_0 = io_deq_valid_0 & fl_rdVld_select_0 & ~dis_stall;
 assign fl_deq_ready_1 = io_deq_valid_1 & fl_rdVld_select_1 & ~dis_stall;
 assign fl_deq_ready_2 = io_deq_valid_2 & fl_rdVld_select_2 & ~dis_stall;

 assign rdVld_0 = io_deq_valid_0 & deq_ready & fl_rdVld_select_0;
 assign rdVld_1 = io_deq_valid_1 & deq_ready & fl_rdVld_select_1;
 assign rdVld_2 = io_deq_valid_2 & deq_ready & fl_rdVld_select_2;

 

 assign fl_0_ok = (fl_rdVld_select_0 & fl_deq_valid) | ~fl_rdVld_select_0;
 assign fl_1_ok = (fl_rdVld_select_1 & fl_deq_valid) | ~fl_rdVld_select_1;
 assign fl_2_ok = (fl_rdVld_select_2 & fl_deq_valid) | ~fl_rdVld_select_2;
 assign fl_ok = fl_0_ok & fl_1_ok & fl_2_ok;
 assign deq_ready = fl_ok & ~dis_stall;

  // deq_ready_0, deq_ready_1, deq_ready_2, deq_ready_3
  // assign deq_ready_0 =  deq_ready & mask[0];
  // assign deq_ready_1 =  deq_ready & mask[1];
  // assign deq_ready_2 =  deq_ready & mask[2];
  // assign deq_ready_3 =  deq_ready & mask[3];

// Free List

    ClusterFL  ClusterFL_inst (
      // input general signals
    .clock(clock),
    .reset(reset),
    .flush(cmt_fl_flush),

    // enq signals
    .fl_enq_valid_0(freelist_enq_valid_0),  //input: Free List 0入队请求 yes
    .fl_enq_valid_1(freelist_enq_valid_1),  //input: Free List 1入队请求 yes
    .fl_enq_valid_2(freelist_enq_valid_2),  //input: Free List 2入队请求 yes
    .fl_enq_bits_0(freelist_enq_bits_0),    //input: Old Preg 0     yes
    .fl_enq_bits_1(freelist_enq_bits_1),    //input: Old Preg 1     yes
    .fl_enq_bits_2(freelist_enq_bits_2),    //input: Old Preg 2     yes
    // .fl_enq_ready_0(fl_enq_ready_0),  //output not full       yes
    // .fl_enq_ready_1(fl_enq_ready_1),  //output not full       yes
    // .fl_enq_ready_2(fl_enq_ready_2),  //output not full       yes
    
    // deq signals
    .fl_deq_bits_0(fl_deq_bits_0),    //output New Preg 0
    .fl_deq_bits_1(fl_deq_bits_1),    //output New Preg 1
    .fl_deq_bits_2(fl_deq_bits_2),    //output New Preg 2
    // .fl_deq_valid_0(fl_deq_valid_0),  //output free list 0 not empty  
    // .fl_deq_valid_1(fl_deq_valid_1),  //output free list 1 not empty  
    // .fl_deq_valid_2(fl_deq_valid_2),   // output free list 2 not empty 
    .fl_deq_valid(fl_deq_valid),
    .fl_deq_ready_0(fl_deq_ready_0),   // input apply for new preg 0 yes
    .fl_deq_ready_1(fl_deq_ready_1),   // input apply for new preg 1 yes
    .fl_deq_ready_2(fl_deq_ready_2),    // input apply for new preg 2 yes
    .commit_Ptr_0(commit_Ptr_0),  //input commit pointer 0
    .commit_Ptr_1(commit_Ptr_1),  //input commit pointer 1
    .commit_Ptr_2(commit_Ptr_2)   //input commit pointer 2
  );


  // RAT 

  RAT  RAT_inst (
    .clock(clock),
    .reset(reset),
    // input logic regs
    // rj, rk, rd of three instructions
    .rj_0(rj_select_0),   //yes
    .rk_0(rk_select_0),   //yes
    .rd_0(rd_select_0),   //yes
    .rj_1(rj_select_1),   //yes
    .rk_1(rk_select_1),   //yes
    .rd_1(rd_select_1),   //yes
    .rj_2(rj_select_2),   //yes
    .rk_2(rk_select_2),   //yes
    .rd_2(rd_select_2),   //yes

    // input rdVld signals
    .rdVld_0(rdVld_0),
    .rdVld_1(rdVld_1),
    .rdVld_2(rdVld_2),

    // input dispatching Preg
    .prd_0(fl_deq_bits_0),    
    .prd_1(fl_deq_bits_1),    
    .prd_2(fl_deq_bits_2),    

    // output renaming Pregs & Old rd Pregs
    .prj_0(prj_0),
    .prj_1(prj_1),
    .prj_2(prj_2),
    .prk_0(prk_0),
    .prk_1(prk_1),
    .prk_2(prk_2),
    .pprd_0(pprd_0),
    .pprd_1(pprd_1),
    .pprd_2(pprd_2),

    // input commit signals
    .cmt_rdVld_0(cmt_rdVld_0),      //yes
    .cmt_rdVld_1(cmt_rdVld_1),    //yes
    .cmt_rd_0(cmt_rd_0),  //yes
    .cmt_rd_1(cmt_rd_1),  //yes
    .cmt_prd_0(cmt_prd_0),    //yes
    .cmt_prd_1(cmt_prd_1),    //yes
    .cmt_flush(cmt_srat_flush) //yes

    `ifdef DIFFTEST_EN
    ,
    .reg_logic(reg_logic)
    `endif
  );

  

  Decoder  Decoder_inst_0 (
    .llbit(llbit),    //yes
    .plv(plv),
    .pc(pc_select_0),   //yes
    .inst(inst_select_0),   //yes
    .tlb_excep_valid(tlb_excep_valid_0),
    // TODO:需要添加tlb异常信号
    .imm(imm_0),        //yes
    .op(op_0),   //yes
    .func(func_0),     //yes
    .predicted_nextpc(predicted_nextpc_0),    //yes
    .badv(badv_0),
    .exception(exception_0)     //yes
  );

  Decoder  Decoder_inst_1 (
    .llbit(llbit),    //yes
    .plv(plv),
    .pc(pc_select_1),   //yes
    .inst(inst_select_1),
    .tlb_excep_valid(tlb_excep_valid_1),
    // TODO:需要添加tlb异常信号
    .imm(imm_1),
    .op(op_1),   //yes
    .func(func_1),     //yes 
    .predicted_nextpc(predicted_nextpc_1),    //yes
    .badv(badv_1),
    .exception(exception_1)     //yes
  );

  Decoder  Decoder_inst_2 (
    .llbit(llbit),
    .plv(plv),
    .pc(pc_select_2),   //yes
    .inst(inst_select_2),   //yes
    .tlb_excep_valid(tlb_excep_valid_2),
    // TODO:需要添加tlb异常信号
    .imm(imm_2),     //yes  
    .op(op_2),   //yes
    .func(func_2),     //yes
    .predicted_nextpc(predicted_nextpc_2),    //yes
    .badv(badv_2),
    .exception(exception_2)     //yes
  );  //yes


  assign counter = {fl_enq_valid_0  & fl_enq_valid_1 ,
                    fl_enq_valid_0 | fl_enq_valid_1 }; 




 always @ (*) begin
  casez(counter)
  2'b00: begin
    casez_tmp = enq_Ptr_0;
  end
  2'b01: begin
    casez_tmp = {enq_Ptr_0[1],enq_Ptr_0[0],enq_Ptr_0[2]};
  end
  2'b11: begin
    casez_tmp = {enq_Ptr_0[0],enq_Ptr_0[2:1]};
  end
  default: begin
    casez_tmp = enq_Ptr_0;
  end
  endcase
 end

 always @ (*) begin
  casez(counter)
  2'b00: begin
    casez_tmp_0 = enq_Ptr_1;
  end
  2'b01: begin
    casez_tmp_0 = {enq_Ptr_1[1],enq_Ptr_1[0],enq_Ptr_1[2]};
  end
  2'b11: begin
    casez_tmp_0 = {enq_Ptr_1[0],enq_Ptr_1[2:1]};
  end
  default: begin
    casez_tmp_0 = enq_Ptr_1;
  end
  endcase
 end

 always @ (*) begin
  casez(counter)
  2'b00: begin
    casez_tmp_1 = commit_Ptr_0;
  end
  2'b01:begin
    casez_tmp_1 = {commit_Ptr_0[1],commit_Ptr_0[0],commit_Ptr_0[2]};
  end
  2'b11: begin
    casez_tmp_1 = {commit_Ptr_0[0],commit_Ptr_0[2:1]};
  end
  default: begin
    casez_tmp_1 = commit_Ptr_0;
  end
  endcase
 end

 always @ (*) begin
  casez(counter)
  2'b00: begin
    casez_tmp_2 = commit_Ptr_1;
  end
  2'b01: begin
    casez_tmp_2 = {commit_Ptr_1[1],commit_Ptr_1[0],commit_Ptr_1[2]};
  end
  2'b11: begin
    casez_tmp_2 = {commit_Ptr_1[0],commit_Ptr_1[2:1]};
  end
  default: begin
    casez_tmp_2 = commit_Ptr_1;
  end
  endcase
 end

  always @ (*) begin
  casez(counter)
  2'b00: begin
    casez_tmp_3 = commit_Ptr_2;
  end
  2'b01: begin
    casez_tmp_3 = {commit_Ptr_2[1],commit_Ptr_2[0],commit_Ptr_2[2]};
  end
  2'b11: begin
    casez_tmp_3 = {commit_Ptr_2[0],commit_Ptr_2[2:1]};
  end
  default: begin
    casez_tmp_3 = commit_Ptr_2;
  end
  endcase
  end


  always @ (posedge clock) begin
    if(reset) begin
      enq_Ptr_0 <= 3'b001;
      enq_Ptr_1 <= 3'b010;
      commit_Ptr_0 <= 3'b001;
      commit_Ptr_1 <= 3'b010;
      commit_Ptr_2 <= 3'b100;
    end
    else begin
      enq_Ptr_0 <= casez_tmp;
      enq_Ptr_1 <= casez_tmp_0;
      commit_Ptr_0 <= casez_tmp_1;
      commit_Ptr_1 <= casez_tmp_2;
      commit_Ptr_2 <= casez_tmp_3;
    end  
  end

  assign freelist_enq_valid_0 = fl_enq_valid_0_phy & enq_Ptr_0[0] | fl_enq_valid_1_phy & enq_Ptr_1[0];
  assign freelist_enq_valid_1 = fl_enq_valid_0_phy & enq_Ptr_0[1] | fl_enq_valid_1_phy & enq_Ptr_1[1];
  assign freelist_enq_valid_2 = fl_enq_valid_0_phy & enq_Ptr_0[2] | fl_enq_valid_1_phy & enq_Ptr_1[2];

  assign freelist_enq_bits_0 = fl_enq_bits_0_phy & {`Preg_FL_Width{enq_Ptr_0[0]}} |
                               fl_enq_bits_1_phy & {`Preg_FL_Width{enq_Ptr_1[0]}};
  assign freelist_enq_bits_1 = fl_enq_bits_0_phy & {`Preg_FL_Width{enq_Ptr_0[1]}} |
                               fl_enq_bits_1_phy & {`Preg_FL_Width{enq_Ptr_1[1]}};
  assign freelist_enq_bits_2 = fl_enq_bits_0_phy & {`Preg_FL_Width{enq_Ptr_0[2]}} |
                               fl_enq_bits_1_phy & {`Preg_FL_Width{enq_Ptr_1[2]}};

  assign io_badv_0 = badv_0;
  assign io_badv_1 = badv_1;
  assign io_badv_2 = badv_2;

  assign io_inst_0 = inst_select_0[62:31];
  assign io_inst_1 = inst_select_1[62:31];
  assign io_inst_2 = inst_select_2[62:31];
endmodule