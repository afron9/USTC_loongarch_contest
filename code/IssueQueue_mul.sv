`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/13 09:19:15
// Design Name: 
// Module Name: IssueQueue_mul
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
module IssueQueue_mul(
    input logic clock,
    input logic reset,
    input logic flush,
  
    // Enqueue interface 16
    output logic enq_ready,
    input logic io_enq_0_valid,
    input logic [31:0] io_enq_0_pc,
    input logic [21:0] io_enq_0_op,
    input logic [31:0] io_enq_0_imm,
    input logic [`Preg_FL_Width-1:0] io_enq_0_prj,
    input logic [`Preg_FL_Width-1:0] io_enq_0_prk,
    input logic [`Preg_FL_Width-1:0] io_enq_0_prd,
    input logic io_enq_0_rdVld,
    input logic io_enq_0_rjVld,
    input logic io_enq_0_rkVld,
    input logic io_enq_0_rjRdy,
    input logic io_enq_0_rkRdy,
    input logic [13:0] io_enq_0_robIdx_offset,
    input logic [2:0] io_enq_0_robIdx_qidx,
    input logic io_enq_0_robIdx_high,
    input logic [2:0] io_enq_0_prjlpv,
    input logic [2:0] io_enq_0_prklpv,
  
    input logic io_enq_1_valid,
    input logic [31:0] io_enq_1_pc,
    input logic [21:0] io_enq_1_op,
    input logic [31:0] io_enq_1_imm,
    input logic [`Preg_FL_Width-1:0] io_enq_1_prj,
    input logic [`Preg_FL_Width-1:0] io_enq_1_prk,
    input logic [`Preg_FL_Width-1:0] io_enq_1_prd,
    input logic io_enq_1_rdVld,
    input logic io_enq_1_rjVld,
    input logic io_enq_1_rkVld,
    input logic io_enq_1_rjRdy,
    input logic io_enq_1_rkRdy,
    input logic [13:0] io_enq_1_robIdx_offset,
    input logic [2:0] io_enq_1_robIdx_qidx,
    input logic io_enq_1_robIdx_high,
    input logic [2:0] io_enq_1_prjlpv,
    input logic [2:0] io_enq_1_prklpv,
  
    input logic io_enq_2_valid,
    input logic [31:0] io_enq_2_pc,
    input logic [21:0] io_enq_2_op,
    input logic [31:0] io_enq_2_imm,
    input logic [`Preg_FL_Width-1:0] io_enq_2_prj,
    input logic [`Preg_FL_Width-1:0] io_enq_2_prk,
    input logic [`Preg_FL_Width-1:0] io_enq_2_prd,
    input logic io_enq_2_rdVld,
    input logic io_enq_2_rjVld,
    input logic io_enq_2_rkVld,
    input logic io_enq_2_rjRdy,
    input logic io_enq_2_rkRdy,
    input logic [13:0] io_enq_2_robIdx_offset,
    input logic [2:0] io_enq_2_robIdx_qidx,
    input logic io_enq_2_robIdx_high,
    input logic [2:0] io_enq_2_prjlpv,
    input logic [2:0] io_enq_2_prklpv,
  
  // Dequeue interface 15
    input logic div_ready,
    output logic io_deq_0_valid,
    output logic [31:0] io_deq_0_pc,
    output logic [21:0] io_deq_0_op,
    output logic [31:0] io_deq_0_imm,
    output logic [`Preg_FL_Width-1:0] io_deq_0_prj,
    output logic [`Preg_FL_Width-1:0] io_deq_0_prk,
    output logic [`Preg_FL_Width-1:0] io_deq_0_prd,
    output logic io_deq_0_rdVld,
    output logic io_deq_0_rjVld,
    output logic io_deq_0_rkVld,
    output logic [13:0] io_deq_0_robIdx_offset,
    output logic [2:0] io_deq_0_robIdx_qidx,
    output logic [2:0] io_deq_0_prjlpv,
    output logic [2:0] io_deq_0_prklpv,
  
    input logic [`Preg_FL_Width-1:0] wakebus_0_prd,
    input logic [2:0] wakebus_0_lpv,
    input logic [`Preg_FL_Width-1:0] wakebus_1_prd,
    input logic [2:0] wakebus_1_lpv,
    input logic [`Preg_FL_Width-1:0] wakebus_2_prd,
    input logic [2:0] wakebus_2_lpv,
    input logic [`Preg_FL_Width-1:0] wakebus_3_prd,
    input logic [2:0] wakebus_3_lpv,
    input logic [`Preg_FL_Width-1:0] wakebus_4_prd,
    input logic [`Preg_FL_Width-1:0] wakebus_5_prd,
      // fulln signals
    input logic fulln  

    );

    logic [8:0] free_entry_0;
    logic [8:0] free_entry_1;
    logic [8:0] free_entry_2;

    // arbitration signals
    logic req_0;    //wait
    logic req_1;
    logic req_2;
    logic req_3;
    logic req_4;
    logic req_5;
    logic req_6;
    logic req_7;
    logic req_8;
    logic [8:0] select_item_idxOH;
    logic [8:0] grant;
    logic grant_div;

    logic is_div_0;
    logic is_div_1;
    logic is_div_2;
    logic is_div_3;
    logic is_div_4;
    logic is_div_5;
    logic is_div_6;
    logic is_div_7;
    logic is_div_8;

    // recycling signals
    logic recycle_valid;
    logic [8:0] recycle_bits;

    // ready signals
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

    // enqueue signals
    logic iq_enq_valid_0;
    logic iq_enq_valid_1;
    logic iq_enq_valid_2;

  

    assign iq_enq_valid_0 = enq_ready & io_enq_0_valid;
    assign iq_enq_valid_1 = enq_ready & io_enq_1_valid;
    assign iq_enq_valid_2 = enq_ready & io_enq_2_valid;

    assign iq_0_rjRdy_enable =  io_enq_0_rjRdy | 
                                wakebus_0_prd == io_enq_0_prj |
                                wakebus_1_prd == io_enq_0_prj |
                                wakebus_2_prd == io_enq_0_prj |
                                wakebus_3_prd == io_enq_0_prj |
                                wakebus_4_prd == io_enq_0_prj |
                                wakebus_5_prd == io_enq_0_prj;
    assign iq_0_rkRdy_enable =  io_enq_0_rkRdy |
                                wakebus_0_prd == io_enq_0_prk |
                                wakebus_1_prd == io_enq_0_prk |
                                wakebus_2_prd == io_enq_0_prk |
                                wakebus_3_prd == io_enq_0_prk |
                                wakebus_4_prd == io_enq_0_prk |
                                wakebus_5_prd == io_enq_0_prk;
    assign iq_1_rjRdy_enable =  io_enq_1_rjRdy | 
                                wakebus_0_prd == io_enq_1_prj |
                                wakebus_1_prd == io_enq_1_prj |
                                wakebus_2_prd == io_enq_1_prj |
                                wakebus_3_prd == io_enq_1_prj |
                                wakebus_4_prd == io_enq_1_prj |
                                wakebus_5_prd == io_enq_1_prj;
    assign iq_1_rkRdy_enable =  io_enq_1_rkRdy |
                                wakebus_0_prd == io_enq_1_prk |
                                wakebus_1_prd == io_enq_1_prk |
                                wakebus_2_prd == io_enq_1_prk |
                                wakebus_3_prd == io_enq_1_prk |
                                wakebus_4_prd == io_enq_1_prk |
                                wakebus_5_prd == io_enq_1_prk;
    assign iq_2_rjRdy_enable = io_enq_2_rjRdy |
                               wakebus_0_prd == io_enq_2_prj |
                               wakebus_1_prd == io_enq_2_prj |
                               wakebus_2_prd == io_enq_2_prj |
                               wakebus_3_prd == io_enq_2_prj |
                               wakebus_4_prd == io_enq_2_prj |
                               wakebus_5_prd == io_enq_2_prj;
    assign iq_2_rkRdy_enable = io_enq_2_rkRdy |
                               wakebus_0_prd == io_enq_2_prk |
                               wakebus_1_prd == io_enq_2_prk |
                               wakebus_2_prd == io_enq_2_prk |
                               wakebus_3_prd == io_enq_2_prk |
                               wakebus_4_prd == io_enq_2_prk |
                               wakebus_5_prd == io_enq_2_prk;
                               
    assign iq_0_rjlpv_enable = {io_enq_0_prjlpv[1:0],1'h0} | 
                               {2'h0,wakebus_0_prd == io_enq_0_prj} |
                               {2'h0,wakebus_1_prd == io_enq_0_prj} |
                               {2'h0,wakebus_2_prd == io_enq_0_prj} |
                               {2'h0,wakebus_3_prd == io_enq_0_prj};
 
     assign iq_0_rklpv_enable = {io_enq_0_prklpv[1:0],1'h0} | 
                               {2'h0,wakebus_0_prd == io_enq_0_prk} |
                               {2'h0,wakebus_1_prd == io_enq_0_prk} |
                               {2'h0,wakebus_2_prd == io_enq_0_prk} |
                               {2'h0,wakebus_3_prd == io_enq_0_prk};
 
     assign iq_1_rjlpv_enable = {io_enq_1_prjlpv[1:0],1'h0} | 
                               {2'h0,wakebus_0_prd == io_enq_1_prj} |
                               {2'h0,wakebus_1_prd == io_enq_1_prj} |
                               {2'h0,wakebus_2_prd == io_enq_1_prj} |
                               {2'h0,wakebus_3_prd == io_enq_1_prj};
     assign iq_1_rklpv_enable = {io_enq_1_prklpv[1:0],1'h0} | 
                               {2'h0,wakebus_0_prd == io_enq_1_prk} |
                               {2'h0,wakebus_1_prd == io_enq_1_prk} |
                               {2'h0,wakebus_2_prd == io_enq_1_prk} |
                               {2'h0,wakebus_3_prd == io_enq_1_prk};
     assign iq_2_rjlpv_enable = {io_enq_2_prjlpv[1:0],1'h0} | 
                               {2'h0,wakebus_0_prd == io_enq_2_prj} |
                               {2'h0,wakebus_1_prd == io_enq_2_prj} |
                               {2'h0,wakebus_2_prd == io_enq_2_prj} |
                               {2'h0,wakebus_3_prd == io_enq_2_prj};                              
     assign iq_2_rklpv_enable = {io_enq_2_prklpv[1:0],1'h0} | 
                               {2'h0,wakebus_0_prd == io_enq_2_prk} |
                               {2'h0,wakebus_1_prd == io_enq_2_prk} |
                               {2'h0,wakebus_2_prd == io_enq_2_prk} |
                               {2'h0,wakebus_3_prd == io_enq_2_prk};
    

    logic iq_0_0_instexi;
    logic iq_0_0_valid;
    logic [31:0] iq_0_0_pc;
    logic [21:0] iq_0_0_op;
    logic [31:0] iq_0_0_imm;
    logic [`Preg_FL_Width-1:0] iq_0_0_prj;
    logic [`Preg_FL_Width-1:0] iq_0_0_prk;
    logic [`Preg_FL_Width-1:0] iq_0_0_prd;
    logic iq_0_0_rdVld;
    logic iq_0_0_rjVld;
    logic iq_0_0_rkVld;
    logic iq_0_0_rjRdy;
    logic iq_0_0_rkRdy;
    logic [13:0] iq_0_0_robIdx_offset;
    logic [2:0] iq_0_0_robIdx_qidx;
    logic iq_0_0_robIdx_high;
    logic [2:0] iq_0_0_prjlpv;
    logic [2:0] iq_0_0_prklpv;

    always @ (posedge clock)  begin
        if(reset | flush) begin
          iq_0_0_pc <= 32'b0;
          iq_0_0_op <= 22'b0;
          iq_0_0_imm <= 32'b0;
          iq_0_0_prj <= `Preg_FL_Width'b0;
          iq_0_0_prk <= `Preg_FL_Width'b0;
          iq_0_0_prd <= `Preg_FL_Width'b0;
          iq_0_0_rdVld <= 1'b0;
          iq_0_0_rjVld <= 1'b0;
          iq_0_0_rkVld <= 1'b0;
          iq_0_0_robIdx_offset <= 14'b0;
          iq_0_0_robIdx_qidx <= 3'b0;
          iq_0_0_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[0]) begin
          iq_0_0_pc <= io_enq_0_pc;
          iq_0_0_op <= io_enq_0_op;
          iq_0_0_imm <= io_enq_0_imm;
          iq_0_0_prj <= io_enq_0_prj;
          iq_0_0_prk <= io_enq_0_prk;
          iq_0_0_prd <= io_enq_0_prd;
          iq_0_0_rdVld <= io_enq_0_rdVld;
          iq_0_0_rjVld <= io_enq_0_rjVld;
          iq_0_0_rkVld <= io_enq_0_rkVld;
          iq_0_0_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_0_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_0_robIdx_high <= io_enq_0_robIdx_high;
        end
        else if(iq_enq_valid_1 & free_entry_1[0]) begin
          iq_0_0_pc <= io_enq_1_pc;
          iq_0_0_op <= io_enq_1_op;
          iq_0_0_imm <= io_enq_1_imm;
          iq_0_0_prj <= io_enq_1_prj;
          iq_0_0_prk <= io_enq_1_prk;
          iq_0_0_prd <= io_enq_1_prd;
          iq_0_0_rdVld <= io_enq_1_rdVld;
          iq_0_0_rjVld <= io_enq_1_rjVld;
          iq_0_0_rkVld <= io_enq_1_rkVld;
          iq_0_0_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_0_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_0_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[0]) begin
          iq_0_0_pc <= io_enq_2_pc;
          iq_0_0_op <= io_enq_2_op;
          iq_0_0_imm <= io_enq_2_imm;
          iq_0_0_prj <= io_enq_2_prj;
          iq_0_0_prk <= io_enq_2_prk;
          iq_0_0_prd <= io_enq_2_prd;
          iq_0_0_rdVld <= io_enq_2_rdVld;
          iq_0_0_rjVld <= io_enq_2_rjVld;
          iq_0_0_rkVld <= io_enq_2_rkVld;
          iq_0_0_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_0_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_0_robIdx_high <= io_enq_2_robIdx_high;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_0_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_0_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[0]) begin
          iq_0_0_prjlpv <= iq_0_rjlpv_enable ;
        end
        else if(iq_enq_valid_1 & free_entry_1[0]) begin
          iq_0_0_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[0]) begin
          iq_0_0_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[0]) begin
          iq_0_0_prjlpv <= 3'b0;
        end
        else if(| iq_0_0_prjlpv) begin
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

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_0_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_0_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[0]) begin
          iq_0_0_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[0]) begin
          iq_0_0_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[0]) begin
          iq_0_0_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[0]) begin
          iq_0_0_prklpv <= 3'b0;
        end
        else if(| iq_0_0_prklpv) begin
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

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_0_valid <= 1'b0;
        end
        else if(flush) begin
          iq_0_0_valid <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[0]) begin
          iq_0_0_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[0]) begin
          iq_0_0_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[0]) begin
          iq_0_0_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[0]) begin
          iq_0_0_valid <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_0_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_0_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[0]) begin
          iq_0_0_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[0]) begin
          iq_0_0_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[0]) begin
          iq_0_0_instexi <= 1'b1;
        end
        else if(select_item_idxOH[0]) begin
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
        else if(iq_enq_valid_0 & free_entry_0[0]) begin
          iq_0_0_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[0]) begin
          iq_0_0_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[0]) begin
          iq_0_0_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[0]) begin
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
        else if(iq_enq_valid_0 & free_entry_0[0]) begin
          iq_0_0_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[0]) begin
          iq_0_0_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[0]) begin
          iq_0_0_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[0]) begin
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

      logic iq_0_1_instexi;
      logic iq_0_1_valid;
      logic [31:0] iq_0_1_pc;
      logic [21:0] iq_0_1_op;
      logic [31:0] iq_0_1_imm;
      logic [`Preg_FL_Width-1:0] iq_0_1_prj;
      logic [`Preg_FL_Width-1:0] iq_0_1_prk;
      logic [`Preg_FL_Width-1:0] iq_0_1_prd;
      logic iq_0_1_rdVld;
      logic iq_0_1_rjVld;
      logic iq_0_1_rkVld;
      logic iq_0_1_rjRdy;
      logic iq_0_1_rkRdy;
      logic [13:0] iq_0_1_robIdx_offset;
      logic [2:0] iq_0_1_robIdx_qidx;
      logic iq_0_1_robIdx_high;
      logic [2:0] iq_0_1_prjlpv;
      logic [2:0] iq_0_1_prklpv;

      always @ (posedge clock)  begin
        if(reset | flush) begin
          iq_0_1_pc <= 32'b0;
          iq_0_1_op <= 22'b0;
          iq_0_1_imm <= 32'b0;
          iq_0_1_prj <= `Preg_FL_Width'b0;
          iq_0_1_prk <= `Preg_FL_Width'b0;
          iq_0_1_prd <= `Preg_FL_Width'b0;
          iq_0_1_rdVld <= 1'b0;
          iq_0_1_rjVld <= 1'b0;
          iq_0_1_rkVld <= 1'b0;
          iq_0_1_robIdx_offset <= 14'b0;
          iq_0_1_robIdx_qidx <= 3'b0;
          iq_0_1_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[1]) begin
          iq_0_1_pc <= io_enq_0_pc;
          iq_0_1_op <= io_enq_0_op;
          iq_0_1_imm <= io_enq_0_imm;
          iq_0_1_prj <= io_enq_0_prj;
          iq_0_1_prk <= io_enq_0_prk;
          iq_0_1_prd <= io_enq_0_prd;
          iq_0_1_rdVld <= io_enq_0_rdVld;
          iq_0_1_rjVld <= io_enq_0_rjVld;
          iq_0_1_rkVld <= io_enq_0_rkVld;
          iq_0_1_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_1_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_1_robIdx_high <= io_enq_0_robIdx_high;
        end
        else if(iq_enq_valid_1 & free_entry_1[1]) begin
          iq_0_1_pc <= io_enq_1_pc;
          iq_0_1_op <= io_enq_1_op;
          iq_0_1_imm <= io_enq_1_imm;
          iq_0_1_prj <= io_enq_1_prj;
          iq_0_1_prk <= io_enq_1_prk;
          iq_0_1_prd <= io_enq_1_prd;
          iq_0_1_rdVld <= io_enq_1_rdVld;
          iq_0_1_rjVld <= io_enq_1_rjVld;
          iq_0_1_rkVld <= io_enq_1_rkVld;
          iq_0_1_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_1_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_1_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[1]) begin
          iq_0_1_pc <= io_enq_2_pc;
          iq_0_1_op <= io_enq_2_op;
          iq_0_1_imm <= io_enq_2_imm;
          iq_0_1_prj <= io_enq_2_prj;
          iq_0_1_prk <= io_enq_2_prk;
          iq_0_1_prd <= io_enq_2_prd;
          iq_0_1_rdVld <= io_enq_2_rdVld;
          iq_0_1_rjVld <= io_enq_2_rjVld;
          iq_0_1_rkVld <= io_enq_2_rkVld;
          iq_0_1_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_1_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_1_robIdx_high <= io_enq_2_robIdx_high;

        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_1_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_1_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[1]) begin
          iq_0_1_prjlpv <= iq_0_rjlpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[1]) begin
          iq_0_1_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[1]) begin
          iq_0_1_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[1]) begin
          iq_0_1_prjlpv <= 3'b0;
        end
        else if(| iq_0_1_prjlpv) begin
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

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_1_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_1_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[1]) begin
          iq_0_1_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[1]) begin
          iq_0_1_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[1]) begin
          iq_0_1_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[1]) begin
          iq_0_1_prklpv <= 3'b0;
        end
        else if(| iq_0_1_prklpv) begin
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
        else if(iq_enq_valid_0 & free_entry_0[1]) begin
          iq_0_1_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[1]) begin
          iq_0_1_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[1]) begin
          iq_0_1_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[1]) begin
          iq_0_1_valid <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_1_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_1_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[1]) begin
          iq_0_1_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[1]) begin
          iq_0_1_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[1]) begin
          iq_0_1_instexi <= 1'b1;
        end
        else if(select_item_idxOH[1]) begin
          iq_0_1_instexi <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_1_rjRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_1_rjRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[1]) begin
          iq_0_1_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[1]) begin
          iq_0_1_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[1]) begin
          iq_0_1_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[1]) begin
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
        else if(iq_enq_valid_0 & free_entry_0[1]) begin
          iq_0_1_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[1]) begin
          iq_0_1_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[1]) begin
          iq_0_1_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[1]) begin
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

      logic iq_0_2_instexi;
      logic iq_0_2_valid;
      logic [31:0] iq_0_2_pc;
      logic [21:0] iq_0_2_op;
      logic [31:0] iq_0_2_imm;
      logic [`Preg_FL_Width-1:0] iq_0_2_prj;
      logic [`Preg_FL_Width-1:0] iq_0_2_prk;
      logic [`Preg_FL_Width-1:0] iq_0_2_prd;
      logic iq_0_2_rdVld;
      logic iq_0_2_rjVld;
      logic iq_0_2_rkVld;
      logic iq_0_2_rjRdy;
      logic iq_0_2_rkRdy;
      logic [13:0] iq_0_2_robIdx_offset;
      logic [2:0] iq_0_2_robIdx_qidx;
      logic iq_0_2_robIdx_high;
      logic [2:0] iq_0_2_prjlpv;
      logic [2:0] iq_0_2_prklpv;

      always @ (posedge clock)  begin
        if(reset | flush) begin
          iq_0_2_pc <= 32'b0;
          iq_0_2_op <= 22'b0;
          iq_0_2_imm <= 32'b0;
          iq_0_2_prj <= `Preg_FL_Width'b0;
          iq_0_2_prk <= `Preg_FL_Width'b0;
          iq_0_2_prd <= `Preg_FL_Width'b0;
          iq_0_2_rdVld <= 1'b0;
          iq_0_2_rjVld <= 1'b0;
          iq_0_2_rkVld <= 1'b0;
          iq_0_2_robIdx_offset <= 14'b0;
          iq_0_2_robIdx_qidx <= 3'b0;
          iq_0_2_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[2]) begin
          iq_0_2_pc <= io_enq_0_pc;
          iq_0_2_op <= io_enq_0_op;
          iq_0_2_imm <= io_enq_0_imm;
          iq_0_2_prj <= io_enq_0_prj;
          iq_0_2_prk <= io_enq_0_prk;
          iq_0_2_prd <= io_enq_0_prd;
          iq_0_2_rdVld <= io_enq_0_rdVld;
          iq_0_2_rjVld <= io_enq_0_rjVld;
          iq_0_2_rkVld <= io_enq_0_rkVld;
          iq_0_2_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_2_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_2_robIdx_high <= io_enq_0_robIdx_high;
        end
        else if(iq_enq_valid_1 & free_entry_1[2]) begin
          iq_0_2_pc <= io_enq_1_pc;
          iq_0_2_op <= io_enq_1_op;
          iq_0_2_imm <= io_enq_1_imm;
          iq_0_2_prj <= io_enq_1_prj;
          iq_0_2_prk <= io_enq_1_prk;
          iq_0_2_prd <= io_enq_1_prd;
          iq_0_2_rdVld <= io_enq_1_rdVld;
          iq_0_2_rjVld <= io_enq_1_rjVld;
          iq_0_2_rkVld <= io_enq_1_rkVld;
          iq_0_2_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_2_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_2_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[2]) begin
          iq_0_2_pc <= io_enq_2_pc;
          iq_0_2_op <= io_enq_2_op;
          iq_0_2_imm <= io_enq_2_imm;
          iq_0_2_prj <= io_enq_2_prj;
          iq_0_2_prk <= io_enq_2_prk;
          iq_0_2_prd <= io_enq_2_prd;
          iq_0_2_rdVld <= io_enq_2_rdVld;
          iq_0_2_rjVld <= io_enq_2_rjVld;
          iq_0_2_rkVld <= io_enq_2_rkVld;
          iq_0_2_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_2_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_2_robIdx_high <= io_enq_2_robIdx_high;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_2_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_2_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[2]) begin
          iq_0_2_prjlpv <= iq_0_rjlpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[2]) begin
          iq_0_2_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[2]) begin
          iq_0_2_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[2]) begin
          iq_0_2_prjlpv <= 3'b0;
        end
        else if(| iq_0_2_prjlpv) begin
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

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_2_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_2_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[2]) begin
          iq_0_2_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[2]) begin
          iq_0_2_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[2]) begin
          iq_0_2_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[2]) begin
          iq_0_2_prklpv <= 3'b0;
        end
        else if(| iq_0_2_prklpv) begin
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
          iq_0_2_valid <= 1'b0;
        end
        else if(flush) begin
          iq_0_2_valid <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[2]) begin
          iq_0_2_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[2]) begin
          iq_0_2_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[2]) begin
          iq_0_2_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[2]) begin
          iq_0_2_valid <= 1'b0;
        end
      end
      
      always @ (posedge clock) begin
        if(reset) begin
          iq_0_2_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_2_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[2]) begin
          iq_0_2_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[2]) begin
          iq_0_2_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[2]) begin
          iq_0_2_instexi <= 1'b1;
        end
        else if(select_item_idxOH[2]) begin
          iq_0_2_instexi <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_2_rjRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_2_rjRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[2]) begin
          iq_0_2_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[2]) begin
          iq_0_2_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[2]) begin
          iq_0_2_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[2]) begin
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
        else if(iq_enq_valid_0 & free_entry_0[2]) begin
          iq_0_2_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[2]) begin
          iq_0_2_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[2]) begin
          iq_0_2_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[2]) begin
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

      logic iq_0_3_instexi;
      logic iq_0_3_valid;
      logic [31:0] iq_0_3_pc;
      logic [21:0] iq_0_3_op;
      logic [31:0] iq_0_3_imm;
      logic [`Preg_FL_Width-1:0] iq_0_3_prj;
      logic [`Preg_FL_Width-1:0] iq_0_3_prk;
      logic [`Preg_FL_Width-1:0] iq_0_3_prd;
      logic iq_0_3_rdVld;
      logic iq_0_3_rjVld;
      logic iq_0_3_rkVld;
      logic iq_0_3_rjRdy;
      logic iq_0_3_rkRdy;
      logic [13:0] iq_0_3_robIdx_offset;
      logic [2:0] iq_0_3_robIdx_qidx;
      logic iq_0_3_robIdx_high;
      logic [2:0] iq_0_3_prjlpv;
      logic [2:0] iq_0_3_prklpv;
  
      always @ (posedge clock)  begin
        if(reset | flush)   begin
          iq_0_3_pc <= 32'b0;
          iq_0_3_op <= 22'b0;
          iq_0_3_imm <= 32'b0;
          iq_0_3_prj <= `Preg_FL_Width'b0;
          iq_0_3_prk <= `Preg_FL_Width'b0;
          iq_0_3_prd <= `Preg_FL_Width'b0;
          iq_0_3_rdVld <= 1'b0;
          iq_0_3_rjVld <= 1'b0;
          iq_0_3_rkVld <= 1'b0;
          iq_0_3_robIdx_offset <= 14'b0;
          iq_0_3_robIdx_qidx <= 3'b0;
          iq_0_3_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[3]) begin
          iq_0_3_pc <= io_enq_0_pc;
          iq_0_3_op <= io_enq_0_op;
          iq_0_3_imm <= io_enq_0_imm;
          iq_0_3_prj <= io_enq_0_prj;
          iq_0_3_prk <= io_enq_0_prk;
          iq_0_3_prd <= io_enq_0_prd;
          iq_0_3_rdVld <= io_enq_0_rdVld;
          iq_0_3_rjVld <= io_enq_0_rjVld;
          iq_0_3_rkVld <= io_enq_0_rkVld;
          iq_0_3_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_3_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_3_robIdx_high <= io_enq_0_robIdx_high; 
        end
        else if(iq_enq_valid_1 & free_entry_1[3]) begin
          iq_0_3_pc <= io_enq_1_pc;
          iq_0_3_op <= io_enq_1_op;
          iq_0_3_imm <= io_enq_1_imm;
          iq_0_3_prj <= io_enq_1_prj;
          iq_0_3_prk <= io_enq_1_prk;
          iq_0_3_prd <= io_enq_1_prd;
          iq_0_3_rdVld <= io_enq_1_rdVld;
          iq_0_3_rjVld <= io_enq_1_rjVld;
          iq_0_3_rkVld <= io_enq_1_rkVld;
          iq_0_3_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_3_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_3_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[3]) begin
          iq_0_3_pc <= io_enq_2_pc;
          iq_0_3_op <= io_enq_2_op;
          iq_0_3_imm <= io_enq_2_imm;
          iq_0_3_prj <= io_enq_2_prj;
          iq_0_3_prk <= io_enq_2_prk;
          iq_0_3_prd <= io_enq_2_prd;
          iq_0_3_rdVld <= io_enq_2_rdVld;
          iq_0_3_rjVld <= io_enq_2_rjVld;
          iq_0_3_rkVld <= io_enq_2_rkVld;
          iq_0_3_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_3_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_3_robIdx_high <= io_enq_2_robIdx_high;
      end
    end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_3_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_3_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[3]) begin
          iq_0_3_prjlpv <= iq_0_rjlpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[3]) begin
          iq_0_3_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[3]) begin
          iq_0_3_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[3]) begin
          iq_0_3_prjlpv <= 3'b0;
        end
        else if(| iq_0_3_prjlpv) begin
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

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_3_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_3_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[3]) begin
          iq_0_3_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[3]) begin
          iq_0_3_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[3]) begin
          iq_0_3_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[3]) begin
          iq_0_3_prklpv <= 3'b0;
        end
        else if(| iq_0_3_prklpv) begin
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
          iq_0_3_valid <= 1'b0;
        end
        else if(flush) begin
          iq_0_3_valid <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[3]) begin
          iq_0_3_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[3]) begin
          iq_0_3_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[3]) begin
          iq_0_3_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[3]) begin
          iq_0_3_valid <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_3_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_3_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[3]) begin
          iq_0_3_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[3]) begin
          iq_0_3_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[3]) begin
          iq_0_3_instexi <= 1'b1;
        end
        else if(select_item_idxOH[3]) begin
          iq_0_3_instexi <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_3_rjRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_3_rjRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[3]) begin
          iq_0_3_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[3]) begin
          iq_0_3_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[3]) begin
          iq_0_3_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[3]) begin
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
        else if(iq_enq_valid_0 & free_entry_0[3]) begin
          iq_0_3_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[3]) begin
          iq_0_3_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[3]) begin
          iq_0_3_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[3]) begin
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
      
      logic iq_0_4_instexi;
      logic iq_0_4_valid;
      logic [31:0] iq_0_4_pc;
      logic [21:0] iq_0_4_op;
      logic [31:0] iq_0_4_imm;
      logic [`Preg_FL_Width-1:0] iq_0_4_prj;
      logic [`Preg_FL_Width-1:0] iq_0_4_prk;
      logic [`Preg_FL_Width-1:0] iq_0_4_prd;
      logic iq_0_4_rdVld;
      logic iq_0_4_rjVld;
      logic iq_0_4_rkVld;
      logic iq_0_4_rjRdy;
      logic iq_0_4_rkRdy;
      logic [13:0] iq_0_4_robIdx_offset;
      logic [2:0] iq_0_4_robIdx_qidx;
      logic iq_0_4_robIdx_high;
      logic [2:0] iq_0_4_prjlpv;
      logic [2:0] iq_0_4_prklpv;
 
      always @ (posedge clock) begin
        if(reset | flush) begin
          iq_0_4_pc <= 32'b0;
          iq_0_4_op <= 22'b0;
          iq_0_4_imm <= 32'b0;
          iq_0_4_prj <= `Preg_FL_Width'b0;
          iq_0_4_prk <= `Preg_FL_Width'b0;
          iq_0_4_prd <= `Preg_FL_Width'b0;
          iq_0_4_rdVld <= 1'b0;
          iq_0_4_rjVld <= 1'b0;
          iq_0_4_rkVld <= 1'b0;
          iq_0_4_robIdx_offset <= 14'b0;
          iq_0_4_robIdx_qidx <= 3'b0;
          iq_0_4_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[4]) begin
          iq_0_4_pc <= io_enq_0_pc;
          iq_0_4_op <= io_enq_0_op;
          iq_0_4_imm <= io_enq_0_imm;
          iq_0_4_prj <= io_enq_0_prj;
          iq_0_4_prk <= io_enq_0_prk;
          iq_0_4_prd <= io_enq_0_prd;
          iq_0_4_rdVld <= io_enq_0_rdVld;
          iq_0_4_rjVld <= io_enq_0_rjVld;
          iq_0_4_rkVld <= io_enq_0_rkVld;
          iq_0_4_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_4_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_4_robIdx_high <= io_enq_0_robIdx_high;
        end
        else if(iq_enq_valid_1 & free_entry_1[4]) begin
          iq_0_4_pc <= io_enq_1_pc;
          iq_0_4_op <= io_enq_1_op;
          iq_0_4_imm <= io_enq_1_imm;
          iq_0_4_prj <= io_enq_1_prj;
          iq_0_4_prk <= io_enq_1_prk;
          iq_0_4_prd <= io_enq_1_prd;
          iq_0_4_rdVld <= io_enq_1_rdVld;
          iq_0_4_rjVld <= io_enq_1_rjVld;
          iq_0_4_rkVld <= io_enq_1_rkVld;
          iq_0_4_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_4_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_4_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[4]) begin
          iq_0_4_pc <= io_enq_2_pc;
          iq_0_4_op <= io_enq_2_op;
          iq_0_4_imm <= io_enq_2_imm;
          iq_0_4_prj <= io_enq_2_prj;
          iq_0_4_prk <= io_enq_2_prk;
          iq_0_4_prd <= io_enq_2_prd;
          iq_0_4_rdVld <= io_enq_2_rdVld;
          iq_0_4_rjVld <= io_enq_2_rjVld;
          iq_0_4_rkVld <= io_enq_2_rkVld;
          iq_0_4_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_4_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_4_robIdx_high <= io_enq_2_robIdx_high;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_4_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_4_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[4]) begin
          iq_0_4_prjlpv <= iq_0_rjlpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[4]) begin
          iq_0_4_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[4]) begin
          iq_0_4_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[4]) begin
          iq_0_4_prjlpv <= 3'b0;
        end
        else if(| iq_0_4_prjlpv) begin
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

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_4_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_4_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[4]) begin
          iq_0_4_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[4]) begin
          iq_0_4_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[4]) begin
          iq_0_4_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[4]) begin
          iq_0_4_prklpv <= 3'b0;
        end
        else if(| iq_0_4_prklpv) begin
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
          iq_0_4_valid <= 1'b0;
        end
        else if(flush) begin
          iq_0_4_valid <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[4]) begin
          iq_0_4_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[4]) begin
          iq_0_4_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[4]) begin
          iq_0_4_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[4]) begin
          iq_0_4_valid <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_4_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_4_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[4]) begin
          iq_0_4_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[4]) begin
          iq_0_4_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[4]) begin
          iq_0_4_instexi <= 1'b1;
        end
        else if(select_item_idxOH[4]) begin
          iq_0_4_instexi <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_4_rjRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_4_rjRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[4]) begin
          iq_0_4_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[4]) begin
          iq_0_4_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[4]) begin
          iq_0_4_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[4]) begin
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
        else if(iq_enq_valid_0 & free_entry_0[4]) begin
          iq_0_4_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[4]) begin
          iq_0_4_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[4]) begin
          iq_0_4_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[4]) begin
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

      logic iq_0_5_instexi;
      logic iq_0_5_valid;
      logic [31:0] iq_0_5_pc;
      logic [21:0] iq_0_5_op;
      logic [31:0] iq_0_5_imm;
      logic [`Preg_FL_Width-1:0] iq_0_5_prj;
      logic [`Preg_FL_Width-1:0] iq_0_5_prk;
      logic [`Preg_FL_Width-1:0] iq_0_5_prd;
      logic iq_0_5_rdVld;
      logic iq_0_5_rjVld;
      logic iq_0_5_rkVld;
      logic iq_0_5_rjRdy;
      logic iq_0_5_rkRdy;
      logic [13:0] iq_0_5_robIdx_offset;
      logic [2:0] iq_0_5_robIdx_qidx;
      logic iq_0_5_robIdx_high;
      logic [2:0] iq_0_5_prjlpv;
      logic [2:0] iq_0_5_prklpv;

      always @ (posedge clock)  begin
        if(reset | flush) begin
          iq_0_5_pc <= 32'b0;
          iq_0_5_op <= 22'b0;
          iq_0_5_imm <= 32'b0;
          iq_0_5_prj <= `Preg_FL_Width'b0;
          iq_0_5_prk <= `Preg_FL_Width'b0;
          iq_0_5_prd <= `Preg_FL_Width'b0;
          iq_0_5_rdVld <= 1'b0;
          iq_0_5_rjVld <= 1'b0;
          iq_0_5_rkVld <= 1'b0;
          iq_0_5_robIdx_offset <= 14'b0;
          iq_0_5_robIdx_qidx <= 3'b0;
          iq_0_5_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[5]) begin
          iq_0_5_pc <= io_enq_0_pc;
          iq_0_5_op <= io_enq_0_op;
          iq_0_5_imm <= io_enq_0_imm;
          iq_0_5_prj <= io_enq_0_prj;
          iq_0_5_prk <= io_enq_0_prk;
          iq_0_5_prd <= io_enq_0_prd;
          iq_0_5_rdVld <= io_enq_0_rdVld;
          iq_0_5_rjVld <= io_enq_0_rjVld;
          iq_0_5_rkVld <= io_enq_0_rkVld;
          iq_0_5_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_5_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_5_robIdx_high <= io_enq_0_robIdx_high;
        end
        else if(iq_enq_valid_1 & free_entry_1[5]) begin
          iq_0_5_pc <= io_enq_1_pc;
          iq_0_5_op <= io_enq_1_op;
          iq_0_5_imm <= io_enq_1_imm;
          iq_0_5_prj <= io_enq_1_prj;
          iq_0_5_prk <= io_enq_1_prk;
          iq_0_5_prd <= io_enq_1_prd;
          iq_0_5_rdVld <= io_enq_1_rdVld;
          iq_0_5_rjVld <= io_enq_1_rjVld;
          iq_0_5_rkVld <= io_enq_1_rkVld;
          iq_0_5_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_5_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_5_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[5]) begin
          iq_0_5_pc <= io_enq_2_pc;
          iq_0_5_op <= io_enq_2_op;
          iq_0_5_imm <= io_enq_2_imm;
          iq_0_5_prj <= io_enq_2_prj;
          iq_0_5_prk <= io_enq_2_prk;
          iq_0_5_prd <= io_enq_2_prd;
          iq_0_5_rdVld <= io_enq_2_rdVld;
          iq_0_5_rjVld <= io_enq_2_rjVld;
          iq_0_5_rkVld <= io_enq_2_rkVld;
          iq_0_5_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_5_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_5_robIdx_high <= io_enq_2_robIdx_high;
        end
      end

      always @(posedge clock) begin
        if(reset) begin
          iq_0_5_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_5_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[5]) begin
          iq_0_5_prjlpv <= iq_0_rjlpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[5]) begin
          iq_0_5_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[5]) begin
          iq_0_5_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[5]) begin
          iq_0_5_prjlpv <= 3'b0;
        end
        else if(| iq_0_5_prjlpv) begin
          iq_0_5_prjlpv <= {iq_0_5_prjlpv[1:0],1'b0};
        end
        else if(wakebus_0_prd == iq_0_5_prj) begin
          iq_0_5_prjlpv <= wakebus_0_lpv;
        end
        else if(wakebus_1_prd == iq_0_5_prj) begin
          iq_0_5_prjlpv <= wakebus_1_lpv;
        end
        else if(wakebus_2_prd == iq_0_5_prj) begin
          iq_0_5_prjlpv <= wakebus_2_lpv;
        end
        else if(wakebus_3_prd == iq_0_5_prj) begin
          iq_0_5_prjlpv <= wakebus_3_lpv;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_5_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_5_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[5]) begin
          iq_0_5_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[5]) begin
          iq_0_5_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[5]) begin
          iq_0_5_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[5]) begin
          iq_0_5_prklpv <= 3'b0;
        end
        else if(| iq_0_5_prklpv) begin
          iq_0_5_prklpv <= {iq_0_5_prklpv[1:0], 1'b0};
        end
        else if(wakebus_0_prd == iq_0_5_prk) begin
          iq_0_5_prklpv <= wakebus_0_lpv;
        end
        else if(wakebus_1_prd == iq_0_5_prk) begin
          iq_0_5_prklpv <= wakebus_1_lpv;
        end
        else if(wakebus_2_prd == iq_0_5_prk) begin
          iq_0_5_prklpv <= wakebus_2_lpv;
        end
        else if(wakebus_3_prd == iq_0_5_prk) begin
          iq_0_5_prklpv <= wakebus_3_lpv;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_5_valid <= 1'b0;
        end
        else if(flush) begin
          iq_0_5_valid <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[5]) begin
          iq_0_5_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[5]) begin
          iq_0_5_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[5]) begin
          iq_0_5_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[5]) begin
          iq_0_5_valid <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_5_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_5_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[5]) begin
          iq_0_5_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[5]) begin
          iq_0_5_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[5]) begin
          iq_0_5_instexi <= 1'b1;
        end
        else if(select_item_idxOH[5]) begin
          iq_0_5_instexi <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_5_rjRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_5_rjRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[5]) begin
          iq_0_5_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[5]) begin
          iq_0_5_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[5]) begin
          iq_0_5_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[5]) begin
        iq_0_5_rjRdy <= 1'b0;
       end
       else begin
        iq_0_5_rjRdy <= iq_0_5_instexi & (wakebus_0_prd == iq_0_5_prj | 
                                            wakebus_1_prd == iq_0_5_prj |
                                            wakebus_2_prd == iq_0_5_prj |
                                            wakebus_3_prd == iq_0_5_prj |
                                            wakebus_4_prd == iq_0_5_prj |
                                            wakebus_5_prd == iq_0_5_prj | iq_0_5_rjRdy);
       end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_5_rkRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_5_rkRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[5]) begin
          iq_0_5_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[5]) begin
          iq_0_5_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[5]) begin
          iq_0_5_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[5]) begin
        iq_0_5_rkRdy <= 1'b0;
       end
       else begin
        iq_0_5_rkRdy <= iq_0_5_instexi & (wakebus_0_prd == iq_0_5_prk | 
                                            wakebus_1_prd == iq_0_5_prk |
                                            wakebus_2_prd == iq_0_5_prk |
                                            wakebus_3_prd == iq_0_5_prk |
                                            wakebus_4_prd == iq_0_5_prk |
                                            wakebus_5_prd == iq_0_5_prk | iq_0_5_rkRdy);
       end
    end

    logic iq_0_6_instexi;
    logic iq_0_6_valid;
    logic [31:0] iq_0_6_pc;
    logic [21:0] iq_0_6_op;
    logic [31:0] iq_0_6_imm;
    logic [`Preg_FL_Width-1:0] iq_0_6_prj;
    logic [`Preg_FL_Width-1:0] iq_0_6_prk;
    logic [`Preg_FL_Width-1:0] iq_0_6_prd;
    logic iq_0_6_rdVld;
    logic iq_0_6_rjVld;
    logic iq_0_6_rkVld;
    logic iq_0_6_rjRdy;
    logic iq_0_6_rkRdy;
    logic [13:0] iq_0_6_robIdx_offset;
    logic [2:0] iq_0_6_robIdx_qidx;
    logic iq_0_6_robIdx_high;
    logic [2:0] iq_0_6_prjlpv;
    logic [2:0] iq_0_6_prklpv;

    always @ (posedge clock)  begin
        if(reset | flush) begin
          iq_0_6_pc <= 32'b0;
          iq_0_6_op <= 22'b0;
          iq_0_6_imm <= 32'b0;
          iq_0_6_prj <= `Preg_FL_Width'b0;
          iq_0_6_prk <= `Preg_FL_Width'b0;
          iq_0_6_prd <= `Preg_FL_Width'b0;
          iq_0_6_rdVld <= 1'b0;
          iq_0_6_rjVld <= 1'b0;
          iq_0_6_rkVld <= 1'b0;
          iq_0_6_robIdx_offset <= 14'b0;
          iq_0_6_robIdx_qidx <= 3'b0;
          iq_0_6_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[6]) begin
          iq_0_6_pc <= io_enq_0_pc;
          iq_0_6_op <= io_enq_0_op;
          iq_0_6_imm <= io_enq_0_imm;
          iq_0_6_prj <= io_enq_0_prj;
          iq_0_6_prk <= io_enq_0_prk;
          iq_0_6_prd <= io_enq_0_prd;
          iq_0_6_rdVld <= io_enq_0_rdVld;
          iq_0_6_rjVld <= io_enq_0_rjVld;
          iq_0_6_rkVld <= io_enq_0_rkVld;
          iq_0_6_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_6_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_6_robIdx_high <= io_enq_0_robIdx_high;
        end
        else if(iq_enq_valid_1 & free_entry_1[6]) begin
          iq_0_6_pc <= io_enq_1_pc;
          iq_0_6_op <= io_enq_1_op;
          iq_0_6_imm <= io_enq_1_imm;
          iq_0_6_prj <= io_enq_1_prj;
          iq_0_6_prk <= io_enq_1_prk;
          iq_0_6_prd <= io_enq_1_prd;
          iq_0_6_rdVld <= io_enq_1_rdVld;
          iq_0_6_rjVld <= io_enq_1_rjVld;
          iq_0_6_rkVld <= io_enq_1_rkVld;
          iq_0_6_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_6_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_6_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[6]) begin
          iq_0_6_pc <= io_enq_2_pc;
          iq_0_6_op <= io_enq_2_op;
          iq_0_6_imm <= io_enq_2_imm;
          iq_0_6_prj <= io_enq_2_prj;
          iq_0_6_prk <= io_enq_2_prk;
          iq_0_6_prd <= io_enq_2_prd;
          iq_0_6_rdVld <= io_enq_2_rdVld;
          iq_0_6_rjVld <= io_enq_2_rjVld;
          iq_0_6_rkVld <= io_enq_2_rkVld;
          iq_0_6_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_6_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_6_robIdx_high <= io_enq_2_robIdx_high;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_6_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_6_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[6]) begin
          iq_0_6_prjlpv <= iq_0_rjlpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[6]) begin
          iq_0_6_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[6]) begin
          iq_0_6_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[6]) begin
          iq_0_6_prjlpv <= 3'b0;
        end
        else if(| iq_0_6_prjlpv) begin
          iq_0_6_prjlpv <= {iq_0_6_prjlpv[1:0],1'b0};
        end
        else if(wakebus_0_prd == iq_0_6_prj) begin
          iq_0_6_prjlpv <= wakebus_0_lpv;
        end
        else if(wakebus_1_prd == iq_0_6_prj) begin
          iq_0_6_prjlpv <= wakebus_1_lpv;
        end
        else if(wakebus_2_prd == iq_0_6_prj) begin
          iq_0_6_prjlpv <= wakebus_2_lpv;
        end
        else if(wakebus_3_prd == iq_0_6_prj) begin
          iq_0_6_prjlpv <= wakebus_3_lpv;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_6_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_6_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[6]) begin
          iq_0_6_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[6]) begin
          iq_0_6_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[6]) begin
          iq_0_6_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[6]) begin
          iq_0_6_prklpv <= 3'b0;
        end
        else if(| iq_0_6_prklpv) begin
          iq_0_6_prklpv <= {iq_0_6_prklpv[1:0],1'b0};
        end
        else if(wakebus_0_prd == iq_0_6_prk) begin
          iq_0_6_prklpv <= wakebus_0_lpv;
        end
        else if(wakebus_1_prd == iq_0_6_prk) begin
          iq_0_6_prklpv <= wakebus_1_lpv;
        end
        else if(wakebus_2_prd == iq_0_6_prk) begin
          iq_0_6_prklpv <= wakebus_2_lpv;
        end
        else if(wakebus_3_prd == iq_0_6_prk) begin
          iq_0_6_prklpv <= wakebus_3_lpv;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_6_valid <= 1'b0;
        end
        else if(flush) begin
          iq_0_6_valid <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[6]) begin
          iq_0_6_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[6]) begin
          iq_0_6_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[6]) begin
          iq_0_6_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[6]) begin
          iq_0_6_valid <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_6_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_6_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[6]) begin
          iq_0_6_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[6]) begin
          iq_0_6_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[6]) begin
          iq_0_6_instexi <= 1'b1;
        end
        else if(select_item_idxOH[6]) begin
          iq_0_6_instexi <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_6_rjRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_6_rjRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[6]) begin
          iq_0_6_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[6]) begin
          iq_0_6_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[6]) begin
          iq_0_6_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[6]) begin
        iq_0_6_rjRdy <= 1'b0;
       end
       else begin
        iq_0_6_rjRdy <= iq_0_6_instexi & (wakebus_0_prd == iq_0_6_prj | 
                                            wakebus_1_prd == iq_0_6_prj |
                                            wakebus_2_prd == iq_0_6_prj |
                                            wakebus_3_prd == iq_0_6_prj |
                                            wakebus_4_prd == iq_0_6_prj |
                                            wakebus_5_prd == iq_0_6_prj | iq_0_6_rjRdy);
       end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_6_rkRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_6_rkRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[6]) begin
          iq_0_6_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[6]) begin
          iq_0_6_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[6]) begin
          iq_0_6_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[6]) begin
        iq_0_6_rkRdy <= 1'b0;
       end
       else begin
        iq_0_6_rkRdy <= iq_0_6_instexi & (wakebus_0_prd == iq_0_6_prk | 
                                            wakebus_1_prd == iq_0_6_prk |
                                            wakebus_2_prd == iq_0_6_prk |
                                            wakebus_3_prd == iq_0_6_prk |
                                            wakebus_4_prd == iq_0_6_prk |
                                            wakebus_5_prd == iq_0_6_prk | iq_0_6_rkRdy);
       end
      end

    logic iq_0_7_instexi;
    logic iq_0_7_valid;
    logic [31:0] iq_0_7_pc;
    logic [21:0] iq_0_7_op;
    logic [31:0] iq_0_7_imm;
    logic [`Preg_FL_Width-1:0] iq_0_7_prj;
    logic [`Preg_FL_Width-1:0] iq_0_7_prk;
    logic [`Preg_FL_Width-1:0] iq_0_7_prd;
    logic iq_0_7_rdVld;
    logic iq_0_7_rjVld;
    logic iq_0_7_rkVld;
    logic iq_0_7_rjRdy;
    logic iq_0_7_rkRdy;
    logic [13:0] iq_0_7_robIdx_offset;
    logic [2:0] iq_0_7_robIdx_qidx;
    logic iq_0_7_robIdx_high;
    logic [2:0] iq_0_7_prjlpv;
    logic [2:0] iq_0_7_prklpv;

    always @ (posedge clock)  begin
        if(reset | flush) begin
          iq_0_7_pc <= 32'b0;
          iq_0_7_op <= 22'b0;
          iq_0_7_imm <= 32'b0;
          iq_0_7_prj <= `Preg_FL_Width'b0;
          iq_0_7_prk <= `Preg_FL_Width'b0;
          iq_0_7_prd <= `Preg_FL_Width'b0;
          iq_0_7_rdVld <= 1'b0;
          iq_0_7_rjVld <= 1'b0;
          iq_0_7_rkVld <= 1'b0;
          iq_0_7_robIdx_offset <= 14'b0;
          iq_0_7_robIdx_qidx <= 3'b0;
          iq_0_7_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[7]) begin
          iq_0_7_pc <= io_enq_0_pc;
          iq_0_7_op <= io_enq_0_op;
          iq_0_7_imm <= io_enq_0_imm;
          iq_0_7_prj <= io_enq_0_prj;
          iq_0_7_prk <= io_enq_0_prk;
          iq_0_7_prd <= io_enq_0_prd;
          iq_0_7_rdVld <= io_enq_0_rdVld;
          iq_0_7_rjVld <= io_enq_0_rjVld;
          iq_0_7_rkVld <= io_enq_0_rkVld;
          iq_0_7_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_7_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_7_robIdx_high <= io_enq_0_robIdx_high;
        end
        else if(iq_enq_valid_1 & free_entry_1[7]) begin
          iq_0_7_pc <= io_enq_1_pc;
          iq_0_7_op <= io_enq_1_op;
          iq_0_7_imm <= io_enq_1_imm;
          iq_0_7_prj <= io_enq_1_prj;
          iq_0_7_prk <= io_enq_1_prk;
          iq_0_7_prd <= io_enq_1_prd;
          iq_0_7_rdVld <= io_enq_1_rdVld;
          iq_0_7_rjVld <= io_enq_1_rjVld;
          iq_0_7_rkVld <= io_enq_1_rkVld;
          iq_0_7_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_7_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_7_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[7]) begin
          iq_0_7_pc <= io_enq_2_pc;
          iq_0_7_op <= io_enq_2_op;
          iq_0_7_imm <= io_enq_2_imm;
          iq_0_7_prj <= io_enq_2_prj;
          iq_0_7_prk <= io_enq_2_prk;
          iq_0_7_prd <= io_enq_2_prd;
          iq_0_7_rdVld <= io_enq_2_rdVld;
          iq_0_7_rjVld <= io_enq_2_rjVld;
          iq_0_7_rkVld <= io_enq_2_rkVld;
          iq_0_7_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_7_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_7_robIdx_high <= io_enq_2_robIdx_high;
        end
      end

      always @(posedge clock) begin
        if(reset) begin
          iq_0_7_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_7_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[7]) begin
          iq_0_7_prjlpv <= iq_0_rjlpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[7]) begin
          iq_0_7_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[7]) begin
          iq_0_7_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[7]) begin
          iq_0_7_prjlpv <= 3'b0;
        end
        else if(| iq_0_7_prjlpv) begin
          iq_0_7_prjlpv <= {iq_0_7_prjlpv[1:0],1'b0};
        end
        else if(wakebus_0_prd == iq_0_7_prj) begin
          iq_0_7_prjlpv <= wakebus_0_lpv;
        end
        else if(wakebus_1_prd == iq_0_7_prj) begin
          iq_0_7_prjlpv <= wakebus_1_lpv;
        end
        else if(wakebus_2_prd == iq_0_7_prj) begin
          iq_0_7_prjlpv <= wakebus_2_lpv;
        end
        else if(wakebus_3_prd == iq_0_7_prj) begin
          iq_0_7_prjlpv <= wakebus_3_lpv;
        end
      end

      always @(posedge clock) begin
        if(reset) begin
          iq_0_7_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_7_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[7]) begin
          iq_0_7_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[7]) begin
          iq_0_7_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[7]) begin
          iq_0_7_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[7]) begin
          iq_0_7_prklpv <= 3'b0;
        end
        else if(| iq_0_7_prklpv) begin
          iq_0_7_prklpv <= {iq_0_7_prklpv[1:0],1'b0};
        end
        else if(wakebus_0_prd == iq_0_7_prk) begin
          iq_0_7_prklpv <= wakebus_0_lpv;
        end
        else if(wakebus_1_prd == iq_0_7_prk) begin
          iq_0_7_prklpv <= wakebus_1_lpv;
        end
        else if(wakebus_2_prd == iq_0_7_prk) begin
          iq_0_7_prklpv <= wakebus_2_lpv;
        end
        else if(wakebus_3_prd == iq_0_7_prk) begin
          iq_0_7_prklpv <= wakebus_3_lpv;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_7_valid <= 1'b0;
        end
        else if(flush) begin
          iq_0_7_valid <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[7]) begin
          iq_0_7_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[7]) begin
          iq_0_7_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[7]) begin
          iq_0_7_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[7]) begin
          iq_0_7_valid <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_7_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_7_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[7]) begin
          iq_0_7_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[7]) begin
          iq_0_7_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[7]) begin
          iq_0_7_instexi <= 1'b1;
        end
        else if(select_item_idxOH[7]) begin
          iq_0_7_instexi <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_7_rjRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_7_rjRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[7]) begin
          iq_0_7_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[7]) begin
          iq_0_7_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[7]) begin
          iq_0_7_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[7]) begin
        iq_0_7_rjRdy <= 1'b0;
       end
       else begin
        iq_0_7_rjRdy <= iq_0_7_instexi & (wakebus_0_prd == iq_0_7_prj | 
                                            wakebus_1_prd == iq_0_7_prj |
                                            wakebus_2_prd == iq_0_7_prj |
                                            wakebus_3_prd == iq_0_7_prj |
                                            wakebus_4_prd == iq_0_7_prj |
                                            wakebus_5_prd == iq_0_7_prj | iq_0_7_rjRdy);
       end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_7_rkRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_7_rkRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[7]) begin
          iq_0_7_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[7]) begin
          iq_0_7_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[7]) begin
          iq_0_7_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[7]) begin
        iq_0_7_rkRdy <= 1'b0;
       end
       else begin
        iq_0_7_rkRdy <= iq_0_7_instexi & (wakebus_0_prd == iq_0_7_prk | 
                                            wakebus_1_prd == iq_0_7_prk |
                                            wakebus_2_prd == iq_0_7_prk |
                                            wakebus_3_prd == iq_0_7_prk |
                                            wakebus_4_prd == iq_0_7_prk |
                                            wakebus_5_prd == iq_0_7_prk | iq_0_7_rkRdy);
       end
      end

    logic iq_0_8_instexi;
    logic iq_0_8_valid;
    logic [31:0] iq_0_8_pc;
    logic [21:0] iq_0_8_op;
    logic [31:0] iq_0_8_imm;
    logic [`Preg_FL_Width-1:0] iq_0_8_prj;
    logic [`Preg_FL_Width-1:0] iq_0_8_prk;
    logic [`Preg_FL_Width-1:0] iq_0_8_prd;
    logic iq_0_8_rdVld;
    logic iq_0_8_rjVld;
    logic iq_0_8_rkVld;
    logic iq_0_8_rjRdy;
    logic iq_0_8_rkRdy;
    logic [13:0] iq_0_8_robIdx_offset;
    logic [2:0] iq_0_8_robIdx_qidx;
    logic iq_0_8_robIdx_high;
    logic [2:0] iq_0_8_prjlpv;
    logic [2:0] iq_0_8_prklpv;

    always @ (posedge clock)  begin
        if(reset | flush) begin
          iq_0_8_pc <= 32'b0;
          iq_0_8_op <= 22'b0;
          iq_0_8_imm <= 32'b0;
          iq_0_8_prj <= `Preg_FL_Width'b0;
          iq_0_8_prk <= `Preg_FL_Width'b0;
          iq_0_8_prd <= `Preg_FL_Width'b0;
          iq_0_8_rdVld <= 1'b0;
          iq_0_8_rjVld <= 1'b0;
          iq_0_8_rkVld <= 1'b0;
          iq_0_8_robIdx_offset <= 14'b0;
          iq_0_8_robIdx_qidx <= 3'b0;
          iq_0_8_robIdx_high <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[8]) begin
          iq_0_8_pc <= io_enq_0_pc;
          iq_0_8_op <= io_enq_0_op;
          iq_0_8_imm <= io_enq_0_imm;
          iq_0_8_prj <= io_enq_0_prj;
          iq_0_8_prk <= io_enq_0_prk;
          iq_0_8_prd <= io_enq_0_prd;
          iq_0_8_rdVld <= io_enq_0_rdVld;
          iq_0_8_rjVld <= io_enq_0_rjVld;
          iq_0_8_rkVld <= io_enq_0_rkVld;
          iq_0_8_robIdx_offset <= io_enq_0_robIdx_offset;
          iq_0_8_robIdx_qidx <= io_enq_0_robIdx_qidx;
          iq_0_8_robIdx_high <= io_enq_0_robIdx_high;
        end
        else if(iq_enq_valid_1 & free_entry_1[8]) begin
          iq_0_8_pc <= io_enq_1_pc;
          iq_0_8_op <= io_enq_1_op;
          iq_0_8_imm <= io_enq_1_imm;
          iq_0_8_prj <= io_enq_1_prj;
          iq_0_8_prk <= io_enq_1_prk;
          iq_0_8_prd <= io_enq_1_prd;
          iq_0_8_rdVld <= io_enq_1_rdVld;
          iq_0_8_rjVld <= io_enq_1_rjVld;
          iq_0_8_rkVld <= io_enq_1_rkVld;
          iq_0_8_robIdx_offset <= io_enq_1_robIdx_offset;
          iq_0_8_robIdx_qidx <= io_enq_1_robIdx_qidx;
          iq_0_8_robIdx_high <= io_enq_1_robIdx_high;
        end
        else if(iq_enq_valid_2 & free_entry_2[8]) begin
          iq_0_8_pc <= io_enq_2_pc;
          iq_0_8_op <= io_enq_2_op;
          iq_0_8_imm <= io_enq_2_imm;
          iq_0_8_prj <= io_enq_2_prj;
          iq_0_8_prk <= io_enq_2_prk;
          iq_0_8_prd <= io_enq_2_prd;
          iq_0_8_rdVld <= io_enq_2_rdVld;
          iq_0_8_rjVld <= io_enq_2_rjVld;
          iq_0_8_rkVld <= io_enq_2_rkVld;
          iq_0_8_robIdx_offset <= io_enq_2_robIdx_offset;
          iq_0_8_robIdx_qidx <= io_enq_2_robIdx_qidx;
          iq_0_8_robIdx_high <= io_enq_2_robIdx_high;
        end
      end

      always @(posedge clock) begin
        if(reset) begin
          iq_0_8_prjlpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_8_prjlpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[8]) begin
          iq_0_8_prjlpv <= iq_0_rjlpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[8]) begin
          iq_0_8_prjlpv <= iq_1_rjlpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[8]) begin
          iq_0_8_prjlpv <= iq_2_rjlpv_enable;
        end
        else if(grant[8]) begin
          iq_0_8_prjlpv <= 3'b0;
        end
        else if(| iq_0_8_prjlpv) begin
          iq_0_8_prjlpv <= {iq_0_8_prjlpv[1:0],1'b0};
        end
        else if(wakebus_0_prd == iq_0_8_prj) begin
          iq_0_8_prjlpv <= wakebus_0_lpv;
        end
        else if(wakebus_1_prd == iq_0_8_prj) begin
          iq_0_8_prjlpv <= wakebus_1_lpv;
        end
        else if(wakebus_2_prd == iq_0_8_prj) begin
          iq_0_8_prjlpv <= wakebus_2_lpv;
        end
        else if(wakebus_3_prd == iq_0_8_prj) begin
          iq_0_8_prjlpv <= wakebus_3_lpv;
        end
      end

      always @(posedge clock) begin
        if(reset) begin
          iq_0_8_prklpv <= 3'b0;
        end
        else if(flush) begin
          iq_0_8_prklpv <= 3'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[8]) begin
          iq_0_8_prklpv <= iq_0_rklpv_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[8]) begin
          iq_0_8_prklpv <= iq_1_rklpv_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[8]) begin
          iq_0_8_prklpv <= iq_2_rklpv_enable;
        end
        else if(grant[8]) begin
          iq_0_8_prklpv <= 3'b0;
        end
        else if(| iq_0_8_prklpv) begin
          iq_0_8_prklpv <= {iq_0_8_prklpv[1:0],1'b0};
        end
        else if(wakebus_0_prd == iq_0_8_prk) begin
          iq_0_8_prklpv <= wakebus_0_lpv;
        end
        else if(wakebus_1_prd == iq_0_8_prk) begin
          iq_0_8_prklpv <= wakebus_1_lpv;
        end
        else if(wakebus_2_prd == iq_0_8_prk) begin
          iq_0_8_prklpv <= wakebus_2_lpv;
        end
        else if(wakebus_3_prd == iq_0_8_prk) begin
          iq_0_8_prklpv <= wakebus_3_lpv;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_8_valid <= 1'b0;
        end
        else if(flush) begin
          iq_0_8_valid <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[8]) begin
          iq_0_8_valid <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[8]) begin
          iq_0_8_valid <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[8]) begin
          iq_0_8_valid <= 1'b1;
        end
        else if(recycle_valid & recycle_bits[8]) begin
          iq_0_8_valid <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_8_instexi <= 1'b0;
        end
        else if(flush) begin
          iq_0_8_instexi <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[8]) begin
          iq_0_8_instexi <= 1'b1;
        end
        else if(iq_enq_valid_1 & free_entry_1[8]) begin
          iq_0_8_instexi <= 1'b1;
        end
        else if(iq_enq_valid_2 & free_entry_2[8]) begin
          iq_0_8_instexi <= 1'b1;
        end
        else if(select_item_idxOH[8]) begin
          iq_0_8_instexi <= 1'b0;
        end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_8_rjRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_8_rjRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[8]) begin
          iq_0_8_rjRdy <= iq_0_rjRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[8]) begin
          iq_0_8_rjRdy <= iq_1_rjRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[8]) begin
          iq_0_8_rjRdy <= iq_2_rjRdy_enable;
        end
       else if(select_item_idxOH[8]) begin
        iq_0_8_rjRdy <= 1'b0;
       end
       else begin
        iq_0_8_rjRdy <= iq_0_8_instexi & (wakebus_0_prd == iq_0_8_prj | 
                                            wakebus_1_prd == iq_0_8_prj |
                                            wakebus_2_prd == iq_0_8_prj |
                                            wakebus_3_prd == iq_0_8_prj |
                                            wakebus_4_prd == iq_0_8_prj |
                                            wakebus_5_prd == iq_0_8_prj | iq_0_8_rjRdy);
       end
      end

      always @ (posedge clock) begin
        if(reset) begin
          iq_0_8_rkRdy <= 1'b0;
        end
        else if(flush) begin
          iq_0_8_rkRdy <= 1'b0;
        end
        else if(iq_enq_valid_0 & free_entry_0[8]) begin
          iq_0_8_rkRdy <= iq_0_rkRdy_enable;
        end
        else if(iq_enq_valid_1 & free_entry_1[8]) begin
          iq_0_8_rkRdy <= iq_1_rkRdy_enable;
        end
        else if(iq_enq_valid_2 & free_entry_2[8]) begin
          iq_0_8_rkRdy <= iq_2_rkRdy_enable;
        end
       else if(select_item_idxOH[8]) begin
        iq_0_8_rkRdy <= 1'b0; 
       end
       else begin
        iq_0_8_rkRdy <= iq_0_8_instexi & (wakebus_0_prd == iq_0_8_prk | 
                                          wakebus_1_prd == iq_0_8_prk |
                                          wakebus_2_prd == iq_0_8_prk |
                                          wakebus_3_prd == iq_0_8_prk |
                                          wakebus_4_prd == iq_0_8_prk |
                                          wakebus_5_prd == iq_0_8_prk | iq_0_8_rkRdy);
       end
    end

    Clusterrecycle  Clusterrecycle_inst (
        .valid_0(iq_0_0_valid),
        .valid_1(iq_0_1_valid),
        .valid_2(iq_0_2_valid),
        .valid_3(iq_0_3_valid),
        .valid_4(iq_0_4_valid),
        .valid_5(iq_0_5_valid),
        .valid_6(iq_0_6_valid),
        .valid_7(iq_0_7_valid),
        .valid_8(iq_0_8_valid),

        .instexi_0(iq_0_0_instexi),
        .instexi_1(iq_0_1_instexi),
        .instexi_2(iq_0_2_instexi),
        .instexi_3(iq_0_3_instexi),
        .instexi_4(iq_0_4_instexi),
        .instexi_5(iq_0_5_instexi),
        .instexi_6(iq_0_6_instexi),
        .instexi_7(iq_0_7_instexi),
        .instexi_8(iq_0_8_instexi),

        .recycle_valid(recycle_valid),
        .recycle_bits(recycle_bits)
      );

      Clusterarbitration_mul  Clusterarbitration_mul_inst (
    .clock(clock),
    .reset(reset),
    .flush(flush),

    .req_0(req_0),
    .req_1(req_1),
    .req_2(req_2),
    .req_3(req_3),
    .req_4(req_4),
    .req_5(req_5),
    .req_6(req_6),
    .req_7(req_7),
    .req_8(req_8),

    .is_div_0(is_div_0),
    .is_div_1(is_div_1),
    .is_div_2(is_div_2),
    .is_div_3(is_div_3),
    .is_div_4(is_div_4),
    .is_div_5(is_div_5),
    .is_div_6(is_div_6),
    .is_div_7(is_div_7),
    .is_div_8(is_div_8),

    .robIdx_offset_0(iq_0_0_robIdx_offset),
    .robIdx_qidx_0(iq_0_0_robIdx_qidx),
    .robIdx_high_0(iq_0_0_robIdx_high),
    .robIdx_offset_1(iq_0_1_robIdx_offset),
    .robIdx_qidx_1(iq_0_1_robIdx_qidx),
    .robIdx_high_1(iq_0_1_robIdx_high),
    .robIdx_offset_2(iq_0_2_robIdx_offset),
    .robIdx_qidx_2(iq_0_2_robIdx_qidx),
    .robIdx_high_2(iq_0_2_robIdx_high),
    .robIdx_offset_3(iq_0_3_robIdx_offset),
    .robIdx_qidx_3(iq_0_3_robIdx_qidx),
    .robIdx_high_3(iq_0_3_robIdx_high),
    .robIdx_offset_4(iq_0_4_robIdx_offset),
    .robIdx_qidx_4(iq_0_4_robIdx_qidx),
    .robIdx_high_4(iq_0_4_robIdx_high),
    .robIdx_offset_5(iq_0_5_robIdx_offset),
    .robIdx_qidx_5(iq_0_5_robIdx_qidx),
    .robIdx_high_5(iq_0_5_robIdx_high),
    .robIdx_offset_6(iq_0_6_robIdx_offset),
    .robIdx_qidx_6(iq_0_6_robIdx_qidx),
    .robIdx_high_6(iq_0_6_robIdx_high),
    .robIdx_offset_7(iq_0_7_robIdx_offset),
    .robIdx_qidx_7(iq_0_7_robIdx_qidx),
    .robIdx_high_7(iq_0_7_robIdx_high),
    .robIdx_offset_8(iq_0_8_robIdx_offset),
    .robIdx_qidx_8(iq_0_8_robIdx_qidx),
    .robIdx_high_8(iq_0_8_robIdx_high),
    
    .div_ready(div_ready),
    .fulln(fulln),
    .select_item_idxOH(select_item_idxOH),
    .grant(grant),
    .grant_div(grant_div)
  );

      Flist_br  Flist_br_inst (
        .clock(clock),
        .reset(reset),
    
        .io_enq_valid(recycle_valid),
        .io_enq_bits(recycle_bits),
    
        .alldeqvalid(enq_ready),
        .io_deq_0_ready(io_enq_0_valid),
        .io_deq_0_bits(free_entry_0),
        .io_deq_1_ready(io_enq_1_valid),
        .io_deq_1_bits(free_entry_1),
        .io_deq_2_ready(io_enq_2_valid),
        .io_deq_2_bits(free_entry_2),
        .flush(flush)
      );

  assign io_deq_0_valid = |grant;
  assign io_deq_0_pc = {32{grant[0]}} & iq_0_0_pc |
                       {32{grant[1]}} & iq_0_1_pc |
                       {32{grant[2]}} & iq_0_2_pc |
                       {32{grant[3]}} & iq_0_3_pc |
                       {32{grant[4]}} & iq_0_4_pc |
                       {32{grant[5]}} & iq_0_5_pc |
                       {32{grant[6]}} & iq_0_6_pc |
                       {32{grant[7]}} & iq_0_7_pc |
                       {32{grant[8]}} & iq_0_8_pc;
  assign io_deq_0_op = {22{grant[0]}} & iq_0_0_op |
                       {22{grant[1]}} & iq_0_1_op |
                       {22{grant[2]}} & iq_0_2_op |
                       {22{grant[3]}} & iq_0_3_op |
                       {22{grant[4]}} & iq_0_4_op |
                       {22{grant[5]}} & iq_0_5_op |
                       {22{grant[6]}} & iq_0_6_op | 
                        {22{grant[7]}} & iq_0_7_op |
                        {22{grant[8]}} & iq_0_8_op;

  assign io_deq_0_imm = {32{grant[0]}} & iq_0_0_imm |
                        {32{grant[1]}} & iq_0_1_imm |
                        {32{grant[2]}} & iq_0_2_imm |
                        {32{grant[3]}} & iq_0_3_imm |
                        {32{grant[4]}} & iq_0_4_imm |
                        {32{grant[5]}} & iq_0_5_imm |
                        {32{grant[6]}} & iq_0_6_imm | 
                        {32{grant[7]}} & iq_0_7_imm |
                        {32{grant[8]}} & iq_0_8_imm;
  assign io_deq_0_prj = {`Preg_FL_Width{grant[0]}} & iq_0_0_prj |
                        {`Preg_FL_Width{grant[1]}} & iq_0_1_prj |
                        {`Preg_FL_Width{grant[2]}} & iq_0_2_prj |
                        {`Preg_FL_Width{grant[3]}} & iq_0_3_prj |
                        {`Preg_FL_Width{grant[4]}} & iq_0_4_prj |
                        {`Preg_FL_Width{grant[5]}} & iq_0_5_prj |
                        {`Preg_FL_Width{grant[6]}} & iq_0_6_prj | 
                        {`Preg_FL_Width{grant[7]}} & iq_0_7_prj |
                        {`Preg_FL_Width{grant[8]}} & iq_0_8_prj;

  assign io_deq_0_prk = {`Preg_FL_Width{grant[0]}} & iq_0_0_prk |
                        {`Preg_FL_Width{grant[1]}} & iq_0_1_prk |
                        {`Preg_FL_Width{grant[2]}} & iq_0_2_prk |
                        {`Preg_FL_Width{grant[3]}} & iq_0_3_prk |
                        {`Preg_FL_Width{grant[4]}} & iq_0_4_prk |
                        {`Preg_FL_Width{grant[5]}} & iq_0_5_prk |
                        {`Preg_FL_Width{grant[6]}} & iq_0_6_prk | 
                        {`Preg_FL_Width{grant[7]}} & iq_0_7_prk |
                        {`Preg_FL_Width{grant[8]}} & iq_0_8_prk;

  assign io_deq_0_prd = {`Preg_FL_Width{grant[0]}} & iq_0_0_prd |
                        {`Preg_FL_Width{grant[1]}} & iq_0_1_prd |
                        {`Preg_FL_Width{grant[2]}} & iq_0_2_prd |
                        {`Preg_FL_Width{grant[3]}} & iq_0_3_prd |
                        {`Preg_FL_Width{grant[4]}} & iq_0_4_prd |
                        {`Preg_FL_Width{grant[5]}} & iq_0_5_prd |
                        {`Preg_FL_Width{grant[6]}} & iq_0_6_prd | 
                        {`Preg_FL_Width{grant[7]}} & iq_0_7_prd |
                        {`Preg_FL_Width{grant[8]}} & iq_0_8_prd;
  assign io_deq_0_rdVld = {grant[0]} & iq_0_0_rdVld |
                          {grant[1]} & iq_0_1_rdVld |
                          {grant[2]} & iq_0_2_rdVld |
                          {grant[3]} & iq_0_3_rdVld |
                          {grant[4]} & iq_0_4_rdVld |
                          {grant[5]} & iq_0_5_rdVld |
                          {grant[6]} & iq_0_6_rdVld | 
                          {grant[7]} & iq_0_7_rdVld |
                          {grant[8]} & iq_0_8_rdVld;
  assign io_deq_0_rjVld = {grant[0]} & iq_0_0_rjVld |
                          {grant[1]} & iq_0_1_rjVld |
                          {grant[2]} & iq_0_2_rjVld |
                          {grant[3]} & iq_0_3_rjVld |
                          {grant[4]} & iq_0_4_rjVld |
                          {grant[5]} & iq_0_5_rjVld |
                          {grant[6]} & iq_0_6_rjVld | 
                          {grant[7]} & iq_0_7_rjVld |
                          {grant[8]} & iq_0_8_rjVld;
  assign io_deq_0_rkVld = {grant[0]} & iq_0_0_rkVld |
                          {grant[1]} & iq_0_1_rkVld |
                          {grant[2]} & iq_0_2_rkVld |
                          {grant[3]} & iq_0_3_rkVld |
                          {grant[4]} & iq_0_4_rkVld |
                          {grant[5]} & iq_0_5_rkVld |
                          {grant[6]} & iq_0_6_rkVld | 
                          {grant[7]} & iq_0_7_rkVld |
                          {grant[8]} & iq_0_8_rkVld;

  assign io_deq_0_robIdx_offset = {14{grant[0]}} & iq_0_0_robIdx_offset |
                                  {14{grant[1]}} & iq_0_1_robIdx_offset |
                                  {14{grant[2]}} & iq_0_2_robIdx_offset |
                                  {14{grant[3]}} & iq_0_3_robIdx_offset |
                                  {14{grant[4]}} & iq_0_4_robIdx_offset |
                                  {14{grant[5]}} & iq_0_5_robIdx_offset |
                                  {14{grant[6]}} & iq_0_6_robIdx_offset | 
                                  {14{grant[7]}} & iq_0_7_robIdx_offset |
                                  {14{grant[8]}} & iq_0_8_robIdx_offset;
  assign io_deq_0_robIdx_qidx = {3{grant[0]}} & iq_0_0_robIdx_qidx |
                                {3{grant[1]}} & iq_0_1_robIdx_qidx |
                                {3{grant[2]}} & iq_0_2_robIdx_qidx |
                                {3{grant[3]}} & iq_0_3_robIdx_qidx |
                                {3{grant[4]}} & iq_0_4_robIdx_qidx |
                                {3{grant[5]}} & iq_0_5_robIdx_qidx |
                                {3{grant[6]}} & iq_0_6_robIdx_qidx | 
                                {3{grant[7]}} & iq_0_7_robIdx_qidx |
                                {3{grant[8]}} & iq_0_8_robIdx_qidx;
  assign io_deq_0_prjlpv = {3{grant[0]}} & iq_0_0_prjlpv |
                                {3{grant[1]}} & iq_0_1_prjlpv |
                                {3{grant[2]}} & iq_0_2_prjlpv |
                                {3{grant[3]}} & iq_0_3_prjlpv |
                                {3{grant[4]}} & iq_0_4_prjlpv |
                                {3{grant[5]}} & iq_0_5_prjlpv |
                                {3{grant[6]}} & iq_0_6_prjlpv | 
                                {3{grant[7]}} & iq_0_7_prjlpv |
                                {3{grant[8]}} & iq_0_8_prjlpv;
  assign io_deq_0_prklpv = {3{grant[0]}} & iq_0_0_prklpv |
                                {3{grant[1]}} & iq_0_1_prklpv |
                                {3{grant[2]}} & iq_0_2_prklpv |
                                {3{grant[3]}} & iq_0_3_prklpv |
                                {3{grant[4]}} & iq_0_4_prklpv |
                                {3{grant[5]}} & iq_0_5_prklpv |
                                {3{grant[6]}} & iq_0_6_prklpv | 
                                {3{grant[7]}} & iq_0_7_prklpv |
                                {3{grant[8]}} & iq_0_8_prklpv;
