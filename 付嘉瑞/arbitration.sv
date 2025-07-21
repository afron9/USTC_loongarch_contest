`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/11 16:54:14
// Design Name: 
// Module Name: arbitration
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

module arbitration(
    input logic clock,
    input logic reset,
    input logic flush,
    input logic req_0,
    input logic req_1,
    input logic req_2,
    input logic req_3,
    input logic req_4,
    input logic rdVld_0,
    input logic rdVld_1,
    input logic rdVld_2,
    input logic rdVld_3,
    input logic rdVld_4,
    input logic [13:0] rob_idx_offset_0,
    input logic [13:0] rob_idx_offset_1,
    input logic [13:0] rob_idx_offset_2,
    input logic [13:0] rob_idx_offset_3,
    input logic [13:0] rob_idx_offset_4,
    input logic [2:0] rob_idx_qidx_0,
    input logic [2:0] rob_idx_qidx_1,
    input logic [2:0] rob_idx_qidx_2,
    input logic [2:0] rob_idx_qidx_3,
    input logic [2:0] rob_idx_qidx_4,
    input logic rob_idx_high_0,
    input logic rob_idx_high_1,
    input logic rob_idx_high_2,
    input logic rob_idx_high_3,
    input logic rob_idx_high_4,
    input logic [`Preg_FL_Width-1:0] prd_0,
    input logic [`Preg_FL_Width-1:0] prd_1,
    input logic [`Preg_FL_Width-1:0] prd_2,
    input logic [`Preg_FL_Width-1:0] prd_3,
    input logic [`Preg_FL_Width-1:0] prd_4,
    output logic [`Preg_FL_Width-1:0] wakeup_prd,
    output logic [2:0] wakeup_lpv,
    output logic [4:0] select_item_idxOH,
    output logic [4:0] grant
    );

    logic temp_3_4;
    logic temp_0_1;
    logic temp_2_3_4;
    logic vld_3_4;
    logic vld_0_1;
    logic vld_2_3_4;
    logic [4:0] select_3_4;
    logic [4:0] select_0_1;
    logic [4:0] select_2_3_4;
    logic [17:0] age_3_4;
    logic [17:0] age_0_1;
    logic [17:0] age_2_3_4;


    assign temp_3_4 = req_3 & (~req_4 | rob_idx_high_4 ^ rob_idx_high_3
                              ^ {rob_idx_offset_4, rob_idx_qidx_4} < {rob_idx_offset_3, rob_idx_qidx_3});
    assign vld_3_4 = temp_3_4 ? req_3 : req_4;

    assign select_3_4 = temp_3_4 ? {1'h0, req_3, 3'h0} : {req_4, 4'h0};

    assign age_3_4 = temp_3_4
        ? {rob_idx_high_3, rob_idx_offset_3, rob_idx_qidx_3}
        : {rob_idx_high_4, rob_idx_offset_4, rob_idx_qidx_4};

    assign temp_0_1 = req_0 & (~req_1 | rob_idx_high_1 ^ rob_idx_high_0
                              ^ {rob_idx_offset_1, rob_idx_qidx_1} < {rob_idx_offset_0, rob_idx_qidx_0});
    assign vld_0_1 = temp_0_1 ? req_0 : req_1;
    assign select_0_1 = temp_0_1 ? {4'h0, req_0} : {3'h0, req_1, 1'h0};
    assign age_0_1 = temp_0_1
        ? {rob_idx_high_0, rob_idx_offset_0, rob_idx_qidx_0}
        : {rob_idx_high_1, rob_idx_offset_1, rob_idx_qidx_1};

    assign temp_2_3_4 = req_2 & (~vld_3_4 | rob_idx_high_2 ^ age_3_4[17]
                              ^ {rob_idx_offset_2, rob_idx_qidx_2} < age_3_4[16:0]);
    assign vld_2_3_4 = temp_2_3_4 ? req_2 : vld_3_4;
    assign select_2_3_4 = temp_2_3_4 ? {2'h0, req_2, 2'h0}: select_3_4;

    assign age_2_3_4 = temp_2_3_4
        ? {rob_idx_high_2, rob_idx_offset_2, rob_idx_qidx_2}
        : age_3_4;

    assign select_item_idxOH = vld_0_1 & (~vld_2_3_4 | age_0_1[17] ^ age_2_3_4[17]
       ^ age_0_1[16:0] < age_2_3_4[16:0])
      ? select_0_1
      : select_2_3_4;

    assign wakeup_prd = {`Preg_FL_Width{select_item_idxOH[0] & rdVld_0}} & prd_0
                             | {`Preg_FL_Width{select_item_idxOH[1] & rdVld_1}} & prd_1
                             | {`Preg_FL_Width{select_item_idxOH[2] & rdVld_2}} & prd_2
                             | {`Preg_FL_Width{select_item_idxOH[3] & rdVld_3}} & prd_3
                             | {`Preg_FL_Width{select_item_idxOH[4] & rdVld_4}} & prd_4;

    assign wakeup_lpv = {2'h0, |select_item_idxOH};

    always @ (posedge clock) begin
        if(reset)   begin
            grant <= 5'h0;
        end else if(flush) begin
            grant <= 5'h0;
        end else begin
            grant <= select_item_idxOH;
        end
    end

endmodule
