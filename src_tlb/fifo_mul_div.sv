`timescale 1ns / 1ps
//`include "def.vh"
`define Preg_FL_Width 7

module fifo_mul_div (
  input  logic                      clock,
  input  logic                      reset,

  // 入队接口
  input  logic                      enq_valid,
  output logic                      enq_ready,
  input  logic [31:0]               enq_pc,
  input  logic [`Preg_FL_Width-1:0] enq_prj_ex,
  input  logic [`Preg_FL_Width-1:0] enq_prk_ex,
  input  logic [`Preg_FL_Width-1:0] enq_prd_ex,
  input  logic                      enq_rdVld_ex,
  input  logic [21:0]               enq_op_ex,
  input  logic [13:0]               enq_robIdx_offset_ex,
  input  logic [2:0]                enq_robIdx_qidx_ex,

  // 出队接口
  output logic                      deq_valid,
  input  logic                      deq_ready,
  output logic [31:0]               deq_pc,
  output logic [`Preg_FL_Width-1:0] deq_prj_ex,
  output logic [`Preg_FL_Width-1:0] deq_prk_ex,
  output logic [`Preg_FL_Width-1:0] deq_prd_ex,
  output logic                      deq_rdVld_ex,
  output logic [21:0]               deq_op_ex,
  output logic [13:0]               deq_robIdx_offset_ex,
  output logic [2:0]                deq_robIdx_qidx_ex,

  // 控制信号
  input  logic                      flush
);

  // 数据存储
  logic [31:0]               pc_ex            [0:7];
  logic [`Preg_FL_Width-1:0] prj_ex           [0:7];
  logic [`Preg_FL_Width-1:0] prk_ex           [0:7];
  logic [`Preg_FL_Width-1:0] prd_ex           [0:7];
  logic                      rdVld_ex         [0:7];
  logic [21:0]               op_ex            [0:7];
  logic [13:0]               robIdx_offset_ex [0:7];
  logic [2:0]                robIdx_qidx_ex   [0:7];

  // 状态标志
  reg fulln;  // 非满标志
  reg eptyn;  // 非空标志
  
  // 指针
  reg [7:0] hptr;  // 头指针(one-hot编码)
  reg [7:0] tptr;  // 尾指针(one-hot编码)
  
  // 指针的下一个状态
  wire [7:0] hptrNxt;
  wire [7:0] tptrNxt;
  
  // ShiftAdd1函数实现 - 循环移位one-hot编码
  function [7:0] ShiftAdd1;
    input [7:0] ptr;
    begin
      ShiftAdd1 = {ptr[6:0], ptr[7]};
    end
  endfunction

  //指针更新逻辑
  assign hptrNxt = (deq_ready && eptyn) ? ShiftAdd1(hptr) : hptr;
  assign tptrNxt = (enq_valid && fulln) ? ShiftAdd1(tptr) : tptr;

  // 输出赋值
  assign enq_ready = fulln;
  assign deq_valid = eptyn;

  always @(*) begin
    case (hptr)
      8'b00000001: begin
        deq_pc = pc_ex[0];
        deq_prj_ex = prj_ex[0];
        deq_prk_ex = prk_ex[0];
        deq_prd_ex = prd_ex[0];
        deq_rdVld_ex = rdVld_ex[0];
        deq_op_ex = op_ex[0];
        deq_robIdx_offset_ex = robIdx_offset_ex[0];
        deq_robIdx_qidx_ex = robIdx_qidx_ex[0];
      end
      8'b00000010: begin
        deq_pc = pc_ex[1];
        deq_prj_ex = prj_ex[1];
        deq_prk_ex = prk_ex[1];
        deq_prd_ex = prd_ex[1];
        deq_rdVld_ex = rdVld_ex[1];
        deq_op_ex = op_ex[1];
        deq_robIdx_offset_ex = robIdx_offset_ex[1];
        deq_robIdx_qidx_ex = robIdx_qidx_ex[1];
      end
      8'b00000100: begin
        deq_pc = pc_ex[2];
        deq_prj_ex = prj_ex[2];
        deq_prk_ex = prk_ex[2];
        deq_prd_ex = prd_ex[2];
        deq_rdVld_ex = rdVld_ex[2];
        deq_op_ex = op_ex[2];
        deq_robIdx_offset_ex = robIdx_offset_ex[2];
        deq_robIdx_qidx_ex = robIdx_qidx_ex[2];
      end
      8'b00001000: begin
        deq_pc = pc_ex[3];
        deq_prj_ex = prj_ex[3];
        deq_prk_ex = prk_ex[3];
        deq_prd_ex = prd_ex[3];
        deq_rdVld_ex = rdVld_ex[3];
        deq_op_ex = op_ex[3];
        deq_robIdx_offset_ex = robIdx_offset_ex[3];
        deq_robIdx_qidx_ex = robIdx_qidx_ex[3];
      end
      8'b00010000: begin
        deq_pc = pc_ex[4];
        deq_prj_ex = prj_ex[4];
        deq_prk_ex = prk_ex[4];
        deq_prd_ex = prd_ex[4];
        deq_rdVld_ex = rdVld_ex[4];
        deq_op_ex = op_ex[4];
        deq_robIdx_offset_ex = robIdx_offset_ex[4];
        deq_robIdx_qidx_ex = robIdx_qidx_ex[4];
      end
      8'b00100000: begin
        deq_pc = pc_ex[5];
        deq_prj_ex = prj_ex[5];
        deq_prk_ex = prk_ex[5];
        deq_prd_ex = prd_ex[5];
        deq_rdVld_ex = rdVld_ex[5];
        deq_op_ex = op_ex[5];
        deq_robIdx_offset_ex = robIdx_offset_ex[5];
        deq_robIdx_qidx_ex = robIdx_qidx_ex[5];
      end
      8'b01000000: begin
        deq_pc = pc_ex[6];
        deq_prj_ex = prj_ex[6];
        deq_prk_ex = prk_ex[6];
        deq_prd_ex = prd_ex[6];
        deq_rdVld_ex = rdVld_ex[6];
        deq_op_ex = op_ex[6];
        deq_robIdx_offset_ex = robIdx_offset_ex[6];
        deq_robIdx_qidx_ex = robIdx_qidx_ex[6];
      end
      default: begin
        deq_pc = pc_ex[7];
        deq_prj_ex = prj_ex[7];
        deq_prk_ex = prk_ex[7];
        deq_prd_ex = prd_ex[7];
        deq_rdVld_ex = rdVld_ex[7];
        deq_op_ex = op_ex[7];
        deq_robIdx_offset_ex = robIdx_offset_ex[7];
        deq_robIdx_qidx_ex = robIdx_qidx_ex[7];
      end
    endcase
  end

  integer idx;

  always @(posedge clock) begin
    if (reset | flush) begin
      hptr <= 8'b00000001;
      tptr <= 8'b00000001;
      for (idx = 0; idx < 8; idx = idx + 1) begin
        pc_ex[idx] <= 32'b0;
        prj_ex[idx] <= {`Preg_FL_Width{1'b0}};
        prk_ex[idx] <= {`Preg_FL_Width{1'b0}};
        prd_ex[idx] <= {`Preg_FL_Width{1'b0}};
        rdVld_ex[idx] <= 1'b0;
        op_ex[idx] <= 22'b0;
        robIdx_offset_ex[idx] <= 14'b0;
        robIdx_qidx_ex[idx] <= 3'b0;
      end
    end
    else begin
      hptr <= hptrNxt;
      tptr <= tptrNxt;
      if (enq_valid && fulln) begin
        // 入队操作
        for (idx = 0; idx < 8; idx = idx + 1) begin
          if (tptr[idx]) begin
            pc_ex[idx] <= enq_pc;
            prj_ex[idx] <= enq_prj_ex;
            prk_ex[idx] <= enq_prk_ex;
            prd_ex[idx] <= enq_prd_ex;
            rdVld_ex[idx] <= enq_rdVld_ex;
            op_ex[idx] <= enq_op_ex;
            robIdx_offset_ex[idx] <= enq_robIdx_offset_ex;
            robIdx_qidx_ex[idx] <= enq_robIdx_qidx_ex;
          end
        end
      end
    end
  end

  always @(posedge clock) begin
    if (reset | flush) begin
      fulln <= 1'b1; // 初始化为非满状态
    end
    else begin
      if (enq_valid) begin
        fulln <= ~(|(tptrNxt & hptrNxt)); // 更新非满状态
      end
      else if (deq_ready) begin
        fulln <= 1'b1; // 出队后恢复为非满状态
      end
    end
  end

  always @(posedge clock) begin
    if (reset | flush) begin
      eptyn <= 1'b0; // 初始化为非空状态
    end
    else begin
      if (deq_ready) begin
        eptyn <= ~(|(hptrNxt & tptrNxt)); // 出队后判断是否为空
      end
      else if (enq_valid) begin
        eptyn <= 1'b1; // 入队时非空
      end
    end
  end

endmodule