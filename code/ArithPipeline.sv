`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/11 22:03:00
// Design Name: 
// Module Name: ArithPipeline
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
module ArithPipeline(
    input logic clock,
    input logic reset,
    input logic flush,


//  input instruction
    input logic inst_valid,
    input logic [31:0] pc,
    input logic [`Preg_FL_Width-1:0] prj,
    input logic [`Preg_FL_Width-1:0] prk,
    input logic [`Preg_FL_Width-1:0] prd,
    input logic rdVld,
    input logic [21:0] op,
    input logic [31:0] imm,
    input logic [`FUNC_WIDTH-1:0] func,
    input logic [13:0] robIdx_offset,
    input logic [2:0] robIdx_qidx,
    input logic [2:0] prjlpv,
    input logic [2:0] prklpv,

// reg file signals
    output logic [`Preg_FL_Width-1:0] rf_prj,
    output logic [`Preg_FL_Width-1:0] rf_prk,
    input  logic [31:0] rf_prjdata,
    input logic [31:0] rf_prkdata,
    output logic [`Preg_FL_Width-1:0] rf_prd,
    output logic rf_rdVld,
    output logic [31:0] rf_prddata,

    output logic [13:0] cpucfg_addr, // connected
    input logic [31:0] cpucfg_data, // connected

// commit signals
    output logic [13:0] cmt_robIdx_offset,
    output logic [2:0] cmt_robIdx_qidx,
    output logic cmt_wen,
    output logic cmt_wdata_complete,
    output logic cmt_wdata_nxtCmtEn,

