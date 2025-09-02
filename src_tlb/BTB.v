`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/16 21:30:19
// Design Name: 
// Module Name: BTB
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


module BTB (
  input         clk,
  input         rst,
  input  [31:0] pc,
  input  [31:0] pc_0,
  input  [31:0] pc_1,
  input  [31:0] pc_2,
  input  [31:0] pc_3,
  input  [31:0] pc_4,
  output [31:0] pc_jumpTgt_0,
  output [31:0] pc_jumpTgt_1,
  output [31:0] pc_jumpTgt_2,
  output [31:0] pc_jumpTgt_3,
  output [1:0]  pc_predType_0,
  output [1:0]  pc_predType_1,
  output [1:0]  pc_predType_2,
  output [1:0]  pc_predType_3,
  //output [3:0]  pc_rValid,
  input  [3:0]  gs_jumpEnPredict,
  output [1:0]  gs_predType_0,
  output [1:0]  gs_predType_1,
  output [1:0]  gs_predType_2,
  output [1:0]  gs_predType_3,
  output [3:0]  gs_jumpCandidate,
  input  [31:0] cmt_pc,
  input  [31:0] cmt_jumpTgt,
  input  [1:0]  cmt_predType,
  input         cmt_jumpEn,
  input cmt_flush,
  output [1:0]  ras_predType_0,
  output [1:0]  ras_predType_1,
  output [1:0]  ras_predType_2,
  output [1:0]  ras_predType_3,
  input  [31:0] ras_returnOffset
);

  parameter WAY = 2;
  parameter SIZE_BTB = 16;  //
  parameter NFCH = 4;
  parameter TAG_WIDTH = 24;
  parameter ADDR_WIDTH = 10;
  parameter BANK_WIDTH = 2;
  parameter CALL = 2'b10;
  parameter RET = 2'b11;

  // BTB and Tag memories
  reg [31:0] btb_imm [0:WAY-1][0:SIZE_BTB-1][0:NFCH-1]; // {imm[31:0], predType[1:0]}
  reg [1:0] btb_predType [0:WAY-1][0:SIZE_BTB-1][0:NFCH-1]; // predType[1:0]
  reg [TAG_WIDTH-1:0] btbTag [0:WAY-1][0:SIZE_BTB-1]; // {tag[7:0], valid[3:0]}
  reg [3:0] btbValid [0:WAY-1][0:SIZE_BTB-1]; // valid bits for each pc
  reg [2:0] pht [0:WAY-1][0:SIZE_BTB-1][0:NFCH-1]; // 3-bit saturating counter
  reg rand_;


    // BTB memory interfaces
  wire [3:0]  btb_waddr = cmtPC_reg[5:2];  // 地址映射
  wire [3:0]  btb_wdata_valid;
  wire [3:0]  btb_raddr_pc = pc[7:4];    // Read address
  wire [3:0]  btb_raddr_cmt = cmt_pc[7:4];      // Read address
  wire [31:0] btb_wdata_imm;                // Write data (imm offset)
  wire [1:0]  btb_wdata_pred_type = cmtPredType_reg; // Write data (pred type)
  wire [TAG_WIDTH-1:0]  btb_wdata_tag = cmtPC_reg[29:6];
  wire [31:0] btb_rdata_imm[0:1][0:3];          // Read data (imm offsets)
  wire [1:0]  btb_rdata_pred_type[0:1][0:3];    // Read data (pred types)
  wire [TAG_WIDTH-1:0]  btb_rdata_tag_pc[0:1];             // Read tags
  wire [3:0]  btb_rdata_valid_pc[0:1];           // Read valid bits
  wire [TAG_WIDTH-1:0] btb_rdata_tag_cmt[0:1];             // Read tags for commit
  wire [3:0] btb_rdata_valid_cmt[0:1];


  wire [31:0] jump_offset;

  // assign jump_offset = cmtJumpTgt_reg - {cmtPC_reg[29:0], 2'b0};
  assign jump_offset = cmtJumpTgt_reg;
  assign btb_wdata_imm = jump_offset;

  integer i, j, k;

  reg [31:0] cmtJumpTgt_reg;
  reg [31:0] cmtPC_reg;
  reg [1:0]  cmtPredType_reg;
  reg        cmtJumpEn_reg;
  reg [WAY-1:0] cmtWHit_reg;
  reg [3:0]  cmtWValid_reg [0:WAY-1];

    // BTB write enable
  wire [3:0] btb_wen[0:1];
  // assign btb_wen[0] = {4{cmt_flush_T}}&({3'b0, ((|cmtPredType_reg) && (cmtWHit_reg[0] || (rand_ && ~cmtWHit_reg[1])))} << cmtPC_reg[1:0]);
  // assign btb_wen[1] = {4{cmt_flush_T}}&({3'b0, ((|cmtPredType_reg) && (cmtWHit_reg[1] || ((~rand_) && ~cmtWHit_reg[0])))} << cmtPC_reg[1:0]);
  assign btb_wen[0] = ({3'b0, ((|cmtPredType_reg) && (cmtWHit_reg[0] || (rand_ && ~cmtWHit_reg[1])))} << cmtPC_reg[1:0]);
  assign btb_wen[1] = ({3'b0, ((|cmtPredType_reg) && (cmtWHit_reg[1] || ((~rand_) && ~cmtWHit_reg[0])))} << cmtPC_reg[1:0]);

  wire btb_tag_wen[0:1];
  // assign btb_tag_wen[0] = cmt_flush_T & (|cmtPredType_reg) && (cmtWHit_reg[0] || (rand_ && ~cmtWHit_reg[1]));
  // assign btb_tag_wen[1] = cmt_flush_T & (|cmtPredType_reg) && (cmtWHit_reg[1] || ((~rand_) && ~cmtWHit_reg[0]));
  assign btb_tag_wen[0] = (|cmtPredType_reg) && (cmtWHit_reg[0] || (rand_ && ~cmtWHit_reg[1]));
  assign btb_tag_wen[1] = (|cmtPredType_reg) && (cmtWHit_reg[1] || ((~rand_) && ~cmtWHit_reg[0]));
 
  // assign btb_pht_wen[0] = (|cmtPredType_reg) && (cmtWHit_reg[0] || (rand_ && ~cmtWHit_reg[1]));
  // assign btb_pht_wen[1] = (|cmtPredType_reg) && (cmtWHit_reg[1] || ((~rand_) && ~cmtWHit_reg[0]));

  reg cmt_flush_T;
  always @(posedge clk) begin
    if (rst) begin
      cmt_flush_T <= 1'b0;
    end else begin
      cmt_flush_T <= cmt_flush;
    end
  end

  assign btb_wdata_valid = cmtWHit_reg[0] ? cmtWValid_reg[0] : (cmtWHit_reg[1] ? cmtWValid_reg[1] : 4'h0) | (4'h1 << cmtPC_reg[1:0]);

    // BTB hit detection
  wire [1:0]btb_rhit;
  assign btb_rhit[0] = (|btb_rdata_valid_pc[0]) && pc[31:8] == btb_rdata_tag_pc[0];
  assign btb_rhit[1] = (|btb_rdata_valid_pc[1]) && pc[31:8] == btb_rdata_tag_pc[1];

  // BTB reset
  always @(posedge clk ) begin
    if(rst)begin
      // Reset all BTB entries
      for (i = 0; i < WAY; i = i + 1) begin
        for (j = 0; j < SIZE_BTB; j = j + 1) begin
          for (k = 0; k < NFCH; k = k + 1) begin
            btb_imm[i][j][k] <= 32'h0;
            btb_predType[i][j][k] <= 2'b00;
          end
        end
      end
    end
    else begin
      if(|btb_wen[0])begin
        casez (btb_wen[0])
          4'b0001: begin
            btb_imm[0][btb_waddr][0] <= btb_wdata_imm;
            btb_predType[0][btb_waddr][0] <= btb_wdata_pred_type;
          end
          4'b0010: begin
            btb_imm[0][btb_waddr][1] <= btb_wdata_imm;
            btb_predType[0][btb_waddr][1] <= btb_wdata_pred_type;
          end
          4'b0100: begin
            btb_imm[0][btb_waddr][2] <= btb_wdata_imm;
            btb_predType[0][btb_waddr][2] <= btb_wdata_pred_type;
          end
          4'b1000: begin
            btb_imm[0][btb_waddr][3] <= btb_wdata_imm;
            btb_predType[0][btb_waddr][3] <= btb_wdata_pred_type;
          end
          default: begin
            // Handle unexpected cases
          end
        endcase

      end
      else if(|btb_wen[1])begin
        casez (btb_wen[1])
          4'b0001: begin
            btb_imm[1][btb_waddr][0] <= btb_wdata_imm;
            btb_predType[1][btb_waddr][0] <= btb_wdata_pred_type;
          end
          4'b0010: begin
            btb_imm[1][btb_waddr][1] <= btb_wdata_imm;
            btb_predType[1][btb_waddr][1] <= btb_wdata_pred_type;
          end
          4'b0100: begin
            btb_imm[1][btb_waddr][2] <= btb_wdata_imm;
            btb_predType[1][btb_waddr][2] <= btb_wdata_pred_type;
          end
          4'b1000: begin
            btb_imm[1][btb_waddr][3] <= btb_wdata_imm;
            btb_predType[1][btb_waddr][3] <= btb_wdata_pred_type;
          end
          default: begin
            // Handle unexpected cases
          end
        endcase

      end
      else begin
        // Handle unexpected cases
      end
    end
  end

  always @(posedge clk ) begin
    if(rst) begin
      for(i = 0; i < WAY; i = i + 1) begin
        for (j = 0; j < SIZE_BTB; j = j + 1) begin
          btbTag[i][j] <= 24'h0;
          btbValid[i][j] <= 4'h0;
        end
      end
    end
    else begin
      if(btb_tag_wen[0]) begin
        btbTag[0][btb_waddr] <= btb_wdata_tag;
        btbValid[0][btb_waddr] <= btb_wdata_valid;
      end
      if(btb_tag_wen[1]) begin
        btbTag[1][btb_waddr] <= btb_wdata_tag;
        btbValid[1][btb_waddr] <= btb_wdata_valid;
      end
    end
  end

  assign btb_rdata_imm[0][0] = btb_imm[0][btb_raddr_pc][0];
  assign btb_rdata_imm[0][1] = btb_imm[0][btb_raddr_pc][1];
  assign btb_rdata_imm[0][2] = btb_imm[0][btb_raddr_pc][2];
  assign btb_rdata_imm[0][3] = btb_imm[0][btb_raddr_pc][3];
  assign btb_rdata_imm[1][0] = btb_imm[1][btb_raddr_pc][0];
  assign btb_rdata_imm[1][1] = btb_imm[1][btb_raddr_pc][1];
  assign btb_rdata_imm[1][2] = btb_imm[1][btb_raddr_pc][2];
  assign btb_rdata_imm[1][3] = btb_imm[1][btb_raddr_pc][3];
  assign btb_rdata_pred_type[0][0] = btb_predType[0][btb_raddr_pc][0];
  assign btb_rdata_pred_type[0][1] = btb_predType[0][btb_raddr_pc][1];
  assign btb_rdata_pred_type[0][2] = btb_predType[0][btb_raddr_pc][2];
  assign btb_rdata_pred_type[0][3] = btb_predType[0][btb_raddr_pc][3];
  assign btb_rdata_pred_type[1][0] = btb_predType[1][btb_raddr_pc][0];
  assign btb_rdata_pred_type[1][1] = btb_predType[1][btb_raddr_pc][1];
  assign btb_rdata_pred_type[1][2] = btb_predType[1][btb_raddr_pc][2];
  assign btb_rdata_pred_type[1][3] = btb_predType[1][btb_raddr_pc][3];
  assign btb_rdata_tag_pc[0] = btbTag[0][btb_raddr_pc];
  assign btb_rdata_tag_pc[1] = btbTag[1][btb_raddr_pc];
  assign btb_rdata_valid_pc[0] = btbValid[0][btb_raddr_pc];
  assign btb_rdata_valid_pc[1] = btbValid[1][btb_raddr_pc];

  assign btb_rdata_tag_cmt[0] = btbTag[0][btb_raddr_cmt];
  assign btb_rdata_tag_cmt[1] = btbTag[1][btb_raddr_cmt];
  assign btb_rdata_valid_cmt[0] = btbValid[0][btb_raddr_cmt];
  assign btb_rdata_valid_cmt[1] = btbValid[1][btb_raddr_cmt];
  



  always @(posedge clk ) begin
    if(rst)begin
      rand_ <= 1'b0;
      cmtJumpTgt_reg <= 32'h0;
      cmtPC_reg <= 32'h0;
      cmtPredType_reg <= 2'b00;
      cmtJumpEn_reg <= 1'b0;
      cmtWHit_reg <= 2'b00;
      cmtWValid_reg[0] <= 4'h0;
      cmtWValid_reg[1] <= 4'h0;
    end
    else begin
      rand_ <= ~rand_;
      cmtJumpTgt_reg <= cmt_jumpTgt;
      cmtPC_reg <= {2'b0, cmt_pc[31:2]};
      cmtPredType_reg <= cmt_predType;
      cmtJumpEn_reg <= cmt_jumpEn;
      cmtWHit_reg <= {(|cmtRValid[1])&(cmt_pc[31:8] == cmtRtag[1]), (|cmtRValid[0])&(cmt_pc[31:8] == cmtRtag[0])};

      // cmtWValid_reg[0] <= btb_wdata_valid[0] ? btb_wdata_valid : cmtRValid[0];
      // cmtWValid_reg[1] <= cmtRValid[1];
      if(btb_tag_wen[0]&(cmtPC_reg[5:2] == cmt_pc[7:4])) begin
        cmtWValid_reg[0] <= btb_wdata_valid;
      end
      else begin
        cmtWValid_reg[0] <= btb_rdata_valid_cmt[0];
      end
      if(btb_tag_wen[1]&(cmtPC_reg[5:2] == cmt_pc[7:4])) begin
        cmtWValid_reg[1] <= btb_wdata_valid;
      end
      else begin
        cmtWValid_reg[1] <= btb_rdata_valid_cmt[1];
      end
    end
  end

  wire [TAG_WIDTH - 1:0] cmtRtag[0:1];
  assign cmtRtag[0] = btb_tag_wen[0] & (cmtPC_reg[5:2] == cmt_pc[7:4]) ? btb_wdata_tag : btb_rdata_tag_cmt[0];
  assign cmtRtag[1] = btb_tag_wen[1] & (cmtPC_reg[5:2] == cmt_pc[7:4]) ? btb_wdata_tag : btb_rdata_tag_cmt[1];
  //读出来的tag，如果上个还没写回，就是上个要写入的

  wire [3:0]cmtRValid[0:1];
  assign cmtRValid[0] = btb_tag_wen[0] & (cmtPC_reg[5:2] == cmt_pc[7:4]) ? btb_wdata_valid : btb_rdata_valid_cmt[0];
  assign cmtRValid[1] = btb_tag_wen[1] & (cmtPC_reg[5:2] == cmt_pc[7:4]) ? btb_wdata_valid : btb_rdata_valid_cmt[1];

  wire [1:0] cmt_pc_offset = cmtPC_reg[1:0];
  always @(posedge clk ) begin
    if(rst)begin
      for(i = 0; i < WAY; i = i + 1) begin
        for (j = 0; j < SIZE_BTB; j = j + 1) begin
          for (k = 0; k < NFCH; k = k + 1) begin
            pht[i][j][k] <= 3'h3;
          end
        end
      end
    end
    else begin
      if(cmtWHit_reg[0] & (|cmtPredType_reg))begin
        if(cmtJumpEn_reg) begin
          pht[0][btb_waddr][cmt_pc_offset] <= pht[0][btb_waddr][cmt_pc_offset] + {2'b0, (pht[0][btb_waddr][cmt_pc_offset] != 3'h7)};
        end
        else begin
          pht[0][btb_waddr][cmt_pc_offset] <= pht[0][btb_waddr][cmt_pc_offset] - {2'b0, |(pht[0][btb_waddr][cmt_pc_offset])};
        end
      end
      if(cmtWHit_reg[1] & (|cmtPredType_reg))begin
        if(cmtJumpEn_reg) begin
          pht[1][btb_waddr][cmt_pc_offset] <= pht[1][btb_waddr][cmt_pc_offset] + {2'b0, (pht[1][btb_waddr][cmt_pc_offset] != 3'h7)};
        end
        else begin
          pht[1][btb_waddr][cmt_pc_offset] <= pht[1][btb_waddr][cmt_pc_offset] - {2'b0, |(pht[1][btb_waddr][cmt_pc_offset])};
        end
      end
      if((~(cmtWHit_reg[0] | cmtWHit_reg[1])) & (|cmtPredType_reg)) begin
        if(rand_) begin
          pht[0][btb_waddr][cmt_pc_offset] <= cmtJumpEn_reg ? 3'h5 : 3'h3;
        end
        else if(~rand_) begin
          pht[1][btb_waddr][cmt_pc_offset] <= cmtJumpEn_reg ? 3'h5 : 3'h3;
        end
      end
    end
  end

  wire [3:0] r_valid = {4{btb_rhit[0]}} & btb_rdata_valid_pc[0]|
                       {4{btb_rhit[1]}} & btb_rdata_valid_pc[1];

  reg [3:0] r_valid_T;
  always @(*) begin
    casez (pc[3:2])
      2'b00: r_valid_T = r_valid;
      2'b01: r_valid_T = r_valid >> 1;
      2'b10: r_valid_T = r_valid >> 2;
      2'b11: r_valid_T = r_valid >> 3;
      default: r_valid_T = 4'b0000;
    endcase
  end

  wire [1:0] rData_predType[0:3];
  assign rData_predType[0] = btb_rhit[0] ? btb_rdata_pred_type[0][0] : 
                             (btb_rhit[1] ? btb_rdata_pred_type[1][0] : 2'b00);
  assign rData_predType[1] = btb_rhit[0] ? btb_rdata_pred_type[0][1] : 
                             (btb_rhit[1] ? btb_rdata_pred_type[1][1] : 2'b00);
  assign rData_predType[2] = btb_rhit[0] ? btb_rdata_pred_type[0][2] : 
                             (btb_rhit[1] ? btb_rdata_pred_type[1][2] : 2'b00);
  assign rData_predType[3] = btb_rhit[0] ? btb_rdata_pred_type[0][3] : 
                             (btb_rhit[1] ? btb_rdata_pred_type[1][3] : 2'b00);

  reg [1:0] rData_Type_T[0:3];
  always @(*) begin
    casez (pc[3:2])
      2'b00: begin
        rData_Type_T[0] = rData_predType[0];
        rData_Type_T[1] = rData_predType[1];
        rData_Type_T[2] = rData_predType[2];
        rData_Type_T[3] = rData_predType[3];
      end
      2'b01: begin
        rData_Type_T[0] = rData_predType[1];
        rData_Type_T[1] = rData_predType[2];
        rData_Type_T[2] = rData_predType[3];
        rData_Type_T[3] = 2'b00; // No valid data for this case
      end
      2'b10: begin
        rData_Type_T[0] = rData_predType[2];
        rData_Type_T[1] = rData_predType[3];
        rData_Type_T[2] = 2'b00; // No valid data for this case
        rData_Type_T[3] = 2'b00; // No valid data for this case
      end
      2'b11: begin
        rData_Type_T[0] = rData_predType[3];
        rData_Type_T[1] = 2'b00; // No valid data for this case
        rData_Type_T[2] = 2'b00; // No valid data for this case
        rData_Type_T[3] = 2'b00; // No valid data for this case
      end
      default: begin
        rData_Type_T[0] = 2'b00;
        rData_Type_T[1] = 2'b00;
        rData_Type_T[2] = 2'b00;
        rData_Type_T[3] = 2'b00;
      end
    endcase
  end

  wire [1:0] r_predType_T[0:3];
  assign r_predType_T[0] = r_valid_T[0] ? rData_Type_T[0] : 2'b00;
  assign r_predType_T[1] = r_valid_T[1] ? rData_Type_T[1] : 2'b00;
  assign r_predType_T[2] = r_valid_T[2] ? rData_Type_T[2] : 2'b00;
  assign r_predType_T[3] = r_valid_T[3] ? rData_Type_T[3] : 2'b00;

  wire [31:0] r_jumpTgt_T[0:3];
  assign r_jumpTgt_T[0] = btb_rhit[0] ? btb_rdata_imm[0][0] :
                          (btb_rhit[1] ? btb_rdata_imm[1][0] : 32'h0);
  assign r_jumpTgt_T[1] = btb_rhit[0] ? btb_rdata_imm[0][1] :
                          (btb_rhit[1] ? btb_rdata_imm[1][1] : 32'h0);
  assign r_jumpTgt_T[2] = btb_rhit[0] ? btb_rdata_imm[0][2] :
                          (btb_rhit[1] ? btb_rdata_imm[1][2] : 32'h0);
  assign r_jumpTgt_T[3] = btb_rhit[0] ? btb_rdata_imm[0][3] :
                          (btb_rhit[1] ? btb_rdata_imm[1][3] : 32'h0);
  reg [31:0] r_jumpTgt_T_out[0:3];

  wire [31:0]test_ = btb_rdata_imm[0][0];

  always @(*) begin
    casez (pc[3:2])
      2'b00: begin
        r_jumpTgt_T_out[0] = r_jumpTgt_T[0];
        r_jumpTgt_T_out[1] = r_jumpTgt_T[1];
        r_jumpTgt_T_out[2] = r_jumpTgt_T[2];
        r_jumpTgt_T_out[3] = r_jumpTgt_T[3];
      end
      2'b01: begin
        r_jumpTgt_T_out[0] = r_jumpTgt_T[1];
        r_jumpTgt_T_out[1] = r_jumpTgt_T[2];
        r_jumpTgt_T_out[2] = r_jumpTgt_T[3];
        r_jumpTgt_T_out[3] = 32'h0; // No valid data for this case
      end
      2'b10: begin
        r_jumpTgt_T_out[0] = r_jumpTgt_T[2];
        r_jumpTgt_T_out[1] = r_jumpTgt_T[3];
        r_jumpTgt_T_out[2] = 32'h0; // No valid data for this case
        r_jumpTgt_T_out[3] = 32'h0; // No valid data for this case
      end
      2'b11: begin
        r_jumpTgt_T_out[0] = r_jumpTgt_T[3];
        r_jumpTgt_T_out[1] = 32'h0; // No valid data for this case
        r_jumpTgt_T_out[2] = 32'h0; // No valid data for this case
        r_jumpTgt_T_out[3] = 32'h0; // No valid data for this case
      end
      default: begin
        r_jumpTgt_T_out[0] = 32'h0;
        r_jumpTgt_T_out[1] = 32'h0;
        r_jumpTgt_T_out[2] = 32'h0;
        r_jumpTgt_T_out[3] = 32'h0;
      end
    endcase
  end

  assign pc_predType_0 = r_predType_T[0];
  assign pc_predType_1 = r_predType_T[1];
  assign pc_predType_2 = r_predType_T[2];
  assign pc_predType_3 = r_predType_T[3];
  //assign pc_rValid = r_valid_T;
  assign gs_predType_0 = r_predType_T[0];
  assign gs_predType_1 = r_predType_T[1];
  assign gs_predType_2 = r_predType_T[2];
  assign gs_predType_3 = r_predType_T[3];
  assign ras_predType_0 = r_predType_T[0];
  assign ras_predType_1 = r_predType_T[1];
  assign ras_predType_2 = r_predType_T[2];
  assign ras_predType_3 = r_predType_T[3];

  wire [31:0]pc_jumpTgt_T[0:3];
  assign pc_jumpTgt_T[0] = gs_jumpEnPredict[0] &(btb_rhit[0]| btb_rhit[1])&r_valid_T[0] ? r_jumpTgt_T_out[0] : pc_1;
  assign pc_jumpTgt_T[1] = gs_jumpEnPredict[1] &(btb_rhit[0]| btb_rhit[1])&r_valid_T[1] ? r_jumpTgt_T_out[1] : pc_2;
  assign pc_jumpTgt_T[2] = gs_jumpEnPredict[2] &(btb_rhit[0]| btb_rhit[1])&r_valid_T[2] ? r_jumpTgt_T_out[2] : pc_3;
  assign pc_jumpTgt_T[3] = gs_jumpEnPredict[3] &(btb_rhit[0]| btb_rhit[1])&r_valid_T[3] ? r_jumpTgt_T_out[3] : pc_4;

  assign pc_jumpTgt_0 = (&r_predType_T[0]) ? ras_returnOffset: pc_jumpTgt_T[0];
  assign pc_jumpTgt_1 = (&r_predType_T[1]) ? ras_returnOffset: pc_jumpTgt_T[1];
  assign pc_jumpTgt_2 = (&r_predType_T[2]) ? ras_returnOffset: pc_jumpTgt_T[2];
  assign pc_jumpTgt_3 = (&r_predType_T[3]) ? ras_returnOffset: pc_jumpTgt_T[3];
  // assign pc_jumpTgt_0 = pc_jumpTgt_T[0];
  // assign pc_jumpTgt_1 = pc_jumpTgt_T[1];
  // assign pc_jumpTgt_2 = pc_jumpTgt_T[2];
  // assign pc_jumpTgt_3 = pc_jumpTgt_T[3];

  wire [3:0] gs_candidate;
  assign gs_candidate = {btb_rhit[0] & pht[0][pc[7:4]][3][2]|
                        btb_rhit[1] & pht[1][pc[7:4]][3][2],
                        btb_rhit[0] & pht[0][pc[7:4]][2][2]|
                        btb_rhit[1] & pht[1][pc[7:4]][2][2],
                        btb_rhit[0] & pht[0][pc[7:4]][1][2]|
                        btb_rhit[1] & pht[1][pc[7:4]][1][2],
                        btb_rhit[0] & pht[0][pc[7:4]][0][2]|
                        btb_rhit[1] & pht[1][pc[7:4]][0][2]};
  assign gs_jumpCandidate = gs_candidate >> pc[3:2];
endmodule
