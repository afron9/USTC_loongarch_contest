`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/15 18:01:15
// Design Name: 
// Module Name: ras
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


module ras(
    input clk,
    input rst,
    input gs_jumpEnPre_0,
    input gs_jumpEnPre_1,
    input gs_jumpEnPre_2,
    input gs_jumpEnPre_3,
    input [1:0] btb_predType_0,
    input [1:0] btb_predType_1,
    input [1:0] btb_predType_2,
    input [1:0] btb_predType_3,
    output [31:0] btb_returnOffset,
    input [31:0]pc_0,
    input [31:0]pc_1,
    input [31:0]pc_2,
    input [31:0]pc_3,
    input [1:0] pd_predType,
    input [31:0] pd_pc,
    output [31:0]pd_returnOffset,
    input pd_flush,
    input [1:0] cmt_predType,
    input [31:0] cmt_pc,
    input cmt_flush,

    input fte_fcStall,
    input fte_pdStall

    );

    reg [29:0] ras_0;
    reg [29:0] ras_1;
    reg [29:0] ras_2;
    reg [29:0] ras_3;
    reg [29:0] ras_4;
    reg [29:0] ras_5;
    reg [29:0] ras_6;
    reg [29:0] ras_7;
    reg [29:0] rasPd_0;
    reg [29:0] rasPd_1;
    reg [29:0] rasPd_2;
    reg [29:0] rasPd_3;
    reg [29:0] rasPd_4;
    reg [29:0] rasPd_5;
    reg [29:0] rasPd_6;
    reg [29:0] rasPd_7;
    reg [29:0] rasCmt_0;
    reg [29:0] rasCmt_1;
    reg [29:0] rasCmt_2;
    reg [29:0] rasCmt_3;
    reg [29:0] rasCmt_4;
    reg [29:0] rasCmt_5;
    reg [29:0] rasCmt_6;
    reg [29:0] rasCmt_7;

    reg [7:0] ptr;
    reg [7:0] ptrPd;
    reg [7:0] ptrCmt;

    reg [31:0] pd_returnOffset_reg;

    wire [1:0] predType = {2{gs_jumpEnPre_0}}& btb_predType_0 |
                          {2{gs_jumpEnPre_1}}& btb_predType_1 |
                          {2{gs_jumpEnPre_2}}& btb_predType_2 |
                          {2{gs_jumpEnPre_3}}& btb_predType_3;

    wire [29:0] pc = {30{gs_jumpEnPre_0}}&pc_0[31:2] |
                     {30{gs_jumpEnPre_1}}&pc_1[31:2] |
                     {30{gs_jumpEnPre_2}}&pc_2[31:2] |
                     {30{gs_jumpEnPre_3}}&pc_3[31:2];

    wire Call = predType == 2'b10;
    wire CallPd = pd_predType == 2'b10;
    wire RetPd = pd_predType == 2'b11;

    wire CallPd_0 = ~fte_pdStall & CallPd & ptrPd[0];
    wire CallPd_1 = ~fte_pdStall & CallPd & ptrPd[1];
    wire CallPd_2 = ~fte_pdStall & CallPd & ptrPd[2];
    wire CallPd_3 = ~fte_pdStall & CallPd & ptrPd[3];
    wire CallPd_4 = ~fte_pdStall & CallPd & ptrPd[4];
    wire CallPd_5 = ~fte_pdStall & CallPd & ptrPd[5];
    wire CallPd_6 = ~fte_pdStall & CallPd & ptrPd[6];
    wire CallPd_7 = ~fte_pdStall & CallPd & ptrPd[7];

    wire [7:0] ptrPd_push = {ptrPd[6:0], ptrPd[7]};
    wire [7:0] ptrPd_pop = {ptrPd[0], ptrPd[7:1]};

    wire [7:0] ptrDr_next = CallPd ? ptrPd_push : 
                            RetPd ? ptrPd_pop : 
                            ptrPd;

    wire CallCmt = cmt_predType == 2'b10;
    wire RetCmt = cmt_predType == 2'b11;

    wire [7:0] ptrCmt_push = {ptrCmt[6:0], ptrCmt[7]};
    wire [7:0] ptrCmt_pop = {ptrCmt[0], ptrCmt[7:1]};

    wire CallCmt_0 = CallCmt & ptrCmt[0];
    wire CallCmt_1 = CallCmt & ptrCmt[1];
    wire CallCmt_2 = CallCmt & ptrCmt[2];
    wire CallCmt_3 = CallCmt & ptrCmt[3];
    wire CallCmt_4 = CallCmt & ptrCmt[4];
    wire CallCmt_5 = CallCmt & ptrCmt[5];
    wire CallCmt_6 = CallCmt & ptrCmt[6];
    wire CallCmt_7 = CallCmt & ptrCmt[7];

    wire [29:0] rasCmtNext_0 = CallCmt_0 ? cmt_pc[31:2] : rasCmt_0;
    wire [29:0] rasCmtNext_1 = CallCmt_1 ? cmt_pc[31:2] : rasCmt_1;
    wire [29:0] rasCmtNext_2 = CallCmt_2 ? cmt_pc[31:2] : rasCmt_2;
    wire [29:0] rasCmtNext_3 = CallCmt_3 ? cmt_pc[31:2] : rasCmt_3;
    wire [29:0] rasCmtNext_4 = CallCmt_4 ? cmt_pc[31:2] : rasCmt_4;
    wire [29:0] rasCmtNext_5 = CallCmt_5 ? cmt_pc[31:2] : rasCmt_5;
    wire [29:0] rasCmtNext_6 = CallCmt_6 ? cmt_pc[31:2] : rasCmt_6;
    wire [29:0] rasCmtNext_7 = CallCmt_7 ? cmt_pc[31:2] : rasCmt_7;

    wire [7:0] ptrCmt_next = CallCmt ? ptrCmt_push : 
                             RetCmt ? ptrCmt_pop : 
                             ptrCmt;
    
    always @(posedge clk ) begin
        if(rst) begin
            ras_0 <= 30'b0;
            ras_1 <= 30'b0;
            ras_2 <= 30'b0;
            ras_3 <= 30'b0;
            ras_4 <= 30'b0;
            ras_5 <= 30'b0;
            ras_6 <= 30'b0;
            ras_7 <= 30'b0;
            ptr <= 8'b1;
            rasPd_0 <= 30'b0;
            rasPd_1 <= 30'b0;
            rasPd_2 <= 30'b0;
            rasPd_3 <= 30'b0;
            rasPd_4 <= 30'b0;
            rasPd_5 <= 30'b0;
            rasPd_6 <= 30'b0;
            rasPd_7 <= 30'b0;
            ptrPd <= 8'b1;
            rasCmt_0 <= 30'b0;
            rasCmt_1 <= 30'b0;
            rasCmt_2 <= 30'b0;
            rasCmt_3 <= 30'b0;
            rasCmt_4 <= 30'b0;
            rasCmt_5 <= 30'b0;
            rasCmt_6 <= 30'b0;
            rasCmt_7 <= 30'b0;
            ptrCmt <= 8'b1;
            pd_returnOffset_reg <= 32'b0;
        end
        else begin
            if(cmt_flush) begin
                ras_0 <= rasCmtNext_0;
                ras_1 <= rasCmtNext_1;
                ras_2 <= rasCmtNext_2;
                ras_3 <= rasCmtNext_3;
                ras_4 <= rasCmtNext_4;
                ras_5 <= rasCmtNext_5;
                ras_6 <= rasCmtNext_6;
                ras_7 <= rasCmtNext_7;
                ptr <= ptrCmt_next;

                rasPd_0 <= rasCmtNext_0;
                rasPd_1 <= rasCmtNext_1;
                rasPd_2 <= rasCmtNext_2;
                rasPd_3 <= rasCmtNext_3;
                rasPd_4 <= rasCmtNext_4;
                rasPd_5 <= rasCmtNext_5;
                rasPd_6 <= rasCmtNext_6;
                rasPd_7 <= rasCmtNext_7;
                ptrPd <= ptrCmt_next;
            end
            else begin
                if(pd_flush) begin
                    ras_0 <= CallPd_0 ? pd_pc[31:2] : rasPd_0;
                    ras_1 <= CallPd_1 ? pd_pc[31:2] : rasPd_1;
                    ras_2 <= CallPd_2 ? pd_pc[31:2] : rasPd_2;
                    ras_3 <= CallPd_3 ? pd_pc[31:2] : rasPd_3;
                    ras_4 <= CallPd_4 ? pd_pc[31:2] : rasPd_4;
                    ras_5 <= CallPd_5 ? pd_pc[31:2] : rasPd_5;
                    ras_6 <= CallPd_6 ? pd_pc[31:2] : rasPd_6;
                    ras_7 <= CallPd_7 ? pd_pc[31:2] : rasPd_7;
                    ptr <= fte_pdStall ? ptrPd : ptrDr_next;
                end
                else begin
                    if(~fte_fcStall & Call & ptr[0])
                        ras_0 <= pc+30'b1;
                    if(~fte_fcStall & Call & ptr[1])
                        ras_1 <= pc+30'b1;
                    if(~fte_fcStall & Call & ptr[2])
                        ras_2 <= pc+30'b1;
                    if(~fte_fcStall & Call & ptr[3])
                        ras_3 <= pc+30'b1;
                    if(~fte_fcStall & Call & ptr[4])
                        ras_4 <= pc+30'b1;
                    if(~fte_fcStall & Call & ptr[5])
                        ras_5 <= pc+30'b1;
                    if(~fte_fcStall & Call & ptr[6])
                        ras_6 <= pc+30'b1;
                    if(~fte_fcStall & Call & ptr[7])
                        ras_7 <= pc+30'b1;
                    if(fte_fcStall)begin
                    end
                    else if(Call)
                        ptr <= {ptr[6:0], ptr[7]};
                    else if(&predType)
                        ptr <= {ptr[0], ptr[7:1]};
                    else
                        ptr <= ptr;
                end
                if(CallPd_0)
                    rasPd_0 <= pd_pc[31:2] + 30'h1;
                if(CallPd_1)
                    rasPd_1 <= pd_pc[31:2] + 30'h1;
                if(CallPd_2)
                    rasPd_2 <= pd_pc[31:2] + 30'h1;
                if(CallPd_3)
                    rasPd_3 <= pd_pc[31:2] + 30'h1;
                if(CallPd_4)
                    rasPd_4 <= pd_pc[31:2] + 30'h1;
                if(CallPd_5)
                    rasPd_5 <= pd_pc[31:2] + 30'h1;
                if(CallPd_6)    
                    rasPd_6 <= pd_pc[31:2] + 30'h1;
                if(CallPd_7)
                    rasPd_7 <= pd_pc[31:2] + 30'h1;
                if(fte_pdStall)begin
                end
                else if(CallPd)
                    ptrPd <= ptrPd_push;
                else if(RetPd)
                    ptrPd <= ptrPd_pop;
                else
                    ptrPd <= ptrPd;
            end
            if(CallCmt_0)
                rasCmt_0 <= cmt_pc[31:2] + 30'h1;
            if(CallCmt_1)
                rasCmt_1 <= cmt_pc[31:2] + 30'h1;
            if(CallCmt_2)
                rasCmt_2 <= cmt_pc[31:2] + 30'h1;
            if(CallCmt_3)
                rasCmt_3 <= cmt_pc[31:2] + 30'h1;
            if(CallCmt_4)
                rasCmt_4 <= cmt_pc[31:2] + 30'h1;
            if(CallCmt_5)
                rasCmt_5 <= cmt_pc[31:2] + 30'h1;
            if(CallCmt_6)
                rasCmt_6 <= cmt_pc[31:2] + 30'h1;
            if(CallCmt_7)
                rasCmt_7 <= cmt_pc[31:2] + 30'h1;
            if(CallCmt)
                ptrCmt <= ptrCmt_push;
            else if(RetCmt)
                ptrCmt <= ptrCmt_pop;
            else
                ptrCmt <= ptrCmt;
            pd_returnOffset_reg <= {{30{ptrPd[0]}}& rasPd_7, 2'b00} |
                                   {{30{ptrPd[1]}}& rasPd_0, 2'b00} |
                                   {{30{ptrPd[2]}}& rasPd_1, 2'b00} |
                                   {{30{ptrPd[3]}}& rasPd_2, 2'b00} |
                                   {{30{ptrPd[4]}}& rasPd_3, 2'b00} |
                                   {{30{ptrPd[5]}}& rasPd_4, 2'b00} |
                                   {{30{ptrPd[6]}}& rasPd_5, 2'b00} |
                                   {{30{ptrPd[7]}}& rasPd_6, 2'b00};
        end
    end

    assign btb_returnOffset = {{30{ptr[0]}}& ras_7, 2'b00} |
                               {{30{ptr[1]}}& ras_0, 2'b00} |
                               {{30{ptr[2]}}& ras_1, 2'b00} |
                               {{30{ptr[3]}}& ras_2, 2'b00} |
                               {{30{ptr[4]}}& ras_3, 2'b00} |
                               {{30{ptr[5]}}& ras_4, 2'b00} |
                               {{30{ptr[6]}}& ras_5, 2'b00} |
                               {{30{ptr[7]}}& ras_6, 2'b00};

    assign pd_returnOffset = pd_returnOffset_reg;

endmodule
