`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/16 16:49:05
// Design Name: 
// Module Name: IndexFIFO_2_1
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


module IndexFIFO_2_1(
    input clk,
    input rst,
    input enq_wen,
    output enq_ready,
    input enq_valid,
    input  [4:0] enq_rd,
    input  [31:0] enq_wdata,
    input  [31:0] enq_pc,
    input  [21:0] enq_op,
    input  [4:0] enq_func,
    input  [31:0] enq_inst,

    input deq_ready,
    output deq_valid,
    output [4:0] deq_rd,
    output [31:0] deq_wdata,
    output [31:0] deq_pc,
    output [21:0] deq_op,
    output [4:0] deq_func,
    output [31:0] deq_inst,
    output deq_wen
    );

    reg [4:0]rd[0:255];
    reg [31:0]wdata[0:255];
    reg [31:0]pc[0:255];
    reg [21:0]op[0:255];
    reg [4:0]func[0:255];
    reg [31:0]inst[0:255];
    reg [255:0] wen;
    reg [255:0] hptr;
    reg [255:0] tptr;
    reg fulln;
    reg emptyn;

    wire [255:0]hptrNext = (deq_ready & emptyn)? {hptr[254:0], hptr[255]} : hptr;
    wire [255:0]tptrNext = (enq_valid & fulln)? {tptr[254:0], tptr[255]} : tptr;
    wire fulln_T = enq_valid ? ((hptrNext&tptrNext) == 256'b0) : deq_ready | fulln;
    wire emptyn_T = deq_ready ? ((hptrNext&tptrNext) == 256'b0) : enq_valid | emptyn;

    reg [7:0]enq_count;
    reg [7:0]deq_count;

    integer i;
    always @(posedge clk) begin
        if (rst) begin
            hptr <= 256'b1;
            tptr <= 256'b1;
            fulln <= 1'b1;
            emptyn <= 1'b0;
            enq_count <= 8'b0;
            deq_count <= 8'b0;

            // Reset all entries
            for (i = 0; i < 256; i = i + 1) begin
                rd[i] <= 5'b0;
                wdata[i] <= 32'b0;
                pc[i] <= 32'b0;
                op[i] <= 22'b0;
                func[i] <= 5'b0;
                inst[i] <= 32'b0;
                wen[i] <= 1'b0;
            end
        


        end else begin
            if (enq_valid && fulln) begin
                rd[enq_count] <= enq_rd;
                wdata[enq_count] <= enq_wdata;
                pc[enq_count] <= enq_pc;
                op[enq_count] <= enq_op;
                func[enq_count] <= enq_func;
                inst[enq_count] <= enq_inst;
                wen[enq_count] <= enq_wen;
                tptr <= {tptr[254:0], tptr[255]};
                enq_count <= enq_count + 1;
            end
            if (deq_ready && emptyn) begin
                hptr <= {hptr[254:0], hptr[255]};
                deq_count <= deq_count + 1;
            end
        
            fulln <= fulln_T;
            emptyn <= emptyn_T;
        end
    end

    assign enq_ready = fulln;
    assign deq_valid = emptyn;
    assign deq_rd = rd[deq_count];
    assign deq_wdata = wdata[deq_count];
    assign deq_pc = pc[deq_count];
    assign deq_op = op[deq_count];
    assign deq_func = func[deq_count];
    assign deq_inst = inst[deq_count];
    assign deq_wen = wen[deq_count];

endmodule
