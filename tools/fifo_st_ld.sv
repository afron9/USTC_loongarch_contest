`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/03 20:19:19
// Design Name: 
// Module Name: FIFO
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
//`include "def.vh"
`define Preg_FL_Width 7

module FIFO#( 
    parameter DEPTH = 8
)(
    input  logic                      clock,
    input  logic                      reset,
    
    // 入队接口
    input  logic                      enq_valid,
    output logic                      enq_ready,
    input  logic [`Preg_FL_Width-1:0] enq_wb_prd,
    input  logic                      enq_wb_prdVld,
    input  logic [31:0]               enq_pc_wb,
    input  logic [13:0]               enq_cmt_robIdx_offset_wb,
    input  logic [2:0]                enq_cmt_robIdx_qidx_wb,
    input  logic [21:0]               enq_cmt_op_wb,

    // 出队接口
    output logic                      deq_valid,
    input  logic                      deq_ready,
    output logic [`Preg_FL_Width-1:0] deq_wb_prd,
    output logic                      deq_wb_prdVld,
    output logic [31:0]               deq_pc_wb,
    output logic [13:0]               deq_cmt_robIdx_offset_wb,
    output logic [2:0]                deq_cmt_robIdx_qidx_wb,
    output logic [21:0]               deq_cmt_op_wb,

    // 控制信号
    input  logic                      flush
    );

       // 数据存储
    logic [`Preg_FL_Width-1:0] wb_prd               [0:DEPTH-1];
    logic                      wb_prdVld            [0:DEPTH-1];
    logic [31:0]               pc_wb                [0:DEPTH-1];
    logic [13:0]               cmt_robIdx_offset_wb [0:DEPTH-1];
    logic [2:0]                cmt_robIdx_qidx_wb   [0:DEPTH-1];
    logic [21:0]               cmt_op_wb            [0:DEPTH-1];

    // 状态标志
    reg fulln;  // 非满标志
    reg eptyn;  // 非空标志
    
    // 指针
    reg [DEPTH-1:0] hptr;  // 头指针(one-hot编码)
    reg [DEPTH-1:0] tptr;  // 尾指针(one-hot编码)
    
    // 指针的下一个状态
    wire [DEPTH-1:0] hptrNxt;
    wire [DEPTH-1:0] tptrNxt;
    
    // ShiftAdd1函数实现 - 循环移位one-hot编码
    function [DEPTH-1:0] ShiftAdd1;
        input [DEPTH-1:0] ptr;
        begin
            ShiftAdd1 =  {ptr[DEPTH-2:0], ptr[DEPTH-1]};
        end
    endfunction
    
    // 指针更新逻辑
    assign hptrNxt = (deq_ready && eptyn) ? ShiftAdd1(hptr) : hptr;
    assign tptrNxt = (enq_valid && fulln) ? ShiftAdd1(tptr) : tptr;
    
    // 输出赋值
    assign enq_ready = fulln;
    assign deq_valid = eptyn;

    // 读取逻辑 - 多路选择器实现Mux1H
    integer idx;
    always @(*) begin
      for (idx = 0; idx < DEPTH; idx = idx + 1) begin
        if (hptr[idx]) begin
          deq_wb_prd = wb_prd[idx];
          deq_wb_prdVld = wb_prdVld[idx];
          deq_pc_wb = pc_wb[idx];
          deq_cmt_robIdx_offset_wb = cmt_robIdx_offset_wb[idx];
          deq_cmt_robIdx_qidx_wb = cmt_robIdx_qidx_wb[idx];
          deq_cmt_op_wb = cmt_op_wb[idx];
        end
      end
    end

    always @(posedge clock)   begin
        if(reset | flush) begin
            hptr <= {{DEPTH-1{1'b0}}, 1'b1}; // 初始化头指针为第一个位置
            tptr <= {{DEPTH-1{1'b0}}, 1'b1}; // 初始化尾指针为第一个位置
            for (idx = 0; idx < DEPTH; idx = idx + 1) begin
              wb_prd[idx] <= {`Preg_FL_Width{1'b0}};
              wb_prdVld[idx] <= 1'b0;
              pc_wb[idx] <= 32'b0;
              cmt_robIdx_offset_wb[idx] <= 14'b0;
              cmt_robIdx_qidx_wb[idx] <= 3'b0;
              cmt_op_wb[idx] <= 22'b0;
            end
        end
        else begin
            hptr <= hptrNxt;
            tptr <= tptrNxt;
            if (enq_valid && fulln) begin
                // 入队操作
                for (idx = 0; idx < DEPTH; idx = idx + 1) begin
                    if (tptr[idx]) begin
                        wb_prd[idx] <= enq_wb_prd;
                        wb_prdVld[idx] <= enq_wb_prdVld;
                        pc_wb[idx] <= enq_pc_wb;
                        cmt_robIdx_offset_wb[idx] <= enq_cmt_robIdx_offset_wb;
                        cmt_robIdx_qidx_wb[idx] <= enq_cmt_robIdx_qidx_wb;
                        cmt_op_wb[idx] <= enq_cmt_op_wb;
                    end
                end
            end
        end
    end

    always @(posedge clock) begin
        if(reset | flush) begin
            fulln <= 1'b1;
        end
        else begin
          if(enq_valid) begin
              fulln <= ~(|(tptrNxt & hptrNxt)); 
          end
          else if(deq_ready) begin
              fulln <= 1'b1;
          end
        end
    end

    always @(posedge clock) begin
        if(reset | flush) begin
            eptyn <= 1'b0; // 初始化为空
        end
        else begin
          if(deq_ready) begin
            eptyn <= ~(|(hptrNxt & tptrNxt)); // 出队后判断是否为空
          end
          else if(enq_valid) begin
            eptyn <= 1'b0; // 入队时非空
          end
        end
      end
endmodule