assign is_div_0 = (iq_0_0_op[3] | iq_0_0_op[4] | iq_0_0_op[5] | iq_0_0_op[6]) & iq_0_0_instexi;
assign is_div_1 = (iq_0_1_op[3] | iq_0_1_op[4] | iq_0_1_op[5] | iq_0_1_op[6]) & iq_0_1_instexi;
assign is_div_2 = (iq_0_2_op[3] | iq_0_2_op[4] | iq_0_2_op[5] | iq_0_2_op[6]) & iq_0_2_instexi;
assign is_div_3 = (iq_0_3_op[3] | iq_0_3_op[4] | iq_0_3_op[5] | iq_0_3_op[6]) & iq_0_3_instexi;
assign is_div_4 = (iq_0_4_op[3] | iq_0_4_op[4] | iq_0_4_op[5] | iq_0_4_op[6]) & iq_0_4_instexi;
assign is_div_5 = (iq_0_5_op[3] | iq_0_5_op[4] | iq_0_5_op[5] | iq_0_5_op[6]) & iq_0_5_instexi;
assign is_div_6 = (iq_0_6_op[3] | iq_0_6_op[4] | iq_0_6_op[5] | iq_0_6_op[6]) & iq_0_6_instexi;
assign is_div_7 = (iq_0_7_op[3] | iq_0_7_op[4] | iq_0_7_op[5] | iq_0_7_op[6]) & iq_0_7_instexi;
assign is_div_8 = (iq_0_8_op[3] | iq_0_8_op[4] | iq_0_8_op[5] | iq_0_8_op[6]) & iq_0_8_instexi;

