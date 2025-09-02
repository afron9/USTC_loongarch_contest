`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/19 15:42:19
// Design Name: 
// Module Name: predict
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


module predict(
    input clk,
    input rst,
    input [31:0] pc,
    // output pc_JumpEnPred_0,
    // output pc_JumpEnPred_1,
    // output pc_JumpEnPred_2,
    // output pc_JumpEnPred_3,
    output [31:0] btb_jumpTgt_0,
    output [31:0] btb_jumpTgt_1,
    output [31:0] btb_jumpTgt_2,
    output [31:0] btb_jumpTgt_3,

    // output btb_rValid_0,
    // output btb_rValid_1,
    // output btb_rValid_2,
    // output btb_rValid_3,

    // input [31:0] pc_0,
    // input [31:0] pc_1,
    // input [31:0] pc_2,
    // input [31:0] pc_3,

    output [3:0]pc_validMask,

    output npc_flush,
    // output [31:0] npc_pc,
    // output [31:0] npc_jumpOffset,
    // output [1:0] npc_predType,
    output [31:0] npc_pr,
    input pd_gs_isBr_0,
    input pd_gs_isBr_1,
    input pd_gs_isBr_2,
    input pd_gs_isBr_3,
    input pd_gs_jumpEn_0,
    input pd_gs_jumpEn_1,
    input pd_gs_jumpEn_2,
    input pd_gs_jumpEn_3,

    input [1:0] pd_ras_predType,
    input [31:0] pd_ras_pc,
    // output [31:0] pd_ras_returnOffset,
    input pd_flush,

    // input [31:0] cmt_gs_pc,
    // input cmt_gs_jumpEn,
    // input [1:0] cmt_gs_predType,
    // input cmt_gs_flush,
    // input [31:0] cmt_btb_pc,
    input [31:0] cmt_btb_jumpTgt,
    // input [1:0] cmt_btb_predType,
    // input cmt_btb_jumpEn,
    // input [1:0] cmt_ras_predType,
    // input [31:0] cmt_ras_pc,
    input [31:0] cmt_pc,
    input cmt_flush,
    input [1:0] cmt_predType,
    input cmt_jumpEn,

    // input cmt_ras_flush,
    // input fte_fcStall,
    // input fte_pdStall
    input Stall

);

    wire [31:0] pc_0;
    wire [31:0] pc_1;
    wire [31:0] pc_2;
    wire [31:0] pc_3;
    wire [31:0] pc_4;
    assign pc_0 = pc;
    assign pc_1 = pc + 4;
    assign pc_2 = pc + 8;
    assign pc_3 = pc + 12;
    assign pc_4 = pc + 16;


    wire [31:0]btb_ras_returnOffset;
    wire [31:0]btb_pc_jumpTgt_0;
    wire [31:0]btb_pc_jumpTgt_1;
    wire [31:0]btb_pc_jumpTgt_2;
    wire [31:0]btb_pc_jumpTgt_3;
    wire [1:0]btb_pc_predType_0;
    wire [1:0]btb_pc_predType_1;
    wire [1:0]btb_pc_predType_2;
    wire [1:0]btb_pc_predType_3;
    wire [1:0]btb_ras_predType_0;
    wire [1:0]btb_ras_predType_1;
    wire [1:0]btb_ras_predType_2;
    wire [1:0]btb_ras_predType_3;

    wire [31:0] npc_pc;
    wire [31:0] npc_jumpOffset;
    wire [1:0] npc_predType;
    wire [31:0] pd_ras_returnOffset;
    wire fte_fcStall;
    wire fte_pdStall;
    wire pc_JumpEnPred_0;
    wire pc_JumpEnPred_1;
    wire pc_JumpEnPred_2;
    wire pc_JumpEnPred_3;


    wire btb_jumpCandidate_0;
    wire btb_jumpCandidate_1;
    wire btb_jumpCandidate_2;
    wire btb_jumpCandidate_3;
    wire [1:0] btb_predType_0;
    wire [1:0] btb_predType_1;
    wire [1:0] btb_predType_2;
    wire [1:0] btb_predType_3;
    // wire gs_jumpEnPredict_0;
    // wire gs_jumpEnPredict_1;
    // wire gs_jumpEnPredict_2;
    // wire gs_jumpEnPredict_3;

    wire gs_btb_jumpEnPredict_0;
    wire gs_btb_jumpEnPredict_1;
    wire gs_btb_jumpEnPredict_2;
    wire gs_btb_jumpEnPredict_3;

    wire gs_ras_jumpEnPred_0;
    wire gs_ras_jumpEnPred_1;
    wire gs_ras_jumpEnPred_2;
    wire gs_ras_jumpEnPred_3;


    BTB  BTB_inst (
    .clk(clk),
    .rst(rst),
    .pc(pc),
    .pc_jumpTgt_0(btb_pc_jumpTgt_0),
    .pc_jumpTgt_1(btb_pc_jumpTgt_1),
    .pc_jumpTgt_2(btb_pc_jumpTgt_2),
    .pc_jumpTgt_3(btb_pc_jumpTgt_3),
    .pc_predType_0(btb_pc_predType_0),
    .pc_predType_1(btb_pc_predType_1),
    .pc_predType_2(btb_pc_predType_2),
    .pc_predType_3(btb_pc_predType_3),
    .pc_0(pc_0),
    .pc_1(pc_1),
    .pc_2(pc_2),
    .pc_3(pc_3),
    .pc_4(pc_4),
    // .pc_rValid({btb_rValid_3, btb_rValid_2, btb_rValid_1, btb_rValid_0}),
    .gs_jumpEnPredict({gs_btb_jumpEnPredict_3, gs_btb_jumpEnPredict_2, gs_btb_jumpEnPredict_1, gs_btb_jumpEnPredict_0}),
    .gs_predType_0(btb_predType_0),
    .gs_predType_1(btb_predType_1),
    .gs_predType_2(btb_predType_2),
    .gs_predType_3(btb_predType_3),
    .gs_jumpCandidate({btb_jumpCandidate_3, btb_jumpCandidate_2, btb_jumpCandidate_1, btb_jumpCandidate_0}),
    .cmt_pc(cmt_pc),
    .cmt_jumpTgt(cmt_btb_jumpTgt),
    .cmt_predType(cmt_predType),
    .cmt_jumpEn(cmt_jumpEn),
    .ras_predType_0(btb_ras_predType_0),
    .ras_predType_1(btb_ras_predType_1),
    .ras_predType_2(btb_ras_predType_2),
    .ras_predType_3(btb_ras_predType_3),
    .ras_returnOffset(btb_ras_returnOffset)
    ,
    .cmt_flush(cmt_flush)
  );

  ras  ras_inst (
    .clk(clk),
    .rst(rst),
    .gs_jumpEnPre_0(gs_ras_jumpEnPred_0),
    .gs_jumpEnPre_1(gs_ras_jumpEnPred_1),
    .gs_jumpEnPre_2(gs_ras_jumpEnPred_2),
    .gs_jumpEnPre_3(gs_ras_jumpEnPred_3),
    .btb_predType_0(btb_ras_predType_0),
    .btb_predType_1(btb_ras_predType_1),
    .btb_predType_2(btb_ras_predType_2),
    .btb_predType_3(btb_ras_predType_3),
    .btb_returnOffset(btb_ras_returnOffset),
    .pc_0(pc_0),
    .pc_1(pc_1),
    .pc_2(pc_2),
    .pc_3(pc_3),
    .pd_predType(pd_ras_predType),
    .pd_pc(pd_ras_pc),
    .pd_returnOffset(pd_ras_returnOffset),
    .pd_flush(pd_flush),
    .cmt_predType(cmt_predType),
    .cmt_pc(cmt_pc),
    .cmt_flush(cmt_flush),
    .fte_fcStall(fte_fcStall),
    .fte_pdStall(fte_pdStall)
  );

  Gshare  Gshare_inst (
    .clk(clk),
    .rst(rst),
    .pc(pc),
    .pc_JumpEnPred_0(pc_JumpEnPred_0),
    .pc_JumpEnPred_1(pc_JumpEnPred_1),
    .pc_JumpEnPred_2(pc_JumpEnPred_2),
    .pc_JumpEnPred_3(pc_JumpEnPred_3),
    .btb_jumpCandidate_0(btb_jumpCandidate_0),
    .btb_jumpCandidate_1(btb_jumpCandidate_1),
    .btb_jumpCandidate_2(btb_jumpCandidate_2),
    .btb_jumpCandidate_3(btb_jumpCandidate_3),
    .btb_predType_0(btb_predType_0),
    .btb_predType_1(btb_predType_1),
    .btb_predType_2(btb_predType_2),
    .btb_predType_3(btb_predType_3),
    .btb_jumpEnPred_0(gs_btb_jumpEnPredict_0),
    .btb_jumpEnPred_1(gs_btb_jumpEnPredict_1),
    .btb_jumpEnPred_2(gs_btb_jumpEnPredict_2),
    .btb_jumpEnPred_3(gs_btb_jumpEnPredict_3),
    .pd_isBranch_0(pd_gs_isBr_0),
    .pd_isBranch_1(pd_gs_isBr_1),
    .pd_isBranch_2(pd_gs_isBr_2),
    .pd_isBranch_3(pd_gs_isBr_3),
    .pd_jumpEn_0(pd_gs_jumpEn_0),
    .pd_jumpEn_1(pd_gs_jumpEn_1),
    .pd_jumpEn_2(pd_gs_jumpEn_2),
    .pd_jumpEn_3(pd_gs_jumpEn_3),
    .pd_flush(pd_flush),
    .cmt_pc(cmt_pc),
    .cmt_jumpEn(cmt_jumpEn),
    .cmt_predType(cmt_predType),
    .cmt_flush(cmt_flush),
    .ras_jumpEnPred_0(gs_ras_jumpEnPred_0),
    .ras_jumpEnPred_1(gs_ras_jumpEnPred_1),
    .ras_jumpEnPred_2(gs_ras_jumpEnPred_2),
    .ras_jumpEnPred_3(gs_ras_jumpEnPred_3),
    .fte_fcStall(fte_fcStall),
    .fte_pdStall(fte_pdStall)
  );

  assign fte_fcStall = Stall;
  assign fte_pdStall = Stall;

  assign btb_jumpTgt_0 = btb_pc_jumpTgt_0;
  assign btb_jumpTgt_1 = btb_pc_jumpTgt_1;
  assign btb_jumpTgt_2 = btb_pc_jumpTgt_2;
  assign btb_jumpTgt_3 = btb_pc_jumpTgt_3;

  wire [3:0]pc_validMask_T;

  assign pc_validMask_T = gs_btb_jumpEnPredict_0? 4'h1 :
                            gs_btb_jumpEnPredict_1 ? 4'h3 :
                            gs_btb_jumpEnPredict_2 ? 4'h7 :
                            gs_btb_jumpEnPredict_3 ? 4'hF : 4'hF;
  assign pc_validMask = {4{pc[3:2] == 2'b00}} &(pc_validMask_T)|
                        {4{pc[3:2] == 2'b01}} &(pc_validMask_T<<1)|
                        {4{pc[3:2] == 2'b10}} &(pc_validMask_T<<2)|
                        {4{pc[3:2] == 2'b11}} &(pc_validMask_T<<3);

  assign npc_flush = gs_btb_jumpEnPredict_0|
                     gs_btb_jumpEnPredict_1|
                     gs_btb_jumpEnPredict_2|
                     gs_btb_jumpEnPredict_3;//|(&pd_ras_predType);
  assign npc_pc = {32{gs_btb_jumpEnPredict_0}} & pc_0 |
                  {32{gs_btb_jumpEnPredict_1}} & pc_1 |
                  {32{gs_btb_jumpEnPredict_2}} & pc_2 |
                  {32{gs_btb_jumpEnPredict_3}} & pc_3;

  assign npc_jumpOffset = {32{gs_btb_jumpEnPredict_0}} & btb_pc_jumpTgt_0 |
                          {32{gs_btb_jumpEnPredict_1}} & btb_pc_jumpTgt_1 |
                          {32{gs_btb_jumpEnPredict_2}} & btb_pc_jumpTgt_2 |
                          {32{gs_btb_jumpEnPredict_3}} & btb_pc_jumpTgt_3;

  assign npc_predType = {2{gs_btb_jumpEnPredict_0}} & btb_pc_predType_0 |
                            {2{gs_btb_jumpEnPredict_1}} & btb_pc_predType_1 |
                            {2{gs_btb_jumpEnPredict_2}} & btb_pc_predType_2 |
                            {2{gs_btb_jumpEnPredict_3}} & btb_pc_predType_3;

  assign npc_pr = (&pd_ras_predType)? pd_ras_returnOffset:
                  (&npc_predType)?npc_jumpOffset: npc_jumpOffset;
  // assign npc_pr = (npc_pc + npc_jumpOffset);

endmodule