// forwarding signals
    output logic [`Preg_FL_Width-1:0] fwd_prd,      //connected
    output logic fwd_prdVld,
    output logic [31:0] fwd_prddata,
    output logic [`Preg_FL_Width-1:0] fwd_prj,      //connected
    output logic [`Preg_FL_Width-1:0] fwd_prk,      //connected
    input logic [31:0] fwd_prjdata,     //connected
    input logic [31:0] fwd_prkdata      //connected
);

    logic [`Preg_FL_Width-1:0] prj_rf;
    logic [`Preg_FL_Width-1:0] prk_rf;
    logic [`Preg_FL_Width-1:0] prd_rf;
    logic rdVld_rf;
    logic [21:0] op_rf;
    logic [31:0] imm_rf;
    logic [13:0] robIdx_offset_rf;
    logic [2:0] robIdx_qidx_rf;
    logic [2:0] prjlpv_rf;
    logic [2:0] prklpv_rf;
    logic [31:0] pc_rf;
    logic [`FUNC_WIDTH-1:0] func_rf;
    logic inst_valid_rf;
    logic prj_rf_vld;
    logic prk_rf_vld;

    logic [`Preg_FL_Width-1:0] prj_ex;
    logic [`Preg_FL_Width-1:0] prk_ex;
    logic [`Preg_FL_Width-1:0] prd_ex;
    logic rdVld_ex;
    logic [21:0] op_ex;
    logic [31:0] imm_ex;
    logic [13:0] robIdx_offset_ex;
    logic [2:0] robIdx_qidx_ex;
    // logic [2:0] prjlpv_ex;
    // logic [2:0] prklpv_ex;
    logic [31:0] pc_ex;
    logic [`FUNC_WIDTH-1:0] func_ex;
    logic inst_valid_ex;
    logic [31:0] rf_prjdata_ex;
    logic [31:0] rf_prkdata_ex;
    logic prj_ex_vld;
    logic prk_ex_vld;
    logic [31:0] src_1;
    logic [31:0] src_2;
    logic [31:0] res;

    assign rf_prd = prd_ex;
    assign rf_rdVld = rdVld_ex & inst_valid_ex;
    assign rf_prddata = res;

    assign prj_rf_vld = ~(|prjlpv_rf);
    assign prk_rf_vld = ~(|prklpv_rf);
    assign rf_prj = prj_rf;
    assign rf_prk = prk_rf;
    assign fwd_prj = prj_ex;
    assign fwd_prk = prk_ex;
    assign fwd_prd = prd_ex;
    assign fwd_prdVld = rdVld_ex & inst_valid_ex;
    assign fwd_prddata = res;


    assign cmt_robIdx_offset = robIdx_offset_ex;
    assign cmt_robIdx_qidx = robIdx_qidx_ex;
    assign cmt_wen = inst_valid_ex;
    assign cmt_wdata_complete = 1'b1;
    assign cmt_wdata_nxtCmtEn = ~op_ex[12];

    assign src_1 = {32{func_ex[3]}} & pc_ex | {32{prj_ex_vld & ~func_ex[3]}} & rf_prjdata_ex | {32{~prj_ex_vld & ~func_ex[3]} } & fwd_prjdata;
    assign src_2 = {32{op_ex[14] & prk_ex_vld}} & rf_prkdata_ex | {32{op_ex[14] & ~prk_ex_vld}} & fwd_prkdata | {32{op_ex[15]}} & imm_ex;

    always @ (posedge clock)    begin
        if(reset) begin
            prj_rf <= `Preg_FL_Width'b0;
            prk_rf <= `Preg_FL_Width'b0;
            prd_rf <= `Preg_FL_Width'b0;
            rdVld_rf <= 1'b0;
            op_rf <= 22'b0;
            imm_rf <= 32'b0;
            robIdx_offset_rf <= 14'b0;
            robIdx_qidx_rf <= 3'b0;
            prjlpv_rf <= 3'b0;
            prklpv_rf <= 3'b0;
            inst_valid_rf <= 1'b0;
            pc_rf <= 32'b0;
            func_rf <= `FUNC_WIDTH'b0;
        end else if(flush) begin
            prj_rf <= `Preg_FL_Width'b0;
            prk_rf <= `Preg_FL_Width'b0;
            prd_rf <= `Preg_FL_Width'b0;
            rdVld_rf <= 1'b0;
            op_rf <= 22'b0;
            imm_rf <= 32'b0;
            robIdx_offset_rf <= 14'b0;
            robIdx_qidx_rf <= 3'b0;
            prjlpv_rf <= 3'b0;
            prklpv_rf <= 3'b0;
            inst_valid_rf <= 1'b0;
            pc_rf <= 32'b0;
            func_rf <= `FUNC_WIDTH'b0;
        end 
        else begin
            prj_rf <= prj;
            prk_rf <= prk;
            prd_rf <= prd;
            rdVld_rf <= rdVld;
            op_rf <= op;
            imm_rf <= imm;
            robIdx_offset_rf <= robIdx_offset;
            robIdx_qidx_rf <= robIdx_qidx;
            prjlpv_rf <= {prjlpv[1:0],1'b0}; 
            prklpv_rf <= {prklpv[1:0],1'b0};
            inst_valid_rf <= inst_valid;
            pc_rf <= pc;
            func_rf <= func;

        end
    end

    always @ (posedge clock) begin
        if(reset) begin
            prj_ex <= `Preg_FL_Width'b0;
            prk_ex <= `Preg_FL_Width'b0;
            prd_ex <= `Preg_FL_Width'b0;
            rdVld_ex <= 1'b0;
            op_ex <= 22'b0;
            imm_ex <= 32'b0;
            robIdx_offset_ex <= 14'b0;
            robIdx_qidx_ex <= 3'b0;
            // prjlpv_ex <= 3'b0;
            // prklpv_ex <= 3'b0;
            inst_valid_ex <= 1'b0;
            pc_ex <= 32'b0;
            func_ex <= `FUNC_WIDTH'b0;
            rf_prjdata_ex <= 32'b0;
            rf_prkdata_ex <= 32'b0;
            prj_ex_vld <= 1'b0;
            prk_ex_vld <= 1'b0;
        end else if(flush) begin
            prj_ex <= `Preg_FL_Width'b0;
            prk_ex <= `Preg_FL_Width'b0;
            prd_ex <= `Preg_FL_Width'b0;
            rdVld_ex <= 1'b0;
            op_ex <= 22'b0;
            imm_ex <= 32'b0;
            robIdx_offset_ex <= 14'b0;
            robIdx_qidx_ex <= 3'b0;
            // prjlpv_ex <= 3'b0;
            // prklpv_ex <= 3'b0;
            inst_valid_ex <= 1'b0;
            pc_ex <= 32'b0;
            func_ex <= `FUNC_WIDTH'b0;
            rf_prjdata_ex <= 32'b0;
            rf_prkdata_ex <= 32'b0;
            prj_ex_vld <= 1'b0;
            prk_ex_vld <= 1'b0;
        end else begin
            prj_ex <= prj_rf;
            prk_ex <= prk_rf;
            prd_ex <= prd_rf;
            rdVld_ex <= rdVld_rf;
            op_ex <= op_rf;
            imm_ex <= imm_rf;
            robIdx_offset_ex <= robIdx_offset_rf;
            robIdx_qidx_ex <= robIdx_qidx_rf;
            // prjlpv_ex <= {prjlpv_rf[1:0],1'b0};
            // prklpv_ex <= {prklpv_rf[1:0],1'b0};
            inst_valid_ex <= inst_valid_rf;
            pc_ex <= pc_rf;
            func_ex <= func_rf;
            rf_prjdata_ex <= rf_prjdata;
            rf_prkdata_ex <= rf_prkdata;
            prj_ex_vld <= prj_rf_vld;
            prk_ex_vld <= prk_rf_vld;
        end
    end

    alu  alu_inst (
    .src1(src_1),
    .src2(src_2),
    .op(op_ex[13:0]),
    .cpucfg_addr(cpucfg_addr),
    .cpucfg_data(cpucfg_data),
    .res(res)
  );

endmodule
