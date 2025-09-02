`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/13 16:25:17
// Design Name: 
// Module Name: MuldivPipeline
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

module MuldivPipeline(
    input logic clock,
    input logic reset,
    input logic flush,

    // issue signals
    input logic inst_valid,             // connected
    input logic [`Preg_FL_Width-1:0] prj,     // connected
    input logic [`Preg_FL_Width-1:0] prk,   // connected
    input logic [`Preg_FL_Width-1:0] prd,   // connected
    input logic [31:0] pc,
    input logic rdVld,             // connected
    input logic rjVld,       // connected
    input logic rkVld,       // connected  
    input logic [21:0] op,         // connected
    // input logic [31:0] imm,          // connected
    input logic [13:0] robIdx_offset, // connected
    input logic [2:0] robIdx_qidx,  // connected
    input logic [2:0] prjlpv,        // connected
    input logic [2:0] prklpv,        // connected

    // regfile signals
    output logic [`Preg_FL_Width-1:0] rf_prj,  // connected
    output logic [`Preg_FL_Width-1:0] rf_prk,  // connected
    input logic [31:0] rf_prjData,              // connected
    input logic [31:0] rf_prkData,        // connected
    output logic [`Preg_FL_Width-1:0] rf_prd,   // connected
    output logic rf_rdVld,                     // connected
    output logic [31:0] rf_prddata,     // connected

    // commit signals
    output logic [13:0] cmt_rob_widx_offset,  // connected
    output logic [2:0] cmt_rob_widx_qidx, // connected
    output logic cmt_rob_wen,     // connected
    output logic cmt_rob_wdata_complete,    // connected
    output logic cmt_rob_wdata_nxtCmtEn,    // connected
    output logic cmt_pass,

    // forwarding signals
    output logic [`Preg_FL_Width-1:0] fwd_prj,
    output logic [`Preg_FL_Width-1:0] fwd_prk,
    output logic [`Preg_FL_Width-1:0] fwd_prd, // connected
    output logic fwd_prdVld,
    output logic [31:0] fwd_prddata, // connected
    input logic [31:0] fwd_prjdata, // connected
    input logic [31:0] fwd_prkdata, // connected

    output logic [`Preg_FL_Width-1:0] wakebus_4_prd,
    output logic div_ready,

    // queue signals
    output logic fulln

    );
    // readfile stage signals 13
    logic [`Preg_FL_Width-1:0] prj_rf;
    logic [`Preg_FL_Width-1:0] prk_rf;
    logic [`Preg_FL_Width-1:0] prd_rf;
    logic rdVld_rf;
    logic [21:0] op_rf;
    logic [31:0] pc_rf;
    // logic [31:0] imm_rf;
    logic [13:0] robIdx_offset_rf;
    logic [2:0] robIdx_qidx_rf;
    logic [2:0] prjlpv_rf;
    logic [2:0] prklpv_rf;
    logic inst_valid_rf;
    logic prj_rf_vld;
    logic prk_rf_vld;

    // execute stage signals
    logic [`Preg_FL_Width-1:0] prj_ex;
    logic [`Preg_FL_Width-1:0] prk_ex;
    logic [`Preg_FL_Width-1:0] prd_ex;
    logic rdVld_ex;
    logic [21:0] op_ex;
    logic [31:0] pc_ex;
    // logic [31:0] imm_ex;
    logic [13:0] robIdx_offset_ex;
    logic [2:0] robIdx_qidx_ex;
    logic inst_valid_ex;
    logic prj_ex_vld;
    logic prk_ex_vld;
    

    logic [31:0] rf_prjdata_ex;
    logic [31:0] rf_prkdata_ex;
    logic [31:0] src_1;
    logic [31:0] src_2;
    logic [31:0] res;
    logic ready;

    // queue signals
    logic deq_valid;
    logic [31:0] deq_pc;
    logic [`Preg_FL_Width-1:0] deq_prj_ex;
    logic [`Preg_FL_Width-1:0] deq_prk_ex;
    logic [`Preg_FL_Width-1:0] deq_prd_ex;
    logic deq_rdVld_ex;
    logic [21:0] deq_op_ex;
    logic [13:0] deq_robIdx_offset_ex;
    logic [2:0] deq_robIdx_qidx_ex;

    always @ (posedge clock) begin
        if (reset) begin
            prj_rf <= `Preg_FL_Width'b0;
            prk_rf <= `Preg_FL_Width'b0;
            prd_rf <= `Preg_FL_Width'b0;
            rdVld_rf <= 1'b0;
            op_rf <= 22'b0;
            pc_rf <= 32'b0;
            // imm_rf <= 32'b0;
            robIdx_offset_rf <= 14'b0;
            robIdx_qidx_rf <= 3'b0;
            // prjlpv_rf <= 3'b0;
            // prklpv_rf <= 3'b0;
            inst_valid_rf <= 1'b0;

        end 
        else if(flush)  begin
            prj_rf <= `Preg_FL_Width'b0;
            prk_rf <= `Preg_FL_Width'b0;
            prd_rf <= `Preg_FL_Width'b0;
            rdVld_rf <= 1'b0;
            op_rf <= 22'b0;
            pc_rf <= 32'b0;
            // imm_rf <= 32'b0;
            robIdx_offset_rf <= 14'b0;
            robIdx_qidx_rf <= 3'b0;
            // prjlpv_rf <= 3'b0;
            // prklpv_rf <= 3'b0;
            inst_valid_rf <= 1'b0;

        end 
        else if(fulln) begin
            prj_rf <= prj;
            prk_rf <= prk;
            prd_rf <= prd;
            rdVld_rf <= rdVld;
            op_rf <= op;
            pc_rf <= pc;
            // imm_rf <= imm;
            robIdx_offset_rf <= robIdx_offset;
            robIdx_qidx_rf <= robIdx_qidx;
            // prjlpv_rf <= {prjlpv[1:0],1'b0}; 
            // prklpv_rf <= {prklpv[1:0],1'b0};
            inst_valid_rf <= inst_valid;

        end
    end

    always @ (posedge clock)    begin
        if(reset | flush)   begin
            prjlpv_rf <= 3'b0;
            prklpv_rf <= 3'b0;
        end
        else begin
           prjlpv_rf <= {prjlpv[1:0],1'b0}; 
        prklpv_rf <= {prklpv[1:0],1'b0};
        end
    end

    assign rf_prj = prj_rf;
    assign rf_prk = prk_rf;
    assign prj_rf_vld = ~(|prjlpv_rf);
    assign prk_rf_vld = ~(|prklpv_rf);
    

    always @ (posedge clock) begin
        if (reset) begin
            prj_ex <= `Preg_FL_Width'b0;
            prk_ex <= `Preg_FL_Width'b0;
            prd_ex <= `Preg_FL_Width'b0;
            rdVld_ex <= 1'b0;
            op_ex <= 22'b0;
            // imm_ex <= 32'b0;
            robIdx_offset_ex <= 14'b0;
            robIdx_qidx_ex <= 3'b0;
            inst_valid_ex <= 1'b0;
            pc_ex <= 32'b0;
            prj_ex_vld <= 1'b0;
            prk_ex_vld <= 1'b0;
            rf_prjdata_ex <= 32'b0;
            rf_prkdata_ex <= 32'b0;
        end 
        else if(flush) begin
            prj_ex <= `Preg_FL_Width'b0;
            prk_ex <= `Preg_FL_Width'b0;
            prd_ex <= `Preg_FL_Width'b0;
            rdVld_ex <= 1'b0;
            op_ex <= 22'b0;
            pc_ex <= 32'b0;
            // imm_ex <= 32'b0;
            robIdx_offset_ex <= 14'b0;
            robIdx_qidx_ex <= 3'b0;
            inst_valid_ex <= 1'b0;
            prj_ex_vld <= 1'b0;
            prk_ex_vld <= 1'b0;
            rf_prjdata_ex <= 32'b0;
            rf_prkdata_ex <= 32'b0;
        end 
        else if(fulln) begin
            prj_ex <= prj_rf;
            prk_ex <= prk_rf;
            prd_ex <= prd_rf;
            rdVld_ex <= rdVld_rf;
            op_ex <= op_rf;
            pc_ex <= pc_rf;
            // imm_ex <= imm_rf; 
            robIdx_offset_ex <= robIdx_offset_rf; 
            robIdx_qidx_ex <= robIdx_qidx_rf; 
            inst_valid_ex <= inst_valid_rf; 
            prj_ex_vld <= prj_rf_vld;
            prk_ex_vld <= prk_rf_vld;
            rf_prjdata_ex <= {32{prj_rf_vld}} & rf_prjData | {32{~prj_rf_vld}} & fwd_prjdata;
            rf_prkdata_ex <= {32{prk_rf_vld}} & rf_prkData | {32{~prk_rf_vld}} & fwd_prkdata;
        end
    end

    assign fwd_prj = prj_rf;
    assign fwd_prk = prk_rf;

    assign src_1 = rf_prjdata_ex;
    assign src_2 = rf_prkdata_ex;

    assign rf_prd = deq_prd_ex;
    assign rf_rdVld = deq_valid & deq_rdVld_ex & ready & ~deq_op_ex[17];
    assign rf_prddata = res;

    assign cmt_rob_widx_offset = deq_robIdx_offset_ex;
    assign cmt_rob_widx_qidx = deq_robIdx_qidx_ex;
    assign cmt_rob_wen = deq_valid & ready;
    assign cmt_rob_wdata_complete = deq_valid & ready & ~deq_op_ex[17] & ~deq_op_ex[12];
    assign cmt_rob_wdata_nxtCmtEn = deq_valid & ready & ~deq_op_ex[17] & ~deq_op_ex[12];
    assign cmt_pass = deq_valid & ready & (deq_op_ex[17] | deq_op_ex[12]);

    assign fwd_prd = deq_prd_ex;
    assign fwd_prdVld = deq_rdVld_ex & deq_valid & ready & ~deq_op_ex[17];
    assign fwd_prddata = res;

    assign wakebus_4_prd = {`Preg_FL_Width{ deq_valid & deq_rdVld_ex & ready}} & deq_prd_ex;

    mul_div_top  mul_div_top_inst (
        .clk(clock),
        .rst(reset),
        .src1(src_1),
        .src2(src_2),
        .op(op_ex[13:0]),
        .result(res),
        .ready(ready),
        .flush(flush),
        .div_ready(div_ready)
      );

      fifo_mul_div  fifo_mul_div_inst (
        // general signals
        .clock(clock),
        .reset(reset),


        // enqueue signals
        .enq_valid(inst_valid_ex),
        .enq_ready(fulln),
        .enq_pc(pc_ex),
        .enq_prj_ex(prj_ex),
        .enq_prk_ex(prk_ex),
        .enq_prd_ex(prd_ex),
        .enq_rdVld_ex(rdVld_ex),
        .enq_op_ex(op_ex),
        .enq_robIdx_offset_ex(robIdx_offset_ex),
        .enq_robIdx_qidx_ex(robIdx_qidx_ex),


        .deq_valid(deq_valid),
        .deq_ready(ready),
        .deq_pc(deq_pc),
        .deq_prj_ex(deq_prj_ex),
        .deq_prk_ex(deq_prk_ex),
        .deq_prd_ex(deq_prd_ex),
        .deq_rdVld_ex(deq_rdVld_ex),
        .deq_op_ex(deq_op_ex),
        .deq_robIdx_offset_ex(deq_robIdx_offset_ex),
        .deq_robIdx_qidx_ex(deq_robIdx_qidx_ex),
        .flush(flush)
      );


endmodule