assign req_0 = ~grant_div & iq_0_0_instexi & (~iq_0_0_rjVld | iq_0_0_rjRdy) & (~iq_0_0_rkVld | iq_0_0_rkRdy) & fulln;
assign req_1 = ~grant_div & iq_0_1_instexi & (~iq_0_1_rjVld | iq_0_1_rjRdy) & (~iq_0_1_rkVld | iq_0_1_rkRdy) & fulln;
assign req_2 = ~grant_div & iq_0_2_instexi & (~iq_0_2_rjVld | iq_0_2_rjRdy) & (~iq_0_2_rkVld | iq_0_2_rkRdy) & fulln;
assign req_3 = ~grant_div & iq_0_3_instexi & (~iq_0_3_rjVld | iq_0_3_rjRdy) & (~iq_0_3_rkVld | iq_0_3_rkRdy) & fulln;
assign req_4 = ~grant_div & iq_0_4_instexi & (~iq_0_4_rjVld | iq_0_4_rjRdy) & (~iq_0_4_rkVld | iq_0_4_rkRdy) & fulln;
assign req_5 = ~grant_div & iq_0_5_instexi & (~iq_0_5_rjVld | iq_0_5_rjRdy) & (~iq_0_5_rkVld | iq_0_5_rkRdy) & fulln;
assign req_6 = ~grant_div & iq_0_6_instexi & (~iq_0_6_rjVld | iq_0_6_rjRdy) & (~iq_0_6_rkVld | iq_0_6_rkRdy) & fulln;
assign req_7 = ~grant_div & iq_0_7_instexi & (~iq_0_7_rjVld | iq_0_7_rjRdy) & (~iq_0_7_rkVld | iq_0_7_rkRdy) & fulln;
assign req_8 = ~grant_div & iq_0_8_instexi & (~iq_0_8_rjVld | iq_0_8_rjRdy) & (~iq_0_8_rkVld | iq_0_8_rkRdy) & fulln;
    
  
  
  
endmodule
