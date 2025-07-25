`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/13 10:47:44
// Design Name: 
// Module Name: Clusterarbitration_mul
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

module Clusterarbitration_mul(
    input logic clock,
    input logic reset,
    input logic flush,

    input logic req_0,
    input logic req_1,
    input logic req_2,
    input logic req_3,
    input logic req_4,
    input logic req_5,
    input logic req_6,
    input logic req_7,
    input logic req_8,
    input logic is_div_0,
    input logic is_div_1,
    input logic is_div_2,
    input logic is_div_3,
    input logic is_div_4,
    input logic is_div_5,
    input logic is_div_6,
    input logic is_div_7,
    input logic is_div_8,
    input logic [13:0] robIdx_offset_0,
    input logic [2:0] robIdx_qidx_0,
    input logic robIdx_high_0,
    input logic [13:0] robIdx_offset_1,
    input logic [2:0] robIdx_qidx_1,
    input logic robIdx_high_1,
    input logic [13:0] robIdx_offset_2,
    input logic [2:0] robIdx_qidx_2,
    input logic robIdx_high_2,
    input logic [13:0] robIdx_offset_3,
    input logic [2:0] robIdx_qidx_3,
    input logic robIdx_high_3,
    input logic [13:0] robIdx_offset_4,
    input logic [2:0] robIdx_qidx_4,
    input logic robIdx_high_4,
    input logic [13:0] robIdx_offset_5,
    input logic [2:0] robIdx_qidx_5,
    input logic robIdx_high_5,
    input logic [13:0] robIdx_offset_6,
    input logic [2:0] robIdx_qidx_6,
    input logic robIdx_high_6,
    input logic [13:0] robIdx_offset_7,
    input logic [2:0] robIdx_qidx_7,
    input logic robIdx_high_7,
    input logic [13:0] robIdx_offset_8,
    input logic [2:0] robIdx_qidx_8,
    input logic robIdx_high_8,
    input logic div_ready,
    input logic fulln,

    output logic [8:0] select_item_idxOH,
    output logic [8:0] grant,
    output logic grant_div

    );

    logic grant_isdiv_next;

    logic temp_7_8;
    logic temp_0_1;
    logic temp_2_3;
    logic temp_4_5;
    logic temp_6_7_8;
    logic temp_0_1_2_3;
    logic temp_4_5_6_7_8;
    logic vld_7_8;
    logic vld_0_1;
    logic vld_2_3;
    logic vld_4_5;
    logic vld_6_7_8;
    logic vld_0_1_2_3;
    logic vld_4_5_6_7_8;
    logic [8:0] select_7_8;
    logic [8:0] select_0_1;
    logic [8:0] select_2_3;
    logic [8:0] select_4_5;
    logic [8:0] select_6_7_8;
    logic [8:0] select_0_1_2_3;
    logic [8:0] select_4_5_6_7_8;
    logic [17:0] age_7_8;
    logic [17:0] age_0_1;
    logic [17:0] age_2_3;
    logic [17:0] age_4_5;
    logic [17:0] age_6_7_8;
    logic [17:0] age_0_1_2_3;
    logic [17:0] age_4_5_6_7_8;

    assign temp_7_8 = req_7 & (~req_8 | robIdx_high_8 ^ robIdx_high_7
                              ^ {robIdx_offset_7, robIdx_qidx_7} < {robIdx_offset_8, robIdx_qidx_8});

    assign select_7_8 = temp_7_8 ? {1'h0, req_7, 7'h0} : {req_8, 8'h0};
    assign vld_7_8 = temp_7_8 ? req_7 : req_8;

    assign age_7_8 = temp_7_8
        ? {robIdx_high_7, robIdx_offset_7, robIdx_qidx_7}
        : {robIdx_high_8, robIdx_offset_8, robIdx_qidx_8};

    assign temp_0_1 = req_0 & (~req_1 | robIdx_high_1 ^ robIdx_high_0
                              ^ {robIdx_offset_0, robIdx_qidx_0} < {robIdx_offset_1, robIdx_qidx_1});

    assign select_0_1 = temp_0_1 ? {8'h0, req_0} : {7'h0, req_1, 1'h0};
    assign vld_0_1 = temp_0_1 ? req_0 : req_1;
    assign age_0_1 = temp_0_1
        ? {robIdx_high_0, robIdx_offset_0, robIdx_qidx_0}
        : {robIdx_high_1, robIdx_offset_1, robIdx_qidx_1};
 
    assign temp_2_3 = req_2 & (~req_3 | robIdx_high_2 ^ robIdx_high_3
                              ^ {robIdx_offset_2, robIdx_qidx_2} < {robIdx_offset_3, robIdx_qidx_3});
    assign vld_2_3 = temp_2_3 ? req_2 : req_3;
    assign select_2_3 = temp_2_3 ? {6'h0, req_2, 2'h0} : {5'h0, req_3, 3'h0};
    assign age_2_3 = temp_2_3
        ? {robIdx_high_2, robIdx_offset_2, robIdx_qidx_2}
        : {robIdx_high_3, robIdx_offset_3, robIdx_qidx_3};

    assign temp_4_5 = req_4 & (~req_5 | robIdx_high_5 ^ robIdx_high_4
                              ^ {robIdx_offset_4, robIdx_qidx_4} < {robIdx_offset_5, robIdx_qidx_5});
    assign vld_4_5 = temp_4_5 ? req_4 : req_5;
    assign select_4_5 = temp_4_5 ? {4'h0, req_4, 4'h0} : {3'h0, req_5, 5'h0};
    assign age_4_5 = temp_4_5 
        ? {robIdx_high_4, robIdx_offset_4, robIdx_qidx_4}
        : {robIdx_high_5, robIdx_offset_5, robIdx_qidx_5};
        
    assign temp_6_7_8 = req_6 & (~vld_7_8 | robIdx_high_6 ^ age_7_8[17]
                              ^ {robIdx_offset_6, robIdx_qidx_6} < age_7_8[16:0]);
    assign vld_6_7_8 = temp_6_7_8 ? req_6 : vld_7_8;
    assign select_6_7_8 = temp_6_7_8 ? {2'h0, req_6, 6'h0} : select_7_8;
    assign age_6_7_8 = temp_6_7_8
        ? {robIdx_high_6, robIdx_offset_6, robIdx_qidx_6}
        : age_7_8;

    assign temp_0_1_2_3 = vld_0_1 & (~vld_2_3 | age_0_1[17] ^ age_2_3[17]
                              ^ age_0_1[16:0] < age_2_3[16:0]);
    assign vld_0_1_2_3 = temp_0_1_2_3 ? vld_0_1 : vld_2_3;
    assign select_0_1_2_3 = temp_0_1_2_3 ? select_0_1 : select_2_3;
    assign age_0_1_2_3 = temp_0_1_2_3
        ? age_0_1
        : age_2_3;

    assign temp_4_5_6_7_8 = vld_4_5 & (~vld_6_7_8 | age_4_5[17] ^ age_6_7_8[17]
                              ^ age_4_5[16:0] < age_6_7_8[16:0]);
    assign vld_4_5_6_7_8 = temp_4_5_6_7_8 ? vld_4_5 : vld_6_7_8;
    assign select_4_5_6_7_8 = temp_4_5_6_7_8 ? select_4_5 : select_6_7_8;
    assign age_4_5_6_7_8 = temp_4_5_6_7_8
        ? age_4_5
        : age_6_7_8;

    assign select_item_idxOH = vld_0_1_2_3
        & (~vld_4_5_6_7_8 | age_0_1_2_3[17] ^ age_4_5_6_7_8[17]
           ^ age_0_1_2_3[16:0] < age_4_5_6_7_8[16:0])
        ? select_0_1_2_3
        : select_4_5_6_7_8;


    assign grant_isdiv_next = (select_item_idxOH[0] & is_div_0) |
                        (select_item_idxOH[1] & is_div_1) |
                        (select_item_idxOH[2] & is_div_2) |
                        (select_item_idxOH[3] & is_div_3) |
                        (select_item_idxOH[4] & is_div_4) |
                        (select_item_idxOH[5] & is_div_5) |
                        (select_item_idxOH[6] & is_div_6) |
                        (select_item_idxOH[7] & is_div_7) |
                        (select_item_idxOH[8] & is_div_8);

    


    always @(posedge clock) begin
        if (reset || flush) begin
            grant <= 9'h0;
        end else if(fulln) begin
            grant <= select_item_idxOH;
        end
    end

    always @(posedge clock) begin
        if (reset || flush) begin
            grant_div <= 1'b0;
        end
        else if(div_ready) begin
            grant_div <= 1'b0;
        end
        else if(fulln) begin
            grant_div <= grant_isdiv_next | grant_div;
        end
    end
endmodule
