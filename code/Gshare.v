`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/17 10:04:37
// Design Name: 
// Module Name: Gshare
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


module Gshare(
    input clk,
    input rst,
    input [31:0] pc,
    output pc_JumpEnPred_0,
    output pc_JumpEnPred_1,
    output pc_JumpEnPred_2,
    output pc_JumpEnPred_3,
    input btb_jumpCandidate_0,
    input btb_jumpCandidate_1,
    input btb_jumpCandidate_2,
    input btb_jumpCandidate_3,
    input [1:0] btb_predType_0,
    input [1:0] btb_predType_1,
    input [1:0] btb_predType_2,
    input [1:0] btb_predType_3,
    output btb_jumpEnPred_0,
    output btb_jumpEnPred_1,
    output btb_jumpEnPred_2,
    output btb_jumpEnPred_3,
    input pd_isBranch_0,
    input pd_isBranch_1,
    input pd_isBranch_2,
    input pd_isBranch_3,
    input pd_jumpEn_0,
    input pd_jumpEn_1,
    input pd_jumpEn_2,
    input pd_jumpEn_3,
    input pd_flush,

    input [31:0] cmt_pc,
    input cmt_jumpEn,
    input [1:0] cmt_predType,
    input cmt_flush,
    output ras_jumpEnPred_0,
    output ras_jumpEnPred_1,
    output ras_jumpEnPred_2,
    output ras_jumpEnPred_3,

    input fte_fcStall,
    input fte_pdStall

    );

// module GShare (
//   input         clock,
//   input         reset,
//   input  [31:0] pc,
//   output [3:0]  pc_jumpEnPredict,
//   input  [3:0]  btb_jumpCandidate,
//   input  [1:0]  btb_predType_0,
//   input  [1:0]  btb_predType_1,
//   input  [1:0]  btb_predType_2,
//   input  [1:0]  btb_predType_3,
//   output [3:0]  btb_jumpEnPredict,
//   input  [3:0]  pd_isBr,
//   input  [3:0]  pd_jumpEn,
//   input         pd_flush,
//   input  [31:0] cmt_pc,
//   input         cmt_jumpEn,
//   input  [1:0]  cmt_predType,
//   input         cmt_flush,
//   output [3:0]  ras_jumpEnPredict,

//   input         fte_fcStall,
//   input         fte_pdStall
// );

  parameter GHR_WIDTH = 10;
  parameter PHT_SIZE = 1024;
  parameter NFCH = 4;

  reg [GHR_WIDTH-1:0] ghr;
  reg [GHR_WIDTH-1:0] ghrPD;
  reg [GHR_WIDTH-1:0] ghrCmt;
  reg [1:0] pht [0:PHT_SIZE-1];
//   integer i;

//   initial begin
//     ghr = 0;
//     ghrPD = 0;
//     ghrCmt = 0;
//     for (i = 0; i < PHT_SIZE; i = i + 1) begin
//       pht[i] = 2; // Weakly taken
//     end
//   end

  function [2:0] countone;
    input [3:0] vec;
    begin
      countone = ({3{vec == 4'b0001}}&3'b001) |
                 ({3{vec == 4'b0010}}&3'b001) |
                 ({3{vec == 4'b0100}}&3'b001) |
                 ({3{vec == 4'b1000}}&3'b001) |
                 ({3{vec == 4'b0011}}&3'b010) |
                 ({3{vec == 4'b0110}}&3'b010) |
                 ({3{vec == 4'b1100}}&3'b010) |
                 ({3{vec == 4'b0000}}&3'b000) |
                 ({3{vec == 4'b0101}}&3'b010) |
                 ({3{vec == 4'b1010}}&3'b010) |
                 ({3{vec == 4'b1001}}&3'b010) |
                 ({3{vec == 4'b0111}}&3'b011) |
                 ({3{vec == 4'b1011}}&3'b011) |
                 ({3{vec == 4'b1101}}&3'b011) |
                 ({3{vec == 4'b1110}}&3'b011) |
                 ({3{vec == 4'b1111}}&3'b100);
    end
    
  endfunction

  // wire [GHR_WIDTH-1:0] hash = ghr ^ (pc[GHR_WIDTH+3:4]);
  wire [GHR_WIDTH-1:0] hash = (pc[GHR_WIDTH+3:4]);
  wire [1:0] phtRData = pht[hash];

  // wire [GHR_WIDTH-1:0] cmt_hash = ghrCmt ^ (cmt_pc[GHR_WIDTH+3:4]);
  wire [GHR_WIDTH-1:0] cmt_hash = (cmt_pc[GHR_WIDTH+3:4]);
  wire [1:0] phtRData_cmt = pht[cmt_hash];

  wire [3:0]enjump = ((|btb_predType_0)&btb_jumpCandidate_0 & phtRData[1] | btb_predType_0[1]) ? 
                  4'b0001 :
                  ((|btb_predType_1)&btb_jumpCandidate_1 & phtRData[1] | btb_predType_1[1]) ? 
                  4'b0010 :
                  ((|btb_predType_2)&btb_jumpCandidate_2 & phtRData[1] | btb_predType_2[1]) ? 
                  4'b0100 :
                  ((|btb_predType_3)&btb_jumpCandidate_3 & phtRData[1] | btb_predType_3[1]) ? 
                  4'b1000 : 4'b0000;

    // wire [3:0]enjump = ((|btb_predType_0)&btb_jumpCandidate_0 & phtRData[1]) ? 
    //               4'b0001 :
    //               ((|btb_predType_1)&btb_jumpCandidate_1 & phtRData[1]) ? 
    //               4'b0010 :
    //               ((|btb_predType_2)&btb_jumpCandidate_2 & phtRData[1]) ? 
    //               4'b0100 :
    //               ((|btb_predType_3)&btb_jumpCandidate_3 & phtRData[1]) ? 
    //               4'b1000 : 4'b0000;


  wire [3:0] jumpMask =(|enjump)?
    {1'h0, {1'h0, {1'h0, enjump[0]} | {2{enjump[1]}}} | {3{enjump[2]}}} | {4{enjump[3]}} : 4'b1111;

  wire [3:0] br_valid = {jumpMask[3] & (|btb_predType_3),
                         jumpMask[2] & (|btb_predType_2),
                         jumpMask[1] & (|btb_predType_1),
                         jumpMask[0] & (|btb_predType_0)};  //四个指令中有几个有效且是分支指令
  // wire [2:0] shiftNum = (|enjump)?countone(br_valid): countone({|btb_predType_0, |btb_predType_1, |btb_predType_2, |btb_predType_3});
  wire [2:0] shiftNum = countone(br_valid);
  wire [7:0] shiftFillBits = |enjump? (1 << shiftNum) : 0;
  // wire [GHR_WIDTH + 8:0] ghrNext = {shiftFillBits, ghr} >> shiftNum;
  // wire [GHR_WIDTH + 4:0] ghrNext_pd = {pd_jumpEn_3, pd_jumpEn_2, pd_jumpEn_1, pd_jumpEn_0, ghrPD} >> countone({pd_isBranch_3, pd_isBranch_2, pd_isBranch_1, pd_isBranch_0});

  wire [3:0] enjump_pd = ((pd_isBranch_0)&pd_jumpEn_0 )? 
                  4'b0001 :
                  ((pd_isBranch_1)&pd_jumpEn_1) ? 
                  4'b0010 :
                  ((pd_isBranch_2)&pd_jumpEn_2) ? 
                  4'b0100 :
                  ((pd_isBranch_3)&pd_jumpEn_3) ? 
                  4'b1000 : 4'b0000;
  wire [3:0] jumpMask_pd =(|enjump_pd)?
    {1'h0, {1'h0, {1'h0, enjump_pd[0]} | {2{enjump_pd[1]}}} | {3{enjump_pd[2]}}} | {4{enjump_pd[3]}} : 4'b1111;
  wire [3:0] br_valid_pd = {jumpMask_pd[3] & pd_isBranch_3,
                         jumpMask_pd[2] & pd_isBranch_2,
                         jumpMask_pd[1] & pd_isBranch_1,
                         jumpMask_pd[0] & pd_isBranch_0};  //四个指令中有几个有效且是分支指令
  wire [2:0] shiftNumPD = countone(br_valid_pd);
  wire [7:0] shiftFillBitsPD = |enjump_pd? (1 << shiftNumPD) : 0;
  // wire [GHR_WIDTH+8:0] ghrPDNext = {shiftFillBitsPD, ghrPD} >> shiftNumPD;

  // wire [GHR_WIDTH-1:0] ghrCmtNext = (|cmt_predType) ? 
                          // ({cmt_jumpEn, ghrCmt[GHR_WIDTH-1:1]}) : ghrCmt;

  wire [1:0] pht_taken = (phtRData_cmt + {1'h0, phtRData_cmt != 2'h3});
  wire [1:0] pht_not_taken = (phtRData_cmt - {1'h0, |phtRData_cmt});

// generate
//     integer i;
    
//       initial begin
//         for (i = 0; i < PHT_SIZE; i = i + 1) begin : gen_pht
//         pht[i] = 2'b10; // Initialize PHT to weakly taken
//       end
//     end
// endgenerate

integer i;

always @(posedge clk ) begin
  if(rst)begin
    for (i = 0; i < PHT_SIZE; i = i + 1) begin
        pht[i] <= 2'b10; // Initialize PHT to weakly taken
    end
  end
   else begin
   	  if(|cmt_predType) begin
        pht[cmt_hash] <= cmt_jumpEn ? pht_taken : pht_not_taken;
      end
   end
end


  /*always @(posedge clk or posedge rst) begin
    if (rst) begin
      ghr <= 0;
      ghrPD <= 0;
      ghrCmt <= 0;
      // Initialize PHT to weakly taken
    end 
    else begin
      if(cmt_flush) begin
        ghr <= ghrCmtNext[9:0];
        ghrPD <= ghrCmtNext[9:0];
      end
      else begin
        if(pd_flush) begin
          ghr <= ghrPDNext[9:0];
        end
        else if (fte_fcStall) begin
        end
        else begin
          ghr <= ghrNext[9:0];
        end
        if(fte_pdStall) begin
        end
        else begin
          ghrPD <= ghrPDNext[9:0];
        end
      end
      if(|cmt_predType) begin
        pht[cmt_hash] <= cmt_jumpEn ? pht_taken : pht_not_taken;
      end
      if(|cmt_predType)begin
        ghrCmt <= ghrCmtNext;
      end
    end
  end*/

  assign pc_JumpEnPred_0 = enjump[0];
  assign pc_JumpEnPred_1 = enjump[1];
  assign pc_JumpEnPred_2 = enjump[2];
  assign pc_JumpEnPred_3 = enjump[3];
  assign btb_jumpEnPred_0 = enjump[0];
  assign btb_jumpEnPred_1 = enjump[1];
  assign btb_jumpEnPred_2 = enjump[2];
  assign btb_jumpEnPred_3 = enjump[3];
  assign ras_jumpEnPred_0 = enjump[0];
  assign ras_jumpEnPred_1 = enjump[1];
  assign ras_jumpEnPred_2 = enjump[2];
  assign ras_jumpEnPred_3 = enjump[3];

//   wire [3:0] isBr = {btb_predType_3 != 2'b00, btb_predType_2 != 2'b00,
//                      btb_predType_1 != 2'b00, btb_predType_0 != 2'b00};
//   wire [3:0] isCallOrReturn = {btb_predType_3[1], btb_predType_2[1],
//                                btb_predType_1[1], btb_predType_0[1]};
//   wire [3:0] jumpPredict = (isBr & ((btb_jumpCandidate & {4{phtRData[1]}})) | isCallOrReturn);

//   assign pc_jumpEnPredict = jumpPredict[0] ? 4'b0001 :
//                               jumpPredict[1] ? 4'b0010 :
//                               jumpPredict[2] ? 4'b0100 :
//                               jumpPredict[3] ? 4'b1000 : 4'b0000;
//   assign btb_jumpEnPredict = pc_jumpEnPredict;
//   assign ras_jumpEnPredict = pc_jumpEnPredict;

//   wire [3:0] jumpMask = |pc_jumpEnPredict ? 
//                         (pc_jumpEnPredict[0] ? 4'h1 :
//                          pc_jumpEnPredict[1] ? 4'h3 :
//                          pc_jumpEnPredict[2] ? 4'h7 :
//                          pc_jumpEnPredict[3] ? 4'hF : 4'hF) : isBr;
//   wire [2:0] shiftNum = |pc_jumpEnPredict ? countone(jumpMask) : countone(isBr);
//   wire [3:0] shiftFillBits = |pc_jumpEnPredict ? (1 << countone(jumpMask)) : 0;

//   always @(posedge clock or posedge reset) begin
//     if (reset) begin
//       ghr <= 0;
//     end else if (!fte_fcStall) begin
//       ghr <= {shiftFillBits, ghr} >> shiftNum;
//     end
//   end

//   wire [2:0] shiftNumPD = countone(pd_isBr);
//   wire [3:0] shiftFillBitsPD = pd_jumpEn;
//   wire [GHR_WIDTH-1:0] ghrPDNext = {shiftFillBitsPD, ghrPD} >> shiftNumPD;

//   always @(posedge clock or posedge reset) begin
//     if (reset) begin
//       ghrPD <= 0;
//     end else if (!fte_pdStall) begin
//       ghrPD <= ghrPDNext;
//     end
//   end

//   wire [GHR_WIDTH-1:0] ghrCmtNext = (cmt_predType != 2'b00) ? 
//                                     ({cmt_jumpEn, ghrCmt} >> 1) : ghrCmt;

//   always @(posedge clock or posedge reset) begin
//     if (reset) begin
//       ghrCmt <= 0;
//     end else begin
//       ghrCmt <= ghrCmtNext;
//     end
//   end

//   always @(posedge clock) begin
//     if (pd_flush) begin
//       ghr <= ghrPDNext;
//     end
//     if (cmt_flush) begin
//       ghr <= ghrCmtNext;
//       ghrPD <= ghrCmtNext;
//     end
//     if (cmt_predType != 2'b00) begin
//       pht[ghrCmt ^ (cmt_pc >> 4)] <= cmt_jumpEn ? 
//                                         (pht[ghrCmt ^ (cmt_pc >> 4)] + (pht[ghrCmt ^ (cmt_pc >> 4)] != 2'h3)) :
//                                         (pht[ghrCmt ^ (cmt_pc >> 4)] - (pht[ghrCmt ^ (cmt_pc >> 4)] != 2'h0));
//     end
//   end

endmodule
