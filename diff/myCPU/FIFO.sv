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
`include "defs.vh"

module FIFO#( 
    parameter DATA_WIDTH = 113,
    parameter DEPTH = 8,
    parameter PREG = 0,
    parameter IQ = 0,
    parameter START_NUM = 0
)(
    input  wire                    clock,
    input  wire                    reset,
    
    // 入队接口
    input  wire                    enq_valid,
    input  wire [DATA_WIDTH-1:0]   enq_bits,
    output wire                    enq_ready,
    
    // 出队接口
    output wire [DATA_WIDTH-1:0]   deq_bits,
    output wire                    deq_valid,
    input  wire                    deq_ready,
    
    // 控制信号
    input  wire                    flush
    );

       // 数据存储
reg [DATA_WIDTH-1:0] q [0:DEPTH-1];
    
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
    reg [DATA_WIDTH-1:0] deq_data;
    integer idx;
    always @(*) begin
        deq_data = {DATA_WIDTH{1'b0}};
        for (idx = 0; idx < DEPTH; idx = idx + 1) begin
            if (hptr[idx]) begin
                deq_data = q[idx];
            end
        end
    end

    assign deq_bits = deq_data;
    always @(posedge clock)   begin
        if(reset) begin
            hptr <= {{`Fetch_Queue_Depth-1{1'b0}}, 1'b1}; // 初始化头指针为第一个位置
            tptr <= {{`Fetch_Queue_Depth-1{1'b0}}, 1'b1}; // 初始化尾指针为第一个位置
        end
        else begin
            hptr <= flush ?(PREG ? tptrNxt : {{`Fetch_Queue_Depth-1{1'b0}}, 1'b1}) : hptrNxt;
            tptr <= flush ? (PREG ? tptrNxt : {{`Fetch_Queue_Depth-1{1'b0}}, 1'b1}) : tptrNxt;
        end
    end

    always @(posedge clock) begin
        if(reset) begin
            fulln <= 1'b1;
        end
        else begin
            if(!PREG && !IQ) begin
                if(flush) begin
                    fulln <= 1'b1; // 清空时非满
                end
                else if(enq_valid) begin
                    fulln <= ~(|(tptrNxt & hptrNxt)); 
                end
                else if(deq_ready) begin
                    fulln <= 1'b1;
                end
            end
        end
    end

    always @(posedge clock) begin
        if(reset) begin
            eptyn <= (PREG || IQ) ? 1'b1 : 1'b0; // 根据PREG和IQ决定初始是否为空
        end
        else begin
            if(flush) begin
                eptyn <= (PREG || IQ) ? 1'b1 : 1'b0; // 清空时根据PREG和IQ决定是否为空
            end
            else if(deq_ready) begin
                eptyn <= ~(|(hptrNxt & tptrNxt)); // 出队后判断是否为空
            end
            else if(enq_valid) begin
                eptyn <= 1'b0; // 入队时非空
            end
          
        end
    end

    integer i;
    always @(posedge clock) begin
        if(reset) begin
            // 初始化队列内容
            for (i = 0; i < DEPTH; i = i + 1) begin
                q[i] <= (!PREG && !IQ) ? {DATA_WIDTH{1'b0}} : START_NUM + i;
            end
        end
        else if(IQ && flush) begin
            for (i = 0; i < DEPTH; i = i + 1) begin
                q[i] <= START_NUM + i;
            end
        end
        else begin
            // 写入逻辑
                 // 写入逻辑
            for (i = 0; i < DEPTH; i = i + 1) begin
                if (tptr[i] && enq_valid && fulln) begin
                    q[i] <= enq_bits;
                end
        end
    end
end
endmodule
