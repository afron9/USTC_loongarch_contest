module FIFO #(
    parameter DATA_WIDTH = 32,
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
    input  wire                    flush,
    input  wire [DEPTH-1:0]        hptr_in    // 仅当PREG=1时有效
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
        reg [DEPTH-1:0] result;
        integer i;
        begin
            result = {ptr[DEPTH-2:0], ptr[DEPTH-1]};
            ShiftAdd1 = result;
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
    
    // 状态更新和数据写入
    integer i;
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            // 初始化指针和状态标志
            hptr <= {{(DEPTH-1){1'b0}}, 1'b1};  // 初始化为1
            tptr <= {{(DEPTH-1){1'b0}}, 1'b1};  // 初始化为1
            fulln <= 1'b1;  // 非满
            eptyn <= (PREG || IQ) ? 1'b1 : 1'b0;  // 根据PREG和IQ决定初始是否为空
            
            // 初始化队列内容
            for (i = 0; i < DEPTH; i = i + 1) begin
                q[i] <= (!PREG && !IQ) ? {DATA_WIDTH{1'b0}} : START_NUM + i;
            end
        end
        else begin
            // 更新指针
            hptr <= flush ? (PREG ? hptr_in : {{(DEPTH-1){1'b0}}, 1'b1}) : hptrNxt;
            tptr <= flush ? (PREG ? tptrNxt : {{(DEPTH-1){1'b0}}, 1'b1}) : tptrNxt;
            
            // 更新fulln标志(非满标志)
            if (!PREG && !IQ) begin
                if (flush)
                    fulln <= 1'b1;
                else if (enq_valid)
                    fulln <= ~(hptrNxt & tptrNxt);  // 位与操作判断是否会满
                else if (deq_ready)
                    fulln <= 1'b1;
            end
            
            // 更新eptyn标志(非空标志)
            if (flush)
                eptyn <= (PREG || IQ) ? 1'b1 : 1'b0;
            else if (deq_ready)
                eptyn <= ~(hptrNxt & tptrNxt);  // 位与操作判断是否会空
            else if (enq_valid)
                eptyn <= 1'b1;
            
            // 写入逻辑
            for (i = 0; i < DEPTH; i = i + 1) begin
                if (tptr[i] && enq_valid && fulln) begin
                    q[i] <= enq_bits;
                end
            end
            
            // IQ特殊处理 - 刷新时重置队列内容
            if (IQ && flush) begin
                for (i = 0; i < DEPTH; i = i + 1) begin
                    q[i] <= START_NUM + i;
                end
            end
        end
    end

endmodule