`timescale 1ns / 1ps
module axi_arbitrate (
  input  logic         clk,
  input  logic         rstn,
  //from icache
  input  logic         i_read_willing,
  input  logic [31:0]  i_raddr,
  output logic [511:0] i_rdata,
  output logic         i_refill_enable,
  input  logic [7:0]   i_rlen,
  output logic         i_arready,
  //from dcache
  //读请求
  input  logic         d_read_willing,
  input  logic [31:0]  d_raddr,
  output logic [127:0] d_rdata,
  output logic         d_refill_enable,
  input  logic [2:0]   d_rsize,
  input  logic [7:0]   d_rlen,
  output logic         d_arready,
  //写请求
  input  logic         d_write_willing,
  input  logic [31:0]  d_waddr,
  input  logic [127:0] d_wdata,
  input  logic [7:0]   d_wlen,//一般是D_CACHE_LINE_SIZE-1，如果是强序非缓存才会发生改变
  input  logic [2:0]   d_wsize,//正常情况都是32，如果是强序非缓存才会改变
  input  logic [3:0]   d_wstrb,//一般是4'b1111，如果是强序非缓存才会改变
  output logic         d_replace_enable,
  //from AXI
  //读地址通道
  output logic [3:0]   arid,
  output logic [31:0]  araddr,
  output logic [7:0]   arlen,
  output logic [2:0]   arsize,
  output logic [1:0]   arburst,
  output logic [1:0]   arlock,
  output logic [3:0]   arcache,
  output logic [2:0]   arprot,
  output logic         arvalid,
  input  logic         arready,
  //读数据通道
  input  logic [3:0]   rid,
  input  logic [31:0]  rdata,
  input  logic [1:0]   rresp,
  input  logic         rlast,
  input  logic         rvalid,
  output logic         rready,
  //写地址通道
  output logic [3:0]   awid,
  output logic [31:0]  awaddr,
  output logic [7:0]   awlen,
  output logic [2:0]   awsize,
  output logic [1:0]   awburst,
  output logic [1:0]   awlock,
  output logic [3:0]   awcache,
  output logic [2:0]   awprot,
  output logic         awvalid,
  input  logic         awready,
  //写数据通道
  output logic [3:0]   wid,
  output logic [31:0]  wdata,
  output logic [3:0]   wstrb,
  output logic         wlast,
  output logic         wvalid,
  input  logic         wready,
  //写响应通道
  input  logic [3:0]   bid,
  input  logic [1:0]   bresp,
  input  logic         bvalid,
  output logic         bready
);

  //有一些信号的值是固定的
  assign arid = 4'b1;
  assign arburst = 2'b1;
  assign arlock = 2'b0;
  assign arcache = 4'b0;
  assign arprot = 3'b0;
  assign awid = 4'b1;
  assign awburst = 2'b1;
  assign awlock = 2'b0;
  assign awcache = 4'b0;
  assign awprot = 3'b0;
  assign wid = 4'b1;

  axi_read_fsm  axi_read_fsm_inst (
    .clk(clk),
    .rstn(rstn),
    .i_read_willing(i_read_willing),
    .i_raddr(i_raddr),
    .i_rdata(i_rdata),
    .i_refill_enable(i_refill_enable),
    .i_rlen(i_rlen),
    .i_arready(i_arready),
    .d_read_willing(d_read_willing),
    .d_raddr(d_raddr),
    .d_rdata(d_rdata),
    .d_refill_enable(d_refill_enable),
    .d_rsize(d_rsize),
    .d_rlen(d_rlen),
    .d_arready(d_arready),
    .araddr(araddr),
    .arvalid(arvalid),
    .arready(arready),
    .arlen(arlen),
    .arsize(arsize),
    .rdata(rdata),
    .rvalid(rvalid),
    .rready(rready),
    .rlast(rlast)
  );

  assign awlen = d_wlen;
  assign awsize = d_wsize;
  assign wstrb = d_wstrb;
  assign awaddr = d_waddr;

  axi_write_fsm  axi_write_fsm_inst (
    .clk(clk),
    .rstn(rstn),
    .d_write_willing(d_write_willing),
    .d_wdata(d_wdata),
    .d_wlen(d_wlen),
    .d_replace_enable(d_replace_enable),
    .awvalid(awvalid),
    .awready(awready),
    .wdata(wdata),
    .wvalid(wvalid),
    .wready(wready),
    .wlast(wlast),
    .bvalid(bvalid),
    .bready(bready)
  );

endmodule