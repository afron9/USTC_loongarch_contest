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
    input logic inst_valid,     //connected
    input logic [31:0] io_pc,    //connected
    input logic [`Preg_FL_Width-1:0] io_prj,    //connected
    input logic [`Preg_FL_Width-1:0] io_prk,    //connected
    input logic [`Preg_FL_Width-1:0] io_prd,    //connected
    input logic io_rdVld,   //connected
    input logic [21:0] io_op,    //connected
    input logic [`FUNC_WIDTH-1:0] io_func,    //connected
    input logic [31:0] io_imm,    //connected
    input logic [13:0] io_robIdx_offset,    //connected
    input logic [2:0] io_robIdx_qidx,    //connected
    input logic [2:0] io_prjlpv,    //connected
    input logic [2:0] io_prklpv,    //connected
    input logic islatest,    //connected
    input logic [8:0] io_id,    //connected

    output logic [`Preg_FL_Width-1:0] io_rf_rd_prj, //connected
    output logic [`Preg_FL_Width-1:0] io_rf_rd_prk, //connected
    input logic [31:0] io_rf_rd_prjData,    //connected
    input logic [31:0] io_rf_rd_prkData,    //connected
    output logic [`Preg_FL_Width-1:0] io_rf_wr_prd, 
    output logic io_rf_wr_prdVld, 
    output logic [31:0] io_rf_wr_prdData,

    output logic [13:0] io_cmt_robIdx_offset,   //connected
    output logic [2:0] io_cmt_robIdx_qidx,      //connected
    output logic [`EXCEPT_WIDTH-1:0] io_cmt_except, //connected
    output logic io_cmt_wen,    //connected
    output logic io_cmt_wdata_complete, //connected
    output logic io_cmt_wdata_nxtCmtEn, //connected
    output logic io_cmt_pass,

    output logic [`Preg_FL_Width-1:0] fwd_prd,  //connected
    output logic [`Preg_FL_Width-1:0] fwd_prj,  //connected
    output logic [`Preg_FL_Width-1:0] fwd_prk,  //connected
    input logic [31:0] fwd_prjData,     //connected
    input logic [31:0] fwd_prkData,     //connected
    output logic [31:0] fwd_prdData,    //connected
    output logic fwd_wen,    //connected

    output logic [`Preg_FL_Width-1:0] wakebus_5_prd,    //connected 

    output logic rply_valid_iq,     //connected
    output logic rply_iq,     //connected
    output logic [8:0] rply_id,     //connected

    // input logic stfulln,    //connected
    input logic rdata_valid,    //connected
    input logic st_finish,  //connected
    input logic rply,   //connected
    input logic [31:0] mem_rdata,   //connected
    input logic [`EXCEPT_WIDTH-1:0] mem_except, //connected
    input logic miss,   //connected
    output logic [31:0] vaddr,  //connected    output logic mem_valid,
    output logic mem_valid,     //connected     //connected
    output logic [31:0] mem_wdata,  //connected
    output logic [21:0] mem_op,     //connected
    output logic [`FUNC_WIDTH-1:0] mem_func,    //connected
    output logic [13:0] mem_robIdx_offset, //connected
    output logic [2:0] mem_robIdx_qidx,  //connected
    output logic mem_islatest,  //connected
    output logic fulln,  //connected
    output logic [31:0] cmt_badv_5  //connected  物理地址
    // output logic cmt_badv_wen,  //connected
     
    // input logic badv_enable
    `ifdef DIFFTEST_EN
    ,
    input logic [31:0] badv_in, //connected    
    //TODO: 需要添加paddr出LSPipeline端口，output physical
    output logic [31:0] cmt_vaddr
    `endif
    );  


    // readfile signals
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
    logic [31:0] rf_pc;

    // calculate the vaddr 16
    logic cal_inst_valid;
    logic [`Preg_FL_Width-1:0] cal_prj;
    logic [`Preg_FL_Width-1:0] cal_prk;
    logic [`Preg_FL_Width-1:0] cal_prd;
    logic cal_prjVld;
    logic cal_prkVld;
    logic cal_prdVld;
    logic [21:0] cal_op;
    logic [`FUNC_WIDTH-1:0] cal_func;
    logic [31:0] cal_imm;
    logic [13:0] cal_robIdx_offset;
    logic [2:0] cal_robIdx_qidx;
    logic cal_islatest;
    logic [8:0] cal_id;
    logic [31:0] cal_prjData;
    logic [31:0] cal_prkData;
    logic [31:0] cal_pc;

    logic [31:0] src1;
    logic [31:0] src2;
    logic [31:0] res;
  
    logic deq_valid;
    logic deq_ready;


    // writeback signals 10
    logic [`Preg_FL_Width-1:0] wb_prd;
    logic wb_prdVld;
    logic [31:0] wb_prdData;
    logic inst_valid_wb;
    logic [31:0] pc_wb;
    logic [13:0] cmt_robIdx_offset_wb;
    logic [2:0] cmt_robIdx_qidx_wb;
    logic [21:0] cmt_op_wb;
    logic [`EXCEPT_WIDTH-1:0] cmt_except_wb;
    logic rply_wb;
    logic [8:0] rply_id_wb;

    logic [`Preg_FL_Width-1:0] deq_wb_prd;
    logic deq_wb_prdVld;
    logic [31:0] deq_pc_wb;
    logic [13:0] deq_cmt_robIdx_offset_wb;
    logic [2:0] deq_cmt_robIdx_qidx_wb;
    logic [21:0] deq_cmt_op_wb;
    logic [8:0] deq_cmt_iqidx;  // added for iqidx
    // logic badv_enable_wb;
    logic [31:0] deq_cmt_vaddr;
    // logic [31:0] cal_vaddr;
    // assign cal_vaddr = 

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
            // rf_prjlpv <= 3'b0;
            // rf_prklpv <= 3'b0;
            rf_islatest <= 1'b0;
            rf_id <= 9'b0;
            rf_pc <= 32'b0;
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
            // rf_prjlpv <= 3'b0;
            // rf_prklpv <= 3'b0;
            rf_islatest <= 1'b0;
            rf_id <= 9'b0;
            rf_pc <= 32'b0;
        end
        else if( ~miss & fulln) begin
            rf_inst_valid <= inst_valid;
            rf_prj <= io_prj;
            rf_prk <= io_prk;
            rf_prd <= io_prd;
            rf_prdVld <= io_rdVld;
            rf_op <= io_op;
            rf_func <= io_func;
            rf_imm <= io_imm;
            rf_robIdx_offset <= io_robIdx_offset;
            rf_robIdx_qidx <= io_robIdx_qidx;
            // rf_prjlpv <= {io_prjlpv[1:0], 1'h0};
            // rf_prklpv <= {io_prklpv[1:0], 1'h0};
            rf_islatest <= islatest;
            rf_id <= io_id;
            rf_pc <= io_pc;
        end       
    end

    always @ (posedge clock)    begin
        if(reset | flush)   begin
            rf_prjlpv <= 3'b0;
            rf_prklpv <= 3'b0;
        end
        else begin
            rf_prjlpv <= {io_prjlpv[1:0], 1'h0};
            rf_prklpv <= {io_prklpv[1:0], 1'h0};
        end
    end

    assign rf_prjVld = ~(| rf_prjlpv);
    assign rf_prkVld = ~(| rf_prklpv);

    assign io_rf_rd_prj = rf_prj;
    assign io_rf_rd_prk = rf_prk;

    always @ (posedge clock)    begin
        if(reset)   begin
            cal_prj <= `Preg_FL_Width'b0;
            cal_prk <= `Preg_FL_Width'b0;
            cal_prd <= `Preg_FL_Width'b0;
            cal_prjVld <= 1'b0;
            cal_prkVld <= 1'b0;
            cal_prdVld <= 1'b0;
            cal_op <= 22'b0;
            cal_func <= `FUNC_WIDTH'b0;
            cal_imm <= 32'b0;
            cal_robIdx_offset <= 14'b0;
            cal_robIdx_qidx <= 3'b0;
            cal_islatest <= 1'b0;
            cal_id <= 9'b0;
            cal_prjData <= 32'b0;
            cal_prkData <= 32'b0;
            cal_pc <= 32'b0;
        end
        else if(flush)  begin
            cal_prj <= `Preg_FL_Width'b0;
            cal_prk <= `Preg_FL_Width'b0;
            cal_prd <= `Preg_FL_Width'b0;
            cal_prjVld <= 1'b0;
            cal_prkVld <= 1'b0;
            cal_prdVld <= 1'b0;
            cal_op <= 22'b0;
            cal_func <= `FUNC_WIDTH'b0;
            cal_imm <= 32'b0;
            cal_robIdx_offset <= 14'b0;
            cal_robIdx_qidx <= 3'b0;
            cal_islatest <= 1'b0;
            cal_id <= 9'b0;
            cal_prjData <= 32'b0;
            cal_prkData <= 32'b0;
            cal_pc <= 32'b0;
        end
        else if(  ~miss & rf_inst_valid & fulln) begin
            cal_prj <= rf_prj;
            cal_prk <= rf_prk;
            cal_prd <= rf_prd;
            cal_prjVld <= rf_prjVld;
            cal_prkVld <= rf_prkVld;
            cal_prdVld <= rf_prdVld;
            cal_op <= rf_op;
            cal_func <= rf_func;
            cal_imm <= rf_imm;
            cal_robIdx_offset <= rf_robIdx_offset;
            cal_robIdx_qidx <= rf_robIdx_qidx;
            cal_islatest <= rf_islatest; 
            cal_id <= rf_id; 
            cal_prjData <= {32{rf_prjVld}} & io_rf_rd_prjData |
                           {32{~rf_prjVld}} & fwd_prjData;
            cal_prkData <= {32{rf_prkVld}} & io_rf_rd_prkData |
                            {32{~rf_prkVld}} & fwd_prkData;
            cal_pc <= rf_pc;
        end  
      
    end

    

    always @ (posedge clock)    begin
        if(reset) begin
            cal_inst_valid <= 1'b0;
        end
        else if(flush) begin
            cal_inst_valid <= 1'b0;
        end
        else if(fulln & ~miss) begin
            cal_inst_valid <= rf_inst_valid;
        end
    end


    assign fwd_prj = rf_prj;
    assign fwd_prk = rf_prk;

    assign src1 = cal_prjData;

    assign src2 = cal_imm;
    assign vaddr = res;
    assign mem_valid = cal_inst_valid & fulln & ~miss;
    assign mem_wdata = cal_prkData;

    assign mem_op = cal_op;
    assign mem_func = cal_func;
    assign mem_robIdx_offset = cal_robIdx_offset;
    assign mem_robIdx_qidx = cal_robIdx_qidx;
    assign mem_islatest = cal_islatest;
    assign deq_ready = st_finish | rdata_valid;



    always @ (posedge clock)    begin
        if(reset) begin
            wb_prd <= `Preg_FL_Width'b0;
            wb_prdVld <= 1'b0;
            wb_prdData <= 32'b0;
            inst_valid_wb <= 1'b0;
            cmt_robIdx_offset_wb <= 14'b0;
            cmt_robIdx_qidx_wb <= 3'b0;
            cmt_op_wb <= 22'b0;
            cmt_except_wb <= `EXCEPT_WIDTH'b0;
            rply_wb <= 1'b0;
            rply_id_wb <= 9'b0;
            pc_wb <= 32'b0;
            // badv_enable_wb <= 1'b0;
            cmt_badv_5 <= 32'b0;
            // TODO: 3. vaddr
            `ifdef DIFFTEST_EN
            cmt_vaddr <= 32'b0;
            `endif
        end
        else if(flush) begin
            wb_prd <= `Preg_FL_Width'b0;
            wb_prdVld <= 1'b0;
            wb_prdData <= 32'b0;
            inst_valid_wb <= 1'b0;
            cmt_robIdx_offset_wb <= 14'b0;
            cmt_robIdx_qidx_wb <= 3'b0;
            cmt_op_wb <= 22'b0;
            cmt_except_wb <= `EXCEPT_WIDTH'b0;
            rply_wb <= 1'b0;
            rply_id_wb <= 9'b0;
            pc_wb <= 32'b0;
            // badv_enable_wb <= 1'b0;
            cmt_badv_5 <= 32'b0;
            // TODO: 3. vaddr
            `ifdef DIFFTEST_EN
            cmt_vaddr <= 32'b0;
            `endif
        end
        else if(st_finish | rdata_valid) begin
            wb_prd <= deq_wb_prd;
            wb_prdVld <= deq_wb_prdVld;
            wb_prdData <= mem_rdata; // connected
            inst_valid_wb <= 1'b1 ; 
            cmt_robIdx_offset_wb <= deq_cmt_robIdx_offset_wb; 
            cmt_robIdx_qidx_wb <= deq_cmt_robIdx_qidx_wb; 
            cmt_op_wb <= deq_cmt_op_wb; 
            cmt_except_wb <= mem_except; 
            rply_wb <= rply; 
            rply_id_wb <= deq_cmt_iqidx; 
            pc_wb <= deq_pc_wb;
            // badv_enable_wb <= badv_enable;
            cmt_badv_5 <= deq_cmt_vaddr; // connected
            // TODO:3. vaddr
            `ifdef DIFFTEST_EN
            cmt_vaddr <= badv_in;
            `endif
        end
        else begin
            inst_valid_wb <= 1'b0;
        end
    end

   

    
    // 重放信号
    assign rply_valid_iq = inst_valid_wb ;
    assign rply_iq = rply_wb;
    assign rply_id = rply_id_wb;

    // 前递写信号
    assign wakebus_5_prd = wb_prd & {`Preg_FL_Width{inst_valid_wb & wb_prdVld & ~rply_wb}};
    assign fwd_prd = wb_prd;
    assign fwd_wen = inst_valid_wb & wb_prdVld & ~rply_wb;
    assign fwd_prdData = wb_prdData;

    // 提交端口信号
    assign io_cmt_robIdx_offset = cmt_robIdx_offset_wb;
    assign io_cmt_robIdx_qidx = cmt_robIdx_qidx_wb;
    assign io_cmt_except = cmt_except_wb;
    assign io_cmt_wen = inst_valid_wb & ~rply_wb;   //rob写使能
    assign io_cmt_wdata_complete = inst_valid_wb & ~cmt_op_wb[17] & ~rply_wb;
    assign io_cmt_wdata_nxtCmtEn = inst_valid_wb & ~cmt_op_wb[20] & ~cmt_op_wb[17] & ~rply_wb;
    assign io_cmt_pass = inst_valid_wb & ~rply_wb & cmt_op_wb[17];
    
    // 寄存器堆写信号
    assign io_rf_wr_prd = wb_prd;
    assign io_rf_wr_prdVld = wb_prdVld & ~rply_wb & inst_valid_wb; 
    assign io_rf_wr_prdData = wb_prdData;
    
    // badv信号
    // assign cmt_badv_wen = inst_valid_wb & ~rply_wb & badv_enable_wb;

    BLevelPAdder  agu (
    .io_src1(src1),
    .io_src2(src2),
    .io_cin(1'b0),
    .io_res(res),
    .io_cout(/* unused */ )
  );

 
  fifo_st_ld  fifo_st_ld_inst (
    .clock(clock),
    .reset(reset),
    .enq_valid(mem_valid),
    .enq_ready(fulln),
    .enq_wb_prd(cal_prd),
    .enq_wb_prdVld(cal_prdVld),
    .enq_pc_wb(cal_pc),
    .enq_cmt_robIdx_offset_wb(cal_robIdx_offset),
    .enq_cmt_robIdx_qidx_wb(cal_robIdx_qidx),
    .enq_cmt_op_wb(cal_op),
    .enq_cmt_iqidx(cal_id),
    .deq_valid(deq_valid),
    .deq_ready(deq_ready),
    .deq_wb_prd(deq_wb_prd),
    .deq_wb_prdVld(deq_wb_prdVld),
    .deq_pc_wb(deq_pc_wb),
    .deq_cmt_robIdx_offset_wb(deq_cmt_robIdx_offset_wb),
    .deq_cmt_robIdx_qidx_wb(deq_cmt_robIdx_qidx_wb),
    .deq_cmt_op_wb(deq_cmt_op_wb),
    .deq_cmt_iqidx(deq_cmt_iqidx),
    .flush(flush)   //TODO:1. 需要添加vaddr，进队加出队
    ,
    .enq_vaddr(vaddr),
    .deq_vaddr(deq_cmt_vaddr)
  );

    
endmodule
