`timescale 1ns / 1ps
`define WIDTH 77 // 5位cacop_code + 1位llbit检测提醒 + 1位cacop使能 + 32位地址 + 32位数据 + 4位字节使能 + 1位非缓存标志 + 1位提交标识

`define LOOKUP_ADDR 37:8
`define STRB1 2
`define STRB2 3
`define STRB3 4
`define STRB4 5
`define BYTE 45:38
`define HALF_WORD 53:38
`define WORD 69:38
`define CACOP 70
`define LLBIT_CHECK 71
`define CACOP_CODE 73:72

module store_buffer (
  input  logic        clk, rstn,
  input  logic [29:0] lookup_addr,
  input  logic [31:0] enq_addr,
  input  logic [31:0] enq_data,
  input  logic [3:0]  enq_strb,
  input  logic        enq_valid,
  input  logic        enq_uncache,
  input  logic        enq_cacop,
  input  logic        enq_invalid_sc_w,
  input  logic [4:0]  enq_cacop_code,
  input  logic        commit,
  input  logic        finish,//成功写入内存的标志
  input  logic        flush,
  input  logic        deq_ready,
  input  logic        cacop_finish,
  output logic [31:0] deq_data,
  output logic [31:0] deq_addr,
  output logic [3:0]  deq_strb,
  output logic        deq_valid,
  output logic        deq_uncache,
  output logic        deq_cacop,
  output logic [4:0]  deq_cacop_code,
  output logic        deq_invalid_sc_w,
  output logic        enq_ready,
  output logic [31:0] read_data,
  output logic [3:0]  found,
  output logic        handling_cacop,
  output logic        empty_of_commit,//没有需要提交的指令了
  output logic        empty_of_not_finish //没有未完成的指令了
);

  // logic [2:0] i_d_cacop;
  // logic d_cacop, i_cacop;
  // assign i_cacop = ~i_d_cacop[0];
  // assign d_cacop = i_d_cacop[0];

  logic [`WIDTH-1:0] regs [7:0];
  logic [7:0] match [3:0];

  logic fulln;  // 非满标志
  logic eptyn;  // 非空标志

  // logic full_of_uncommit;
  logic full_of_commit;

  logic [7:0] cptr, cptr_next; //指向已成功写入内存的数据项，受finish调控
  logic [7:0] hptr, hptr_next; //头指针，指向下一个待写入内存的数据项
  logic [7:0] rptr, rptr_next; //尾指针，指向下一个可能反悔的数据项
  logic [7:0] tptr, tptr_next; //尾指针，指向下一个空的数据项

  // ShiftAdd1函数实现 - 循环移位one-hot编码
  function [7:0] ShiftAdd1;
    input [7:0] ptr;
    begin
        ShiftAdd1 =  {ptr[6:0], ptr[7]};
    end
  endfunction  

  logic real_commit, real_enq_valid; // 实际提交和入队标志，排除正在处理的cacop

  logic i_cacop;
  assign i_cacop = deq_cacop_code[1:0] == 2'b00 && deq_cacop && deq_valid;

  assign real_commit = commit & ~handling_cacop; // 实际提交标志，排除正在处理的cacop
  assign real_enq_valid = enq_valid & ~handling_cacop; // 实际入队标志，排除正在处理的cacop

  assign cptr_next = finish | i_cacop ? ShiftAdd1(cptr) : cptr;
  assign hptr_next = (deq_ready && eptyn) ? ShiftAdd1(hptr) : hptr;
  assign rptr_next = real_commit ? ShiftAdd1(rptr) : rptr;
  assign tptr_next = (real_enq_valid && fulln) ? ShiftAdd1(tptr) : tptr;

  assign enq_ready = fulln;

  assign deq_valid = deq_ready & eptyn;

  always @(posedge clk) begin
    if (! rstn) begin
      handling_cacop <= 1'b0;
    end
    else if (cacop_finish) begin
      handling_cacop <= 1'b0;
    end
    else if (real_commit) begin
      case (rptr)
        8'b00000001: handling_cacop <= regs[0][`CACOP] && regs[0][`CACOP_CODE] == 2'b01;
        8'b00000010: handling_cacop <= regs[1][`CACOP] && regs[1][`CACOP_CODE] == 2'b01;
        8'b00000100: handling_cacop <= regs[2][`CACOP] && regs[2][`CACOP_CODE] == 2'b01;
        8'b00001000: handling_cacop <= regs[3][`CACOP] && regs[3][`CACOP_CODE] == 2'b01;
        8'b00010000: handling_cacop <= regs[4][`CACOP] && regs[4][`CACOP_CODE] == 2'b01;
        8'b00100000: handling_cacop <= regs[5][`CACOP] && regs[5][`CACOP_CODE] == 2'b01;
        8'b01000000: handling_cacop <= regs[6][`CACOP] && regs[6][`CACOP_CODE] == 2'b01;
        default: handling_cacop <= regs[7][`CACOP] && regs[7][`CACOP_CODE] == 2'b01;
      endcase
    end
  end

  always @(posedge clk) begin
    if (! rstn) begin
      cptr <= 8'h1; // 初始化cptr为第一个位置
      hptr <= 8'h1; // 初始化hptr为第一个位置
      rptr <= 8'h1; // 初始化rptr为第一个位置
      tptr <= 8'h1; // 初始化tptr为第一个位置
    end
    else begin
      cptr <= cptr_next;
      hptr <= hptr_next;
      rptr <= rptr_next;
      if (flush) tptr <= rptr_next;
      else tptr <= tptr_next;
    end
  end

  always @(posedge clk) begin
    if (! rstn) fulln <= 1'b1;
    else if (flush) fulln <= ~full_of_commit;
    else if (real_enq_valid) fulln <= ~(|(cptr_next & tptr_next));
    else if (finish | i_cacop) fulln <= 1'b1;
  end

  always @(posedge clk) begin
    if (! rstn) eptyn <= 1'b0;
    else if (flush) eptyn <= (~(|(hptr_next & rptr_next))) | full_of_commit;
    else if (deq_ready) eptyn <= ~(|(hptr_next & rptr_next));
    else if (real_commit) eptyn <= 1'b1;
  end

  // always @(posedge clk) begin
  //   if (! rstn | flush) full_of_uncommit <= 1'b0;
  //   else if (real_enq_valid) full_of_uncommit <= (|(rptr_next & tptr_next));
  //   else if (real_commit) full_of_uncommit <= 1'b0;
  // end

  always @(posedge clk) begin
    if (! rstn) full_of_commit <= 1'b0;
    else if (real_commit) full_of_commit <= (|(rptr_next & cptr_next));
    else if (finish | i_cacop) full_of_commit <= 1'b0;
  end

  always @(posedge clk) begin
    if (! rstn | flush) empty_of_commit <= 1'b1;
    else if (finish | i_cacop) empty_of_commit <= (|(cptr_next & rptr_next));
    else if (commit) empty_of_commit <= 1'b0;
  end

  always @(posedge clk) begin
    if (! rstn | flush) empty_of_not_finish <= 1'b1;
    else if (finish | i_cacop) empty_of_not_finish <= (|(cptr_next & hptr_next));
    else if (deq_ready & eptyn) empty_of_not_finish <= 1'b0;
  end

  always @(*) begin
    case (hptr)
      8'b00000001: {deq_cacop_code, deq_invalid_sc_w, deq_cacop, deq_data, deq_addr, deq_strb, deq_uncache} = regs[0][`WIDTH-1:1];
      8'b00000010: {deq_cacop_code, deq_invalid_sc_w, deq_cacop, deq_data, deq_addr, deq_strb, deq_uncache} = regs[1][`WIDTH-1:1];
      8'b00000100: {deq_cacop_code, deq_invalid_sc_w, deq_cacop, deq_data, deq_addr, deq_strb, deq_uncache} = regs[2][`WIDTH-1:1];
      8'b00001000: {deq_cacop_code, deq_invalid_sc_w, deq_cacop, deq_data, deq_addr, deq_strb, deq_uncache} = regs[3][`WIDTH-1:1];
      8'b00010000: {deq_cacop_code, deq_invalid_sc_w, deq_cacop, deq_data, deq_addr, deq_strb, deq_uncache} = regs[4][`WIDTH-1:1];
      8'b00100000: {deq_cacop_code, deq_invalid_sc_w, deq_cacop, deq_data, deq_addr, deq_strb, deq_uncache} = regs[5][`WIDTH-1:1];
      8'b01000000: {deq_cacop_code, deq_invalid_sc_w, deq_cacop, deq_data, deq_addr, deq_strb, deq_uncache} = regs[6][`WIDTH-1:1];
      default:     {deq_cacop_code, deq_invalid_sc_w, deq_cacop, deq_data, deq_addr, deq_strb, deq_uncache} = regs[7][`WIDTH-1:1];
    endcase
  end

  always @(posedge clk) begin
    if (fulln & enq_valid) begin
      case (tptr)
        8'b00000001: regs[0] <= {enq_cacop_code, enq_invalid_sc_w, enq_cacop, enq_data, enq_addr, enq_strb, enq_uncache, 1'b0};
        8'b00000010: regs[1] <= {enq_cacop_code, enq_invalid_sc_w, enq_cacop, enq_data, enq_addr, enq_strb, enq_uncache, 1'b0};
        8'b00000100: regs[2] <= {enq_cacop_code, enq_invalid_sc_w, enq_cacop, enq_data, enq_addr, enq_strb, enq_uncache, 1'b0};
        8'b00001000: regs[3] <= {enq_cacop_code, enq_invalid_sc_w, enq_cacop, enq_data, enq_addr, enq_strb, enq_uncache, 1'b0};
        8'b00010000: regs[4] <= {enq_cacop_code, enq_invalid_sc_w, enq_cacop, enq_data, enq_addr, enq_strb, enq_uncache, 1'b0};
        8'b00100000: regs[5] <= {enq_cacop_code, enq_invalid_sc_w, enq_cacop, enq_data, enq_addr, enq_strb, enq_uncache, 1'b0};
        8'b01000000: regs[6] <= {enq_cacop_code, enq_invalid_sc_w, enq_cacop, enq_data, enq_addr, enq_strb, enq_uncache, 1'b0};
        default:     regs[7] <= {enq_cacop_code, enq_invalid_sc_w, enq_cacop, enq_data, enq_addr, enq_strb, enq_uncache, 1'b0};
      endcase
    end

    if (! rstn) begin
      regs[0] <= `WIDTH'b0; // 初始化寄存器
      regs[1] <= `WIDTH'b0;
      regs[2] <= `WIDTH'b0;
      regs[3] <= `WIDTH'b0;
      regs[4] <= `WIDTH'b0;
      regs[5] <= `WIDTH'b0;
      regs[6] <= `WIDTH'b0;
      regs[7] <= `WIDTH'b0;
    end
    else if (flush) begin
      if (~regs[0][0]) regs[0][`WIDTH-1:1] <= {(`WIDTH-1){1'b0}}; // 清空所有非提交的寄存器
      if (~regs[1][0]) regs[1][`WIDTH-1:1] <= {(`WIDTH-1){1'b0}};
      if (~regs[2][0]) regs[2][`WIDTH-1:1] <= {(`WIDTH-1){1'b0}};
      if (~regs[3][0]) regs[3][`WIDTH-1:1] <= {(`WIDTH-1){1'b0}};
      if (~regs[4][0]) regs[4][`WIDTH-1:1] <= {(`WIDTH-1){1'b0}};
      if (~regs[5][0]) regs[5][`WIDTH-1:1] <= {(`WIDTH-1){1'b0}};
      if (~regs[6][0]) regs[6][`WIDTH-1:1] <= {(`WIDTH-1){1'b0}};
      if (~regs[7][0]) regs[7][`WIDTH-1:1] <= {(`WIDTH-1){1'b0}};
    end

    if (real_commit) begin
      case (rptr)
        8'b00000001: regs[0][0] <= 1'b1; // 设置提交标志
        8'b00000010: regs[1][0] <= 1'b1;
        8'b00000100: regs[2][0] <= 1'b1;
        8'b00001000: regs[3][0] <= 1'b1;
        8'b00010000: regs[4][0] <= 1'b1;
        8'b00100000: regs[5][0] <= 1'b1;
        8'b01000000: regs[6][0] <= 1'b1;
        default:     regs[7][0] <= 1'b1;
      endcase
    end

    if (finish | i_cacop) begin
      case (cptr)
        8'b00000001: begin
          regs[0][0] <= 1'b0; // 清除提交标志
          regs[0][`STRB4:`STRB1] <= 4'b0000; // 清除字节使能
        end
        8'b00000010: begin
          regs[1][0] <= 1'b0;
          regs[1][`STRB4:`STRB1] <= 4'b0000;
        end
        8'b00000100: begin
          regs[2][0] <= 1'b0;
          regs[2][`STRB4:`STRB1] <= 4'b0000;
        end
        8'b00001000: begin
          regs[3][0] <= 1'b0;
          regs[3][`STRB4:`STRB1] <= 4'b0000;
        end
        8'b00010000: begin
          regs[4][0] <= 1'b0;
          regs[4][`STRB4:`STRB1] <= 4'b0000;
        end
        8'b00100000: begin
          regs[5][0] <= 1'b0;
          regs[5][`STRB4:`STRB1] <= 4'b0000;
        end
        8'b01000000: begin
          regs[6][0] <= 1'b0;
          regs[6][`STRB4:`STRB1] <= 4'b0000;
        end
        default: begin
          regs[7][0] <= 1'b0;
          regs[7][`STRB4:`STRB1] <= 4'b0000;
        end
      endcase
    end
  end

  always @(*) begin
    if (regs[0][`LOOKUP_ADDR] == lookup_addr) begin
      match[0][0] = regs[0][`STRB1];
      match[1][0] = regs[0][`STRB2];
      match[2][0] = regs[0][`STRB3];
      match[3][0] = regs[0][`STRB4];
    end
    else begin
      match[0][0] = 1'b0;
      match[1][0] = 1'b0;
      match[2][0] = 1'b0;
      match[3][0] = 1'b0;
    end
    if (regs[1][`LOOKUP_ADDR] == lookup_addr) begin
      match[0][1] = regs[1][`STRB1];
      match[1][1] = regs[1][`STRB2];
      match[2][1] = regs[1][`STRB3];
      match[3][1] = regs[1][`STRB4];
    end
    else begin
      match[0][1] = 1'b0;
      match[1][1] = 1'b0;
      match[2][1] = 1'b0;
      match[3][1] = 1'b0;
    end
    if (regs[2][`LOOKUP_ADDR] == lookup_addr) begin
      match[0][2] = regs[2][`STRB1];
      match[1][2] = regs[2][`STRB2];
      match[2][2] = regs[2][`STRB3];
      match[3][2] = regs[2][`STRB4];
    end
    else begin
      match[0][2] = 1'b0;
      match[1][2] = 1'b0;
      match[2][2] = 1'b0;
      match[3][2] = 1'b0;
    end
    if (regs[3][`LOOKUP_ADDR] == lookup_addr) begin
      match[0][3] = regs[3][`STRB1];
      match[1][3] = regs[3][`STRB2];
      match[2][3] = regs[3][`STRB3];
      match[3][3] = regs[3][`STRB4];
    end
    else begin
      match[0][3] = 1'b0;
      match[1][3] = 1'b0;
      match[2][3] = 1'b0;
      match[3][3] = 1'b0;
    end
    if (regs[4][`LOOKUP_ADDR] == lookup_addr) begin
      match[0][4] = regs[4][`STRB1];
      match[1][4] = regs[4][`STRB2];
      match[2][4] = regs[4][`STRB3];
      match[3][4] = regs[4][`STRB4];
    end
    else begin
      match[0][4] = 1'b0;
      match[1][4] = 1'b0;
      match[2][4] = 1'b0;
      match[3][4] = 1'b0;
    end
    if (regs[5][`LOOKUP_ADDR] == lookup_addr) begin
      match[0][5] = regs[5][`STRB1];
      match[1][5] = regs[5][`STRB2];
      match[2][5] = regs[5][`STRB3];
      match[3][5] = regs[5][`STRB4];
    end
    else begin
      match[0][5] = 1'b0;
      match[1][5] = 1'b0;
      match[2][5] = 1'b0;
      match[3][5] = 1'b0;
    end
    if (regs[6][`LOOKUP_ADDR] == lookup_addr) begin
      match[0][6] = regs[6][`STRB1];
      match[1][6] = regs[6][`STRB2];
      match[2][6] = regs[6][`STRB3];
      match[3][6] = regs[6][`STRB4];
    end
    else begin
      match[0][6] = 1'b0;
      match[1][6] = 1'b0;
      match[2][6] = 1'b0;
      match[3][6] = 1'b0;
    end
    if (regs[7][`LOOKUP_ADDR] == lookup_addr) begin
      match[0][7] = regs[7][`STRB1];
      match[1][7] = regs[7][`STRB2];
      match[2][7] = regs[7][`STRB3];
      match[3][7] = regs[7][`STRB4];
    end
    else begin
      match[0][7] = 1'b0;
      match[1][7] = 1'b0;
      match[2][7] = 1'b0;
      match[3][7] = 1'b0;
    end
  end

  logic [7:0] byte1, byte2, byte3, byte4; // 用于存储匹配的字节

  logic [31:0] read_data_temp0, read_data_temp1, read_data_temp2, read_data_temp3, 
               read_data_temp4, read_data_temp5, read_data_temp6, read_data_temp7;


  always @(*) begin
    case (tptr) 
      8'b00000001: begin
        if (match[0][7]) begin
          byte1 = read_data_temp7[7:0];
        end
        else if (match[0][6]) begin
          byte1 = read_data_temp6[7:0];
        end
        else if (match[0][5]) begin
          byte1 = read_data_temp5[7:0];
        end
        else if (match[0][4]) begin
          byte1 = read_data_temp4[7:0];
        end
        else if (match[0][3]) begin
          byte1 = read_data_temp3[7:0];
        end
        else if (match[0][2]) begin
          byte1 = read_data_temp2[7:0];
        end
        else if (match[0][1]) begin
          byte1 = read_data_temp1[7:0];
        end 
        else begin
          byte1 = read_data_temp0[7:0];
        end

        if (match[1][7]) begin
          byte2 = read_data_temp7[15:8];
        end
        else if (match[1][6]) begin
          byte2 = read_data_temp6[15:8];
        end
        else if (match[1][5]) begin
          byte2 = read_data_temp5[15:8];
        end
        else if (match[1][4]) begin
          byte2 = read_data_temp4[15:8];
        end
        else if (match[1][3]) begin
          byte2 = read_data_temp3[15:8];
        end
        else if (match[1][2]) begin
          byte2 = read_data_temp2[15:8];
        end
        else if (match[1][1]) begin
          byte2 = read_data_temp1[15:8];
        end 
        else begin
          byte2 = read_data_temp0[15:8];
        end

        if (match[2][7]) begin
          byte3 = read_data_temp7[23:16];
        end
        else if (match[2][6]) begin
          byte3 = read_data_temp6[23:16];
        end
        else if (match[2][5]) begin
          byte3 = read_data_temp5[23:16];
        end
        else if (match[2][4]) begin
          byte3 = read_data_temp4[23:16];
        end
        else if (match[2][3]) begin
          byte3 = read_data_temp3[23:16];
        end
        else if (match[2][2]) begin
          byte3 = read_data_temp2[23:16];
        end
        else if (match[2][1]) begin
          byte3 = read_data_temp1[23:16];
        end 
        else begin
          byte3 = read_data_temp0[23:16];
        end

        if (match[3][7]) begin
          byte4 = read_data_temp7[31:24];
        end
        else if (match[3][6]) begin
          byte4 = read_data_temp6[31:24];
        end
        else if (match[3][5]) begin
          byte4 = read_data_temp5[31:24];
        end
        else if (match[3][4]) begin
          byte4 = read_data_temp4[31:24];
        end
        else if (match[3][3]) begin
          byte4 = read_data_temp3[31:24];
        end
        else if (match[3][2]) begin
          byte4 = read_data_temp2[31:24];
        end
        else if (match[3][1]) begin
          byte4 = read_data_temp1[31:24];
        end 
        else begin
          byte4 = read_data_temp0[31:24];
        end
      end 
      8'b00000010: begin
        if (match[0][0]) begin
          byte1 = read_data_temp0[7:0];
        end
        else if (match[0][7]) begin
          byte1 = read_data_temp7[7:0];
        end
        else if (match[0][6]) begin
          byte1 = read_data_temp6[7:0];
        end
        else if (match[0][5]) begin
          byte1 = read_data_temp5[7:0];
        end
        else if (match[0][4]) begin
          byte1 = read_data_temp4[7:0];
        end
        else if (match[0][3]) begin
          byte1 = read_data_temp3[7:0];
        end
        else if (match[0][2]) begin
          byte1 = read_data_temp2[7:0];
        end 
        else begin
          byte1 = read_data_temp1[7:0];
        end

        if (match[1][0]) begin
          byte2 = read_data_temp0[15:8];
        end
        else if (match[1][7]) begin
          byte2 = read_data_temp7[15:8];
        end
        else if (match[1][6]) begin
          byte2 = read_data_temp6[15:8];
        end
        else if (match[1][5]) begin
          byte2 = read_data_temp5[15:8];
        end
        else if (match[1][4]) begin
          byte2 = read_data_temp4[15:8];
        end
        else if (match[1][3]) begin
          byte2 = read_data_temp3[15:8];
        end
        else if (match[1][2]) begin
          byte2 = read_data_temp2[15:8];
        end 
        else begin
          byte2 = read_data_temp1[15:8];
        end

        if (match[2][0]) begin
          byte3 = read_data_temp0[23:16];
        end
        else if (match[2][7]) begin
          byte3 = read_data_temp7[23:16];
        end
        else if (match[2][6]) begin
          byte3 = read_data_temp6[23:16];
        end
        else if (match[2][5]) begin
          byte3 = read_data_temp5[23:16];
        end
        else if (match[2][4]) begin
          byte3 = read_data_temp4[23:16];
        end
        else if (match[2][3]) begin
          byte3 = read_data_temp3[23:16];
        end
        else if (match[2][2]) begin
          byte3 = read_data_temp2[23:16];
        end 
        else begin
          byte3 = read_data_temp1[23:16];
        end

        if (match[3][0]) begin
          byte4 = read_data_temp0[31:24];
        end
        else if (match[3][7]) begin
          byte4 = read_data_temp7[31:24];
        end
        else if (match[3][6]) begin
          byte4 = read_data_temp6[31:24];
        end
        else if (match[3][5]) begin
          byte4 = read_data_temp5[31:24];
        end
        else if (match[3][4]) begin
          byte4 = read_data_temp4[31:24];
        end
        else if (match[3][3]) begin
          byte4 = read_data_temp3[31:24];
        end
        else if (match[3][2]) begin
          byte4 = read_data_temp2[31:24];
        end 
        else begin
          byte4 = read_data_temp1[31:24];
        end
      end
      8'b00000100: begin
        if (match[0][1]) begin
          byte1 = read_data_temp1[7:0];
        end
        else if (match[0][0]) begin
          byte1 = read_data_temp0[7:0];
        end
        else if (match[0][7]) begin
          byte1 = read_data_temp7[7:0];
        end
        else if (match[0][6]) begin
          byte1 = read_data_temp6[7:0];
        end
        else if (match[0][5]) begin
          byte1 = read_data_temp5[7:0];
        end
        else if (match[0][4]) begin
          byte1 = read_data_temp4[7:0];
        end
        else if (match[0][3]) begin
          byte1 = read_data_temp3[7:0];
        end 
        else begin
          byte1 = read_data_temp2[7:0];
        end

        if (match[1][1]) begin
          byte2 = read_data_temp1[15:8];
        end
        else if (match[1][0]) begin
          byte2 = read_data_temp0[15:8];
        end
        else if (match[1][7]) begin
          byte2 = read_data_temp7[15:8];
        end
        else if (match[1][6]) begin
          byte2 = read_data_temp6[15:8];
        end
        else if (match[1][5]) begin
          byte2 = read_data_temp5[15:8];
        end
        else if (match[1][4]) begin
          byte2 = read_data_temp4[15:8];
        end
        else if (match[1][3]) begin
          byte2 = read_data_temp3[15:8];
        end 
        else begin
          byte2 = read_data_temp2[15:8];
        end

        if (match[2][1]) begin
          byte3 = read_data_temp1[23:16];
        end
        else if (match[2][0]) begin
          byte3 = read_data_temp0[23:16];
        end
        else if (match[2][7]) begin
          byte3 = read_data_temp7[23:16];
        end
        else if (match[2][6]) begin
          byte3 = read_data_temp6[23:16];
        end
        else if (match[2][5]) begin
          byte3 = read_data_temp5[23:16];
        end
        else if (match[2][4]) begin
          byte3 = read_data_temp4[23:16];
        end
        else if (match[2][3]) begin
          byte3 = read_data_temp3[23:16];
        end 
        else begin
          byte3 = read_data_temp2[23:16];
        end

        if (match[3][1]) begin
          byte4 = read_data_temp1[31:24];
        end
        else if (match[3][0]) begin
          byte4 = read_data_temp0[31:24];
        end
        else if (match[3][7]) begin
          byte4 = read_data_temp7[31:24];
        end
        else if (match[3][6]) begin
          byte4 = read_data_temp6[31:24];
        end
        else if (match[3][5]) begin
          byte4 = read_data_temp5[31:24];
        end
        else if (match[3][4]) begin
          byte4 = read_data_temp4[31:24];
        end
        else if (match[3][3]) begin
          byte4 = read_data_temp3[31:24];
        end 
        else begin
          byte4 = read_data_temp2[31:24];
        end
      end
      8'b00001000: begin
        if (match[0][2]) begin
          byte1 = read_data_temp2[7:0];
        end
        else if (match[0][1]) begin
          byte1 = read_data_temp1[7:0];
        end
        else if (match[0][0]) begin
          byte1 = read_data_temp0[7:0];
        end
        else if (match[0][7]) begin
          byte1 = read_data_temp7[7:0];
        end
        else if (match[0][6]) begin
          byte1 = read_data_temp6[7:0];
        end
        else if (match[0][5]) begin
          byte1 = read_data_temp5[7:0];
        end
        else if (match[0][4]) begin
          byte1 = read_data_temp4[7:0];
        end 
        else begin
          byte1 = read_data_temp3[7:0];
        end

        if (match[1][2]) begin
          byte2 = read_data_temp2[15:8];
        end
        else if (match[1][1]) begin
          byte2 = read_data_temp1[15:8];
        end
        else if (match[1][0]) begin
          byte2 = read_data_temp0[15:8];
        end
        else if (match[1][7]) begin
          byte2 = read_data_temp7[15:8];
        end
        else if (match[1][6]) begin
          byte2 = read_data_temp6[15:8];
        end
        else if (match[1][5]) begin
          byte2 = read_data_temp5[15:8];
        end
        else if (match[1][4]) begin
          byte2 = read_data_temp4[15:8];
        end 
        else begin
          byte2 = read_data_temp3[15:8];
        end

        if (match[2][2]) begin
          byte3 = read_data_temp2[23:16];
        end
        else if (match[2][1]) begin
          byte3 = read_data_temp1[23:16];
        end
        else if (match[2][0]) begin
          byte3 = read_data_temp0[23:16];
        end
        else if (match[2][7]) begin
          byte3 = read_data_temp7[23:16];
        end
        else if (match[2][6]) begin
          byte3 = read_data_temp6[23:16];
        end
        else if (match[2][5]) begin
          byte3 = read_data_temp5[23:16];
        end
        else if (match[2][4]) begin
          byte3 = read_data_temp4[23:16];
        end 
        else begin
          byte3 = read_data_temp3[23:16];
        end

        if (match[3][2]) begin
          byte4 = read_data_temp2[31:24];
        end
        else if (match[3][1]) begin
          byte4 = read_data_temp1[31:24];
        end
        else if (match[3][0]) begin
          byte4 = read_data_temp0[31:24];
        end
        else if (match[3][7]) begin
          byte4 = read_data_temp7[31:24];
        end
        else if (match[3][6]) begin
          byte4 = read_data_temp6[31:24];
        end
        else if (match[3][5]) begin
          byte4 = read_data_temp5[31:24];
        end
        else if (match[3][4]) begin
          byte4 = read_data_temp4[31:24];
        end 
        else begin
          byte4 = read_data_temp3[31:24];
        end
      end
      8'b00010000: begin
        if (match[0][3]) begin
          byte1 = read_data_temp3[7:0];
        end
        else if (match[0][2]) begin
          byte1 = read_data_temp2[7:0];
        end
        else if (match[0][1]) begin
          byte1 = read_data_temp1[7:0];
        end
        else if (match[0][0]) begin
          byte1 = read_data_temp0[7:0];
        end
        else if (match[0][7]) begin
          byte1 = read_data_temp7[7:0];
        end
        else if (match[0][6]) begin
          byte1 = read_data_temp6[7:0];
        end
        else if (match[0][5]) begin
          byte1 = read_data_temp5[7:0];
        end 
        else begin
          byte1 = read_data_temp4[7:0];
        end

        if (match[1][3]) begin
          byte2 = read_data_temp3[15:8];
        end
        else if (match[1][2]) begin
          byte2 = read_data_temp2[15:8];
        end
        else if (match[1][1]) begin
          byte2 = read_data_temp1[15:8];
        end
        else if (match[1][0]) begin
          byte2 = read_data_temp0[15:8];
        end
        else if (match[1][7]) begin
          byte2 = read_data_temp7[15:8];
        end
        else if (match[1][6]) begin
          byte2 = read_data_temp6[15:8];
        end
        else if (match[1][5]) begin
          byte2 = read_data_temp5[15:8];
        end 
        else begin
          byte2 = read_data_temp4[15:8];
        end

        if (match[2][3]) begin
          byte3 = read_data_temp3[23:16];
        end
        else if (match[2][2]) begin
          byte3 = read_data_temp2[23:16];
        end
        else if (match[2][1]) begin
          byte3 = read_data_temp1[23:16];
        end
        else if (match[2][0]) begin
          byte3 = read_data_temp0[23:16];
        end
        else if (match[2][7]) begin
          byte3 = read_data_temp7[23:16];
        end
        else if (match[2][6]) begin
          byte3 = read_data_temp6[23:16];
        end
        else if (match[2][5]) begin
          byte3 = read_data_temp5[23:16];
        end 
        else begin
          byte3 = read_data_temp4[23:16];
        end

        if (match[3][3]) begin
          byte4 = read_data_temp3[31:24];
        end
        else if (match[3][2]) begin
          byte4 = read_data_temp2[31:24];
        end
        else if (match[3][1]) begin
          byte4 = read_data_temp1[31:24];
        end
        else if (match[3][0]) begin
          byte4 = read_data_temp0[31:24];
        end
        else if (match[3][7]) begin
          byte4 = read_data_temp7[31:24];
        end
        else if (match[3][6]) begin
          byte4 = read_data_temp6[31:24];
        end
        else if (match[3][5]) begin
          byte4 = read_data_temp5[31:24];
        end 
        else begin
          byte4 = read_data_temp4[31:24];
        end
      end
      8'b00100000: begin
        if (match[0][4]) begin
          byte1 = read_data_temp4[7:0];
        end
        else if (match[0][3]) begin
          byte1 = read_data_temp3[7:0];
        end
        else if (match[0][2]) begin
          byte1 = read_data_temp2[7:0];
        end
        else if (match[0][1]) begin
          byte1 = read_data_temp1[7:0];
        end
        else if (match[0][0]) begin
          byte1 = read_data_temp0[7:0];
        end
        else if (match[0][7]) begin
          byte1 = read_data_temp7[7:0];
        end
        else if (match[0][6]) begin
          byte1 = read_data_temp6[7:0];
        end 
        else begin
          byte1 = read_data_temp5[7:0];
        end

        if (match[1][4]) begin
          byte2 = read_data_temp4[15:8];
        end
        else if (match[1][3]) begin
          byte2 = read_data_temp3[15:8];
        end
        else if (match[1][2]) begin
          byte2 = read_data_temp2[15:8];
        end
        else if (match[1][1]) begin
          byte2 = read_data_temp1[15:8];
        end
        else if (match[1][0]) begin
          byte2 = read_data_temp0[15:8];
        end
        else if (match[1][7]) begin
          byte2 = read_data_temp7[15:8];
        end
        else if (match[1][6]) begin
          byte2 = read_data_temp6[15:8];
        end 
        else begin
          byte2 = read_data_temp5[15:8];
        end

        if (match[2][4]) begin
          byte3 = read_data_temp4[23:16];
        end
        else if (match[2][3]) begin
          byte3 = read_data_temp3[23:16];
        end
        else if (match[2][2]) begin
          byte3 = read_data_temp2[23:16];
        end
        else if (match[2][1]) begin
          byte3 = read_data_temp1[23:16];
        end
        else if (match[2][0]) begin
          byte3 = read_data_temp0[23:16];
        end
        else if (match[2][7]) begin
          byte3 = read_data_temp7[23:16];
        end
        else if (match[2][6]) begin
          byte3 = read_data_temp6[23:16];
        end 
        else begin
          byte3 = read_data_temp5[23:16];
        end

        if (match[3][4]) begin
          byte4 = read_data_temp4[31:24];
        end
        else if (match[3][3]) begin
          byte4 = read_data_temp3[31:24];
        end
        else if (match[3][2]) begin
          byte4 = read_data_temp2[31:24];
        end
        else if (match[3][1]) begin
          byte4 = read_data_temp1[31:24];
        end
        else if (match[3][0]) begin
          byte4 = read_data_temp0[31:24];
        end
        else if (match[3][7]) begin
          byte4 = read_data_temp7[31:24];
        end
        else if (match[3][6]) begin
          byte4 = read_data_temp6[31:24];
        end 
        else begin
          byte4 = read_data_temp5[31:24];
        end
      end
      8'b01000000: begin
        if (match[0][5]) begin
          byte1 = read_data_temp5[7:0];
        end
        else if (match[0][4]) begin
          byte1 = read_data_temp4[7:0];
        end
        else if (match[0][3]) begin
          byte1 = read_data_temp3[7:0];
        end
        else if (match[0][2]) begin
          byte1 = read_data_temp2[7:0];
        end
        else if (match[0][1]) begin
          byte1 = read_data_temp1[7:0];
        end
        else if (match[0][0]) begin
          byte1 = read_data_temp0[7:0];
        end
        else if (match[0][7]) begin
          byte1 = read_data_temp7[7:0];
        end 
        else begin
          byte1 = read_data_temp6[7:0];
        end

        if (match[1][5]) begin
          byte2 = read_data_temp5[15:8];
        end
        else if (match[1][4]) begin
          byte2 = read_data_temp4[15:8];
        end
        else if (match[1][3]) begin
          byte2 = read_data_temp3[15:8];
        end
        else if (match[1][2]) begin
          byte2 = read_data_temp2[15:8];
        end
        else if (match[1][1]) begin
          byte2 = read_data_temp1[15:8];
        end
        else if (match[1][0]) begin
          byte2 = read_data_temp0[15:8];
        end
        else if (match[1][7]) begin
          byte2 = read_data_temp7[15:8];
        end 
        else begin
          byte2 = read_data_temp6[15:8];
        end

        if (match[2][5]) begin
          byte3 = read_data_temp5[23:16];
        end
        else if (match[2][4]) begin
          byte3 = read_data_temp4[23:16];
        end
        else if (match[2][3]) begin
          byte3 = read_data_temp3[23:16];
        end
        else if (match[2][2]) begin
          byte3 = read_data_temp2[23:16];
        end
        else if (match[2][1]) begin
          byte3 = read_data_temp1[23:16];
        end
        else if (match[2][0]) begin
          byte3 = read_data_temp0[23:16];
        end
        else if (match[2][7]) begin
          byte3 = read_data_temp7[23:16];
        end 
        else begin
          byte3 = read_data_temp6[23:16];
        end

        if (match[3][5]) begin
          byte4 = read_data_temp5[31:24];
        end
        else if (match[3][4]) begin
          byte4 = read_data_temp4[31:24];
        end
        else if (match[3][3]) begin
          byte4 = read_data_temp3[31:24];
        end
        else if (match[3][2]) begin
          byte4 = read_data_temp2[31:24];
        end
        else if (match[3][1]) begin
          byte4 = read_data_temp1[31:24];
        end
        else if (match[3][0]) begin
          byte4 = read_data_temp0[31:24];
        end
        else if (match[3][7]) begin
          byte4 = read_data_temp7[31:24];
        end 
        else begin
          byte4 = read_data_temp6[31:24];
        end
      end
      default: begin
        if (match[0][6]) begin
          byte1 = read_data_temp6[7:0];
        end
        else if (match[0][5]) begin
          byte1 = read_data_temp5[7:0];
        end
        else if (match[0][4]) begin
          byte1 = read_data_temp4[7:0];
        end
        else if (match[0][3]) begin
          byte1 = read_data_temp3[7:0];
        end
        else if (match[0][2]) begin
          byte1 = read_data_temp2[7:0];
        end
        else if (match[0][1]) begin
          byte1 = read_data_temp1[7:0];
        end
        else if (match[0][0]) begin
          byte1 = read_data_temp0[7:0];
        end 
        else begin
          byte1 = read_data_temp7[7:0];
        end

        if (match[1][6]) begin
          byte2 = read_data_temp6[15:8];
        end
        else if (match[1][5]) begin
          byte2 = read_data_temp5[15:8];
        end
        else if (match[1][4]) begin
          byte2 = read_data_temp4[15:8];
        end
        else if (match[1][3]) begin
          byte2 = read_data_temp3[15:8];
        end
        else if (match[1][2]) begin
          byte2 = read_data_temp2[15:8];
        end
        else if (match[1][1]) begin
          byte2 = read_data_temp1[15:8];
        end
        else if (match[1][0]) begin
          byte2 = read_data_temp0[15:8];
        end 
        else begin
          byte2 = read_data_temp7[15:8];
        end

        if (match[2][6]) begin
          byte3 = read_data_temp6[23:16];
        end
        else if (match[2][5]) begin
          byte3 = read_data_temp5[23:16];
        end
        else if (match[2][4]) begin
          byte3 = read_data_temp4[23:16];
        end
        else if (match[2][3]) begin
          byte3 = read_data_temp3[23:16];
        end
        else if (match[2][2]) begin
          byte3 = read_data_temp2[23:16];
        end
        else if (match[2][1]) begin
          byte3 = read_data_temp1[23:16];
        end
        else if (match[2][0]) begin
          byte3 = read_data_temp0[23:16];
        end 
        else begin
          byte3 = read_data_temp7[23:16];
        end

        if (match[3][6]) begin
          byte4 = read_data_temp6[31:24];
        end
        else if (match[3][5]) begin
          byte4 = read_data_temp5[31:24];
        end
        else if (match[3][4]) begin
          byte4 = read_data_temp4[31:24];
        end
        else if (match[3][3]) begin
          byte4 = read_data_temp3[31:24];
        end
        else if (match[3][2]) begin
          byte4 = read_data_temp2[31:24];
        end
        else if (match[3][1]) begin
          byte4 = read_data_temp1[31:24];
        end
        else if (match[3][0]) begin
          byte4 = read_data_temp0[31:24];
        end 
        else begin
          byte4 = read_data_temp7[31:24];
        end
      end
    endcase
  end
  
  always @(*) begin
    case (regs[0][`STRB4:`STRB1])
      4'b0001: read_data_temp0 = {24'b0, regs[0][`BYTE]};
      4'b0010: read_data_temp0 = {16'b0, regs[0][`BYTE], 8'b0};
      4'b0100: read_data_temp0 = {8'b0, regs[0][`BYTE], 16'b0};
      4'b1000: read_data_temp0 = {regs[0][`BYTE], 24'b0};
      4'b0011: read_data_temp0 = {16'b0, regs[0][`HALF_WORD]};
      4'b1100: read_data_temp0 = {regs[0][`HALF_WORD], 16'b0};
      default: read_data_temp0 = regs[0][`WORD];
    endcase
    case (regs[1][`STRB4:`STRB1])
      4'b0001: read_data_temp1 = {24'b0, regs[1][`BYTE]};
      4'b0010: read_data_temp1 = {16'b0, regs[1][`BYTE], 8'b0};
      4'b0100: read_data_temp1 = {8'b0, regs[1][`BYTE], 16'b0};
      4'b1000: read_data_temp1 = {regs[1][`BYTE], 24'b0};
      4'b0011: read_data_temp1 = {16'b0, regs[1][`HALF_WORD]};
      4'b1100: read_data_temp1 = {regs[1][`HALF_WORD], 16'b0};
      default: read_data_temp1 = regs[1][`WORD];
    endcase
    case (regs[2][`STRB4:`STRB1])
      4'b0001: read_data_temp2 = {24'b0, regs[2][`BYTE]};
      4'b0010: read_data_temp2 = {16'b0, regs[2][`BYTE], 8'b0};
      4'b0100: read_data_temp2 = {8'b0, regs[2][`BYTE], 16'b0};
      4'b1000: read_data_temp2 = {regs[2][`BYTE], 24'b0};
      4'b0011: read_data_temp2 = {16'b0, regs[2][`HALF_WORD]};
      4'b1100: read_data_temp2 = {regs[2][`HALF_WORD], 16'b0};
      default: read_data_temp2 = regs[2][`WORD];
    endcase
    case (regs[3][`STRB4:`STRB1])
      4'b0001: read_data_temp3 = {24'b0, regs[3][`BYTE]};
      4'b0010: read_data_temp3 = {16'b0, regs[3][`BYTE], 8'b0};
      4'b0100: read_data_temp3 = {8'b0, regs[3][`BYTE], 16'b0};
      4'b1000: read_data_temp3 = {regs[3][`BYTE], 24'b0};
      4'b0011: read_data_temp3 = {16'b0, regs[3][`HALF_WORD]};
      4'b1100: read_data_temp3 = {regs[3][`HALF_WORD], 16'b0};
      default: read_data_temp3 = regs[3][`WORD];
    endcase
    case (regs[4][`STRB4:`STRB1])
      4'b0001: read_data_temp4 = {24'b0, regs[4][`BYTE]};
      4'b0010: read_data_temp4 = {16'b0, regs[4][`BYTE], 8'b0};
      4'b0100: read_data_temp4 = {8'b0, regs[4][`BYTE], 16'b0};
      4'b1000: read_data_temp4 = {regs[4][`BYTE], 24'b0};
      4'b0011: read_data_temp4 = {16'b0, regs[4][`HALF_WORD]};
      4'b1100: read_data_temp4 = {regs[4][`HALF_WORD], 16'b0};
      default: read_data_temp4 = regs[4][`WORD];
    endcase
    case (regs[5][`STRB4:`STRB1])
      4'b0001: read_data_temp5 = {24'b0, regs[5][`BYTE]};
      4'b0010: read_data_temp5 = {16'b0, regs[5][`BYTE], 8'b0};
      4'b0100: read_data_temp5 = {8'b0, regs[5][`BYTE], 16'b0};
      4'b1000: read_data_temp5 = {regs[5][`BYTE], 24'b0};
      4'b0011: read_data_temp5 = {16'b0, regs[5][`HALF_WORD]};
      4'b1100: read_data_temp5 = {regs[5][`HALF_WORD], 16'b0};
      default: read_data_temp5 = regs[5][`WORD];
    endcase
    case (regs[6][`STRB4:`STRB1])
      4'b0001: read_data_temp6 = {24'b0, regs[6][`BYTE]};
      4'b0010: read_data_temp6 = {16'b0, regs[6][`BYTE], 8'b0};
      4'b0100: read_data_temp6 = {8'b0, regs[6][`BYTE], 16'b0};
      4'b1000: read_data_temp6 = {regs[6][`BYTE], 24'b0};
      4'b0011: read_data_temp6 = {16'b0, regs[6][`HALF_WORD]};
      4'b1100: read_data_temp6 = {regs[6][`HALF_WORD], 16'b0};
      default: read_data_temp6 = regs[6][`WORD];
    endcase
    case (regs[7][`STRB4:`STRB1])
      4'b0001: read_data_temp7 = {24'b0, regs[7][`BYTE]};
      4'b0010: read_data_temp7 = {16'b0, regs[7][`BYTE], 8'b0};
      4'b0100: read_data_temp7 = {8'b0, regs[7][`BYTE], 16'b0};
      4'b1000: read_data_temp7 = {regs[7][`BYTE], 24'b0};
      4'b0011: read_data_temp7 = {16'b0, regs[7][`HALF_WORD]};
      4'b1100: read_data_temp7 = {regs[7][`HALF_WORD], 16'b0};
      default: read_data_temp7 = regs[7][`WORD];
    endcase
  end

  assign read_data = {byte4, byte3, byte2, byte1};  
  assign found[0] = |match[0];
  assign found[1] = |match[1];
  assign found[2] = |match[2];
  assign found[3] = |match[3];
  
endmodule