`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/03 00:01:19
// Design Name: 
// Module Name: Clusterpredecode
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

module Clusterpredecode(
  input logic clock,
  input logic reset,
    //Icache interface
    input logic r_cache_valid,
    input logic miss,
    input logic flush,
    input  logic [31:0] pc,
    input logic [31:0] inst_0,
    input logic [31:0] inst_1,
    input logic [31:0] inst_2,
    input logic [31:0] inst_3,
    output logic flush_pre,
    output logic [31:0] pre_dest,
    input logic tlb_excep_valid,
    // TODO: 添加tlb异常端口

    // Fetch_Queue interface
    output logic [`Fetch_Queue_Width-1:0] fq_data_0,
    output logic [`Fetch_Queue_Width-1:0] fq_data_1,
    output logic [`Fetch_Queue_Width-1:0] fq_data_2,
    output logic [`Fetch_Queue_Width-1:0] fq_data_3,
    input logic enq_ready,  //未满
     //申请入队
    output logic enq_valid_0,  
    output logic enq_valid_1,
    output logic enq_valid_2,
    output logic enq_valid_3

    ,
    input logic [3:0] pc_validMask,
    input logic [31:0] btb_jumpTgt_0,
    input logic [31:0] btb_jumpTgt_1,
    input logic [31:0] btb_jumpTgt_2,
    input logic [31:0] btb_jumpTgt_3,
    output logic pd_gs_isBr_0,
    output logic pd_gs_isBr_1,
    output logic pd_gs_isBr_2,
    output logic pd_gs_isBr_3,
    output logic pd_gs_jumpEn_0,
    output logic pd_gs_jumpEn_1,
    output logic pd_gs_jumpEn_2,
    output logic pd_gs_jumpEn_3,
    output logic [1:0] pd_ras_predType,
    output logic [31:0] pd_ras_pc,
    output logic pd_flush
    );

    

    logic enq_valid;

    assign enq_valid = enq_valid_0 | enq_valid_1 | enq_valid_2 | enq_valid_3;
    logic r_cache_valid_0;
    logic r_cache_valid_1;
    logic r_cache_valid_2;
    logic r_cache_valid_3;

    logic is_b_0;
    logic is_b_1;
    logic is_b_2;
    logic is_b_3;

    logic [31:0] pre_dest_0;
    logic [31:0] pre_dest_1;
    logic [31:0] pre_dest_2;
    logic [31:0] pre_dest_3;

    logic inst_valid_0;
    logic inst_valid_1;
    logic inst_valid_2;
    logic inst_valid_3;

    logic [3:0] counter;
    logic counter_bit_0;
    logic counter_bit_1;
    logic counter_bit_2;
    logic counter_bit_3;

    logic [3:0] enqPtr_0;
    logic [3:0] enqPtr_1;
    logic [3:0] enqPtr_2;
    logic [3:0] enqPtr_3;

    logic [3:0] casez_tmp;
    logic [3:0] casez_tmp_0;
    logic [3:0] casez_tmp_1;
    logic [3:0] casez_tmp_2;

    logic enq_valid_pre_0;
    logic enq_valid_pre_1;
    logic enq_valid_pre_2;
    logic enq_valid_pre_3;

    logic [`Fetch_Queue_Width-1:0] pre_data_0;
    logic [`Fetch_Queue_Width-1:0] pre_data_1;
    logic [`Fetch_Queue_Width-1:0] pre_data_2;
    logic [`Fetch_Queue_Width-1:0] pre_data_3;

    logic [1:0] pd_gs_jumpType_0;
    logic [1:0] pd_gs_jumpType_1;
    logic [1:0] pd_gs_jumpType_2;
    logic [1:0] pd_gs_jumpType_3;

    // true request to the fetch queue
    assign counter_bit_0 = enq_ready & (enq_valid_pre_0 | enq_valid_pre_1 | enq_valid_pre_2 | enq_valid_pre_3);
    assign counter_bit_1 = enq_ready & ((enq_valid_pre_3 & enq_valid_pre_2) | 
                              (enq_valid_pre_1 & enq_valid_pre_0) |
                              (enq_valid_pre_3 & enq_valid_pre_0) |
                              (enq_valid_pre_3 & enq_valid_pre_1) | 
                              (enq_valid_pre_2 & enq_valid_pre_0) |
                              (enq_valid_pre_2 & enq_valid_pre_1));
    assign counter_bit_2 = enq_ready & ((enq_valid_pre_3 & enq_valid_pre_2 & enq_valid_pre_0) |
                            (enq_valid_pre_3 & enq_valid_pre_2 & enq_valid_pre_1) |
                            (enq_valid_pre_3 & enq_valid_pre_1 & enq_valid_pre_0) |
                            (enq_valid_pre_2 & enq_valid_pre_1 & enq_valid_pre_0));
    assign counter_bit_3 = enq_ready & (enq_valid_pre_3 & enq_valid_pre_2 & enq_valid_pre_1 & enq_valid_pre_0);

    assign enq_valid_0 = (enqPtr_0[0] & counter_bit_0) | 
                         (enqPtr_1[0] & counter_bit_1) | 
                         (enqPtr_2[0] & counter_bit_2) | 
                         (enqPtr_3[0] & counter_bit_3);
    assign enq_valid_1 = (enqPtr_0[1] & counter_bit_0) | 
                         (enqPtr_1[1] & counter_bit_1) | 
                         (enqPtr_2[1] & counter_bit_2) | 
                         (enqPtr_3[1] & counter_bit_3);
    assign enq_valid_2 = (enqPtr_0[2] & counter_bit_0) | 
                         (enqPtr_1[2] & counter_bit_1) | 
                         (enqPtr_2[2] & counter_bit_2) | 
                         (enqPtr_3[2] & counter_bit_3);
    assign enq_valid_3 = (enqPtr_0[3] & counter_bit_0) | 
                         (enqPtr_1[3] & counter_bit_1) | 
                         (enqPtr_2[3] & counter_bit_2) | 
                         (enqPtr_3[3] & counter_bit_3);

    always @ (*) begin
      casez(counter)
      4'b0000 : 
      casez_tmp = enqPtr_0;
      4'b0001 :
      casez_tmp = {enqPtr_0[2:0], enqPtr_0[3]};
      4'b0011 :
      casez_tmp = {enqPtr_0[1:0], enqPtr_0[3:2]};
      4'b0111 :
      casez_tmp = {enqPtr_0[0], enqPtr_0[3:1]};
      default :
      casez_tmp = enqPtr_0;
      endcase
    end

    always @ (*) begin
      casez(counter)
      4'b0000 : 
      casez_tmp_0 = enqPtr_1;
      4'b0001 :
      casez_tmp_0 = {enqPtr_1[2:0], enqPtr_1[3]};
      4'b0011 :
      casez_tmp_0 = {enqPtr_1[1:0], enqPtr_1[3:2]};
      4'b0111 :
      casez_tmp_0 = {enqPtr_1[0], enqPtr_1[3:1]};
      default :
      casez_tmp_0 = enqPtr_1;
      endcase
    end

    always @ (*) begin
      casez(counter)
      4'b0000 : 
      casez_tmp_1 = enqPtr_2;
      4'b0001 :
      casez_tmp_1 = {enqPtr_2[2:0], enqPtr_2[3]};
      4'b0011 :
      casez_tmp_1 = {enqPtr_2[1:0], enqPtr_2[3:2]};
      4'b0111 :
      casez_tmp_1 = {enqPtr_2[0], enqPtr_2[3:1]};
      default :
      casez_tmp_1 = enqPtr_2;
      endcase
    end

    always @ (*) begin
      casez(counter)
      4'b0000 : 
      casez_tmp_2 = enqPtr_3;
      4'b0001 :
      casez_tmp_2 = {enqPtr_3[2:0], enqPtr_3[3]};
      4'b0011 :
      casez_tmp_2 = {enqPtr_3[1:0], enqPtr_3[3:2]};
      4'b0111 :
      casez_tmp_2 = {enqPtr_3[0], enqPtr_3[3:1]};
      default :
      casez_tmp_2 = enqPtr_3;
      endcase
    end

    always @ (posedge clock) begin
      if(reset) begin
        enqPtr_0 <= 4'b0001;
        enqPtr_1 <= 4'b0010;
        enqPtr_2 <= 4'b0100;
        enqPtr_3 <= 4'b1000;
      end
      else if(flush) begin
        enqPtr_0 <= 4'b0001;
        enqPtr_1 <= 4'b0010;
        enqPtr_2 <= 4'b0100;
        enqPtr_3 <= 4'b1000;
      end
      else begin
        if(enq_ready & enq_valid) begin
          enqPtr_0 <=casez_tmp;
          enqPtr_1 <=casez_tmp_0;
          enqPtr_2 <=casez_tmp_1;
          enqPtr_3 <=casez_tmp_2;
        end
      end
      end





    assign counter = {counter_bit_3, counter_bit_2, counter_bit_1, counter_bit_0};



    assign r_cache_valid_0 = r_cache_valid && !miss && !flush &&((pc[3:2] == 2'b00));
    assign r_cache_valid_1 = r_cache_valid && !miss && !flush &&((pc[3:2] == 2'b00) || (pc[3:2] == 2'b01)); 
    assign r_cache_valid_2 = r_cache_valid && !miss && !flush &&((pc[3:2] == 2'b00) || (pc[3:2] == 2'b01) || (pc[3:2] == 2'b10));
    assign r_cache_valid_3 = r_cache_valid && !miss && !flush;

    assign enq_valid_pre_0 = inst_valid_0 ;
    assign enq_valid_pre_1 = inst_valid_1  & (~inst_valid_0 | ~is_b_0);
    assign enq_valid_pre_2 = inst_valid_2  & (~inst_valid_0 | ~is_b_0) & (~inst_valid_1 | ~is_b_1);
    assign enq_valid_pre_3 = inst_valid_3  & (~inst_valid_0 | ~is_b_0) & (~inst_valid_1 | ~is_b_1) & (~inst_valid_2 | ~is_b_2);  

    assign flush_pre = (enq_valid_pre_0 & is_b_0) | (enq_valid_pre_1 & is_b_1) | 
                       (enq_valid_pre_2 & is_b_2) | (enq_valid_pre_3 & is_b_3);
    
    
    assign pre_dest = enq_valid_pre_0 & is_b_0 ? pre_dest_0 :
                      enq_valid_pre_1 & is_b_1 ? pre_dest_1 :
                      enq_valid_pre_2 & is_b_2 ? pre_dest_2 :
                      enq_valid_pre_3 & is_b_3 ? pre_dest_3 : 32'b0;

  
    logic [31:0] pc_0_T;
    logic [31:0] pc_1_T;
    logic [31:0] pc_2_T;
    logic [31:0] pc_3_T;

    assign pc_0_T = {pc[31:4], 2'b00, pc[1:0]};
    assign pc_1_T = {pc[31:4], 2'b01, pc[1:0]};
    assign pc_2_T = {pc[31:4], 2'b10, pc[1:0]};
    assign pc_3_T = {pc[31:4], 2'b11, pc[1:0]};

    predecode  predecode_inst_0 (
        .pc(pc_0_T), // pc
        .inst(inst_0),
        .tlb_excep_valid(tlb_excep_valid), 
        // TODO: 添加tlb异常有效端口
        .r_cache_valid(r_cache_valid_0& pc_validMask[0]),
        .msg(pre_data_0), 
        .is_b(is_b_0),
        .pre_dest(pre_dest_0),
        .inst_valid(inst_valid_0)

        ,

        .pd_gs_isBr(pd_gs_isBr_0),
        .pd_gs_jumpEn(pd_gs_jumpEn_0),
        .pd_gs_jumpType(pd_gs_jumpType_0),
        .btb_jumpTgt(btb_jumpTgt_0)
      );

      predecode  predecode_inst_1 (
        .pc(pc_1_T), // pc + 4
        .inst(inst_1),
        // TODO: 添加tlb异常有效端口
        .tlb_excep_valid(tlb_excep_valid),
        .r_cache_valid(r_cache_valid_1& pc_validMask[1]),
        .msg(pre_data_1),
        .is_b(is_b_1),
        .pre_dest(pre_dest_1),
        .inst_valid(inst_valid_1)

        ,
        .pd_gs_isBr(pd_gs_isBr_1),
        .pd_gs_jumpEn(pd_gs_jumpEn_1),
        .pd_gs_jumpType(pd_gs_jumpType_1),
        .btb_jumpTgt(btb_jumpTgt_1)
      );

      predecode  predecode_inst_2 (
    .pc(pc_2_T),      //pc + 8
    .inst(inst_2),
    .tlb_excep_valid(tlb_excep_valid),
    // TODO: 添加tlb异常有效端口
    .r_cache_valid(r_cache_valid_2& pc_validMask[2]),
    .msg(pre_data_2),
    .is_b(is_b_2),
    .pre_dest(pre_dest_2),
    .inst_valid(inst_valid_2)

    ,
    .pd_gs_isBr(pd_gs_isBr_2),
    .pd_gs_jumpEn(pd_gs_jumpEn_2),
    .pd_gs_jumpType(pd_gs_jumpType_2),
    .btb_jumpTgt(btb_jumpTgt_2)
  );

  predecode  predecode_inst_3 (
    .pc(pc_3_T),  //pc + 12
    .inst(inst_3),
    // TODO: 添加tlb异常有效端口
    .tlb_excep_valid(tlb_excep_valid),
    .r_cache_valid(r_cache_valid_3& pc_validMask[3]),
    .msg(pre_data_3),
    .is_b(is_b_3),
    .pre_dest(pre_dest_3),
    .inst_valid(inst_valid_3)

    ,
    .pd_gs_isBr(pd_gs_isBr_3),
    .pd_gs_jumpEn(pd_gs_jumpEn_3),
    .pd_gs_jumpType(pd_gs_jumpType_3),
    .btb_jumpTgt(btb_jumpTgt_3)
  );


  wire [(`Fetch_Queue_Width-1):0] fq_data_0_T;
  wire [(`Fetch_Queue_Width-1):0] fq_data_1_T;
  wire [(`Fetch_Queue_Width-1):0] fq_data_2_T;
  wire [(`Fetch_Queue_Width-1):0] fq_data_3_T;
  // assign fq_data_0 =  {`Fetch_Queue_Width{enqPtr_0[0]}} & pre_data_0 |
  //                     {`Fetch_Queue_Width{enqPtr_1[0]}} & pre_data_1 |
  //                     {`Fetch_Queue_Width{enqPtr_2[0]}} & pre_data_2 |
  //                     {`Fetch_Queue_Width{enqPtr_3[0]}} & pre_data_3;
  
  // assign fq_data_1 = {`Fetch_Queue_Width{enqPtr_0[1]}} & pre_data_0 |
  //                     {`Fetch_Queue_Width{enqPtr_1[1]}} & pre_data_1 |
  //                     {`Fetch_Queue_Width{enqPtr_2[1]}} & pre_data_2 |
  //                     {`Fetch_Queue_Width{enqPtr_3[1]}} & pre_data_3;

  // assign fq_data_2 = {`Fetch_Queue_Width{enqPtr_0[2]}} & pre_data_0 |
  //                     {`Fetch_Queue_Width{enqPtr_1[2]}} & pre_data_1 |
  //                     {`Fetch_Queue_Width{enqPtr_2[2]}} & pre_data_2 |
  //                     {`Fetch_Queue_Width{enqPtr_3[2]}} & pre_data_3;

  // assign fq_data_3 = {`Fetch_Queue_Width{enqPtr_0[3]}} & pre_data_0 |
  //                     {`Fetch_Queue_Width{enqPtr_1[3]}} & pre_data_1 |
  //                     {`Fetch_Queue_Width{enqPtr_2[3]}} & pre_data_2 |
  //                     {`Fetch_Queue_Width{enqPtr_3[3]}} & pre_data_3;
    assign fq_data_0 =  {`Fetch_Queue_Width{enqPtr_0[0]}} & fq_data_0_T |
                      {`Fetch_Queue_Width{enqPtr_1[0]}} & fq_data_1_T |
                      {`Fetch_Queue_Width{enqPtr_2[0]}} & fq_data_2_T |
                      {`Fetch_Queue_Width{enqPtr_3[0]}} & fq_data_3_T;

  assign fq_data_1 = {`Fetch_Queue_Width{enqPtr_0[1]}} & fq_data_0_T |
                      {`Fetch_Queue_Width{enqPtr_1[1]}} & fq_data_1_T |
                      {`Fetch_Queue_Width{enqPtr_2[1]}} & fq_data_2_T |
                      {`Fetch_Queue_Width{enqPtr_3[1]}} & fq_data_3_T;

  assign fq_data_2 = {`Fetch_Queue_Width{enqPtr_0[2]}} & fq_data_0_T |
                      {`Fetch_Queue_Width{enqPtr_1[2]}} & fq_data_1_T |
                      {`Fetch_Queue_Width{enqPtr_2[2]}} & fq_data_2_T |
                      {`Fetch_Queue_Width{enqPtr_3[2]}} & fq_data_3_T;

  assign fq_data_3 = {`Fetch_Queue_Width{enqPtr_0[3]}} & fq_data_0_T |
                      {`Fetch_Queue_Width{enqPtr_1[3]}} & fq_data_1_T |
                      {`Fetch_Queue_Width{enqPtr_2[3]}} & fq_data_2_T |
                      {`Fetch_Queue_Width{enqPtr_3[3]}} & fq_data_3_T;

  assign fq_data_0_T = {`Fetch_Queue_Width{inst_valid_0}}& pre_data_0|
                      {`Fetch_Queue_Width{inst_valid_1&(~inst_valid_0)}}& pre_data_1|
                      {`Fetch_Queue_Width{inst_valid_2&(~inst_valid_0&~inst_valid_1)}}& pre_data_2|
                      {`Fetch_Queue_Width{inst_valid_3&(~inst_valid_0&~inst_valid_1&~inst_valid_2)}}& pre_data_3;
  
  assign fq_data_1_T = {`Fetch_Queue_Width{inst_valid_0&inst_valid_1}}& pre_data_1|
                      {`Fetch_Queue_Width{inst_valid_2&((inst_valid_0&~inst_valid_1)|(inst_valid_1&~inst_valid_0))}}& pre_data_2|
                      {`Fetch_Queue_Width{inst_valid_3&((inst_valid_0&~inst_valid_1&~inst_valid_2)|(inst_valid_1&~inst_valid_0&~inst_valid_2)|(inst_valid_2&~inst_valid_0&~inst_valid_1))}}& pre_data_3;

  assign fq_data_2_T = {`Fetch_Queue_Width{inst_valid_0&inst_valid_1&inst_valid_2}}& pre_data_2|
                      {`Fetch_Queue_Width{inst_valid_3&((inst_valid_0&inst_valid_1&~inst_valid_2)|(~inst_valid_1&inst_valid_0&inst_valid_2)|(inst_valid_2&~inst_valid_0&inst_valid_1))}}& pre_data_3;

  assign fq_data_3_T = {`Fetch_Queue_Width{inst_valid_0&inst_valid_1&inst_valid_2&inst_valid_3}}& pre_data_3;


  assign pd_flush = flush_pre | (&pd_gs_jumpType_0) | (&pd_gs_jumpType_1) | (&pd_gs_jumpType_2) | (&pd_gs_jumpType_3);

  assign pd_ras_predType = pd_gs_jumpEn_0? pd_gs_jumpType_0 :
                          pd_gs_jumpEn_1? pd_gs_jumpType_1 :
                          pd_gs_jumpEn_2? pd_gs_jumpType_2 :
                          pd_gs_jumpEn_3? pd_gs_jumpType_3 : 2'b0;

  assign pd_ras_pc = pd_gs_jumpEn_0? pc_0_T :
                     pd_gs_jumpEn_1? pc_1_T :
                     pd_gs_jumpEn_2? pc_2_T :
                     pd_gs_jumpEn_3? pc_3_T : 32'b0;

endmodule
