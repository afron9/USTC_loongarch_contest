`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/16 00:07:29
// Design Name: 
// Module Name: LSPipeline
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

module LSPipeline(
    input logic clock,
    input logic reset,
    input logic flush,

    // 14 inputs
    input logic inst_valid,
    input logic [`Preg_FL_Width-1:0] io_prj,
    input logic [`Preg_FL_Width-1:0] io_prk,
    input logic [`Preg_FL_Width-1:0] io_prd,
    input logic io_rdVld,
    input logic [21:0] io_op,
    input logic [`FUNC_WIDTH-1:0] io_func,
    input logic [31:0] io_imm,
    input logic [13:0] io_robIdx_offset,
    input logic [3:0] io_robIdx_qidx,
    input logic [2:0] io_prjlpv,
    input logic [2:0] io_prklpv,
    input logic islatest,
    input logic [8:0] io_id,

    output logic [`Preg_FL_Width-1:0] io_rf_rd_prj,
    output logic [`Preg_FL_Width-1:0] io_rf_rd_prk,
    input logic [31:0] io_rf_rd_prjData,
    input logic [31:0] io_rf_rd_prkData,
    output logic [`Preg_FL_Width-1:0] io_rf_wr_prd,
    output logic io_rf_wr_prdVld,
    output logic [31:0] io_rf_wr_prdData,

    output logic [13:0] io_cmt_robIdx_offset,
    output logic [2:0] io_cmt_robIdx_qidx,
    output logic io_cmt_wen,
    output logic io_cmt_wdata_complete,
    output logic io_cmt_wdata_nxtCmtEn,

    output logic [`Preg_FL_Width-1:0] fwd_prd,
    output logic [`Preg_FL_Width-1:0] fwd_prj,
    output logic [`Preg_FL_Width-1:0] fwd_prk,
    input logic [31:0] fwd_prjData,
    input logic [31:0] fwd_prkData,
    output logic [31:0] fwd_prdData,
    output logic fwd_wen,

    output logic [`Preg_FL_Width-1:0] wakebus_5_prd,
    output logic [2:0] wakebus_5_lpv,

    output logic rply_valid,
    output logic rply,
    output logic [8:0] rply_id,

    input logic stfulln,
    input logic rdata_valid,
    input logic st_finish,
    input logic [31:0] mem_rdata,
    input logic [`EXCEPT_WIDTH-1:0] mem_except,
    input logic miss,
    output logic [31:0] vaddr,
    output logic mem_valid,
    output logic [31:0] mem_wdata,
    output logic [21:0] mem_op,
    output logic [2:0] mem_func,
    output logic [13:0] mem_robIdx_offset,
    output logic [3:0] mem_robIdx_qidx

    );  

    // 16 = 14 + 2
    logic rf_inst_valid;
    logic [`Preg_FL_Width-1:0] rf_prj;
    logic [`Preg_FL_Width-1:0] rf_prk;
    logic [`Preg_FL_Width-1:0] rf_prd;
    logic rf_prjVld;
    logic rf_prkVld;
    logic rf_prdVld;
    logic [21:0] rf_op;
    logic [`FUNC_WIDTH-1:0] rf_func;
    logic [31:0] rf_imm;
    logic [13:0] rf_robIdx_offset;
    logic [2:0] rf_robIdx_qidx;
    logic [2:0] rf_prjlpv;
    logic [2:0] rf_prklpv;
    logic rf_islatest;
    logic [8:0] rf_id;

    always @ (posedge clock)    begin
        if(reset) begin
            rf_inst_valid <= 1'b0;
            rf_prj <= `Preg_FL_Width'b0;
            rf_prk <= `Preg_FL_Width'b0;
            rf_prd <= `Preg_FL_Width'b0;
            rf_prdVld <= 1'b0;
            rf_op <= 22'b0;
            rf_func <= `FUNC_WIDTH'b0;
            rf_imm <= 32'b0;
            rf_robIdx_offset <= 14'b0;
            rf_robIdx_qidx <= 3'b0;
            rf_prjlpv <= 3'b0;
            rf_prklpv <= 3'b0;
            rf_islatest <= 1'b0;
            rf_id <= 9'b0;
        end
        else if(flush)  begin
            rf_inst_valid <= 1'b0;
            rf_prj <= `Preg_FL_Width'b0;
            rf_prk <= `Preg_FL_Width'b0;
            rf_prd <= `Preg_FL_Width'b0;
            rf_prdVld <= 1'b0;
            rf_op <= 22'b0;
            rf_func <= `FUNC_WIDTH'b0;
            rf_imm <= 32'b0;
            rf_robIdx_offset <= 14'b0;
            rf_robIdx_qidx <= 3'b0;
            rf_prjlpv <= 3'b0;
            rf_prklpv <= 3'b0;
            rf_islatest <= 1'b0;
            rf_id <= 9'b0;
        end
        
    end
endmodule
