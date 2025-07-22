`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/07/17 20:49:59
// Design Name: 
// Module Name: CPU_test_top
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

module mycpu_top(
  input logic aclk,
  input logic aresetn,
  input logic [7:0] ext_int,

  output logic [3:0] arid,
  output logic [31:0] araddr,
  output logic [7:0] arlen,
  output logic [2:0] arsize,
  output logic [1:0] arburst,
  output logic [1:0] arlock,
  output logic [3:0] arcache,
  output logic [2:0] arprot,
  output logic arvalid,
  input logic arready,

  input logic [3:0] rid,
  input logic [31:0] rdata,
  input logic [1:0] rresp,
  input logic rlast,
  input logic rvalid,
  output logic rready,
  output logic [3:0] awid,
  output logic [31:0] awaddr,
  output logic [7:0] awlen,
  output logic [2:0] awsize,
  output logic [1:0] awburst,
  output logic [1:0] awlock,
  output logic [3:0] awcache,
  output logic [2:0] awprot,
  output logic awvalid,
  input logic awready,
  output logic [3:0] wid,
  output logic [31:0] wdata,
  output logic [3:0] wstrb,
  output logic wlast,
  output logic wvalid,
  input logic wready,
  input logic [3:0] bid,
  input logic [1:0] bresp,
  input logic bvalid,
  output logic bready,

      //debug
    input           break_point,//无需实现功能，仅提供接口即可，输入1’b0
    input           infor_flag,//无需实现功能，仅提供接口即可，输入1’b0
    input  [ 4:0]   reg_num,//无需实现功能，仅提供接口即可，输入5’b0
    output          ws_valid,//无需实现功能，仅提供接口即可
    output [31:0]   rf_rdata,//无需实现功能，仅提供接口即可
  output logic [31:0] debug_wb_pc,
  output logic [4:0] debug_wb_rf_wnum,
  output logic [31:0] debug_wb_rf_wdata,
  output logic [3:0] debug_wb_rf_we


    );
    logic clock;
    logic reset;
    logic full;
    logic deq_valid;
    logic [21:0] deq_op;
    logic [`FUNC_WIDTH-1:0] deq_func;
    logic debug0_valid;
    logic debug1_valid;
    logic [21:0] debug0_wb_op;
    logic [21:0] debug1_wb_op;
    logic [`FUNC_WIDTH-1:0] debug0_wb_func;
    logic [`FUNC_WIDTH-1:0] debug1_wb_func;
    logic [31:0] debug0_wb_pc;
    logic [31:0] debug1_wb_pc;
    logic [4:0] debug0_wb_rf_wnum;
    logic [4:0] debug1_wb_rf_wnum;
    logic [31:0] debug0_wb_rf_wdata;
    logic [31:0] debug1_wb_rf_wdata;
    logic debug0_wb_rf_wen;
    logic debug1_wb_rf_wen;

    assign clock = aclk;
    assign reset = ~aresetn;
    assign debug_wb_rf_we = {4{deq_valid}}; 

    CPU  CPU_inst (
      .clock(clock),
      .reset(reset),
      .intrpt(ext_int),

      .arid(arid),
      .araddr(araddr),
      .arlen(arlen),
      .arsize(arsize),
      .arburst(arburst),
      .arlock(arlock),
      .arcache(arcache),
      .arprot(arprot),
      .arvalid(arvalid),
      .arready(arready),
      .rid(rid),
      .rdata(rdata),
      .rresp(rresp),
      .rlast(rlast),
      .rvalid(rvalid),
      .rready(rready),
      .awid(awid),
      .awaddr(awaddr),
      .awlen(awlen),
      .awsize(awsize),
      .awburst(awburst),
      .awlock(awlock),
      .awcache(awcache),
      .awprot(awprot),
      .awvalid(awvalid),
      .awready(awready),
      .wid(wid),
      .wdata(wdata),
      .wstrb(wstrb),
      .wlast(wlast),
      .wvalid(wvalid),
      .wready(wready),
      .bid(bid),
      .bresp(bresp),
      .bvalid(bvalid),
      .bready(bready),

      .debug0_wb_pc(debug0_wb_pc),
      .debug1_wb_pc(debug1_wb_pc),
      .debug0_wb_rf_wnum(debug0_wb_rf_wnum),
      .debug1_wb_rf_wnum(debug1_wb_rf_wnum),
      .debug0_wb_rf_wdata(debug0_wb_rf_wdata),
      .debug1_wb_rf_wdata(debug1_wb_rf_wdata),
      .debug0_wb_rf_wen(debug0_wb_rf_wen),
      .debug1_wb_rf_wen(debug1_wb_rf_wen),
      .debug0_valid(debug0_valid),
      .debug1_valid(debug1_valid),
      .debug0_wb_op(debug0_wb_op),
      .debug1_wb_op(debug1_wb_op),
      .debug0_wb_func(debug0_wb_func),
      .debug1_wb_func(debug1_wb_func)
    );


  commit2_to_1  commit2_to_1_inst (
    .clk(clock),
    .rst(reset),
    .enq_0_valid(debug0_wb_rf_wen),
    .enq_1_valid(debug1_wb_rf_wen),
    .enq_0_rd(debug0_wb_rf_wnum),
    .enq_1_rd(debug1_wb_rf_wnum),
    .enq_0_wdata(debug0_wb_rf_wdata),
    .enq_1_wdata(debug1_wb_rf_wdata),
    .enq_0_pc(debug0_wb_pc),
    .enq_1_pc(debug1_wb_pc),

    .enq_0_op(debug0_wb_op),
    .enq_1_op(debug1_wb_op),
    .enq_0_func(debug0_wb_func),
    .enq_1_func(debug1_wb_func),
    .full(full),
    .deq_ready(1'b1),
    .deq_valid(deq_valid),
    .deq_rd(debug_wb_rf_wnum),
    .deq_wdata(debug_wb_rf_wdata),
    .deq_pc(debug_wb_pc),
    .deq_op(deq_op),
    .deq_func(deq_func)
  );
endmodule
