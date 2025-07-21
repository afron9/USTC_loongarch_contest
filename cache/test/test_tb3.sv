module test_tb (
);

// --- Parameter Definitions ---
  parameter CLK_PERIOD      = 10;
  
  // --- Precise Instruction Encodings ---
  localparam CODE_ST_B  = 14'b00000000000001;
  localparam CODE_ST_H  = 14'b00000000000011;
  localparam CODE_ST_W  = 14'b00000000001111;
  localparam CODE_LD_B  = 14'b00000000100000;
  localparam CODE_LD_H  = 14'b00000001100000;
  localparam CODE_LD_W  = 14'b00000111100000;

initial begin clk = 0; forever #(CLK_PERIOD / 2) clk = ~clk; end

logic [31:0] wdata, axi_rdata, axi_wdata;
logic clk, rstn;
logic valid_d, valid_i;
logic [13:0] code;
logic [31:0] addr_d, addr_i;
logic commit, refill_enable_d, replace_enable_d, refill_enable_i;
logic [127:0] axi_rdata_d, axi_wdata_d;
logic [511:0] axi_rdata_i, axi_wdata_i;
logic [31:0] axi_write_addr_d, axi_read_addr_d, axi_write_addr_i, axi_read_addr_i;
logic [31:0] rdata, instr1, instr2, instr3, instr4;
logic read_willing_d, read_willing_i, write_willing, miss_d, miss_i;
logic rdata_valid, instr_valid, arvalid, arready, rvalid, rready, awvalid, awready, wvalid, wready, bvalid, bready, i_arready, d_arready;
logic [2:0] d_rsize, d_wsize, awsize, arsize;
logic [7:0] d_rlen, d_wlen, i_rlen, arlen, awlen;
logic [3:0] d_wstrb, wstrb;
logic [3:0] arid, awid, rid, bid;
logic [31:0] araddr, awaddr;
logic [1:0] arburst, awburst, rresp, bresp, arlock, awlock;
logic [3:0] arcache, awcache;
logic [2:0] arprot, awprot;
logic [19:0] tag_buf1_infer, ptag_buf1;

dcache_top  dcache_top_inst (
  .clk(clk),.rstn(rstn),.code(code),.valid(valid_d),.addr(addr_d),.flush(1'b0),.wdata(wdata),.commit(commit),
  .cacop_code(2'b00),.refill_enable(refill_enable_d),.replace_enable(replace_enable_d),.axi_rdata(axi_rdata_d),.rob_idx_in(3'b0),
  .rob_offset_in(14'b0),.rob_idx_lookup(3'b0),.rob_offset_lookup(14'b0),.uncache_load_is_latest(1'b1),.axi_wdata(axi_wdata_d),
  .axi_write_addr(axi_write_addr_d),.axi_read_addr(axi_read_addr_d),.rdata(rdata),.read_willing(read_willing_d),.write_willing(write_willing_d),
  .rdata_valid(rdata_valid),.miss0(miss_d),.miss1(),.mem_exception(),.enq_ready(),.handling_cacop(),.replay_uncache_load(),.valid_buf2_sb(),
  .d_rsize(d_rsize),.d_rlen(d_rlen),.d_wsize(d_wsize),.d_wlen(d_wlen),.d_wstrb(d_wstrb),.lower_read_willing(d_arready),
  .lower_write_willing(awready),.tag_buf1_infer(tag_buf1_infer),.ptag_buf1_infer(tag_buf1_infer),.uncache_buf1_infer(1'b0)
);

icache # (
  .I_CACHE_LINE_NUM(64),
  .I_CACHE_LINE_SIZE(4)
)
icache_inst (
  .clk(clk),.rstn(rstn),.valid(valid_i),.addr(addr_i),.flush(1'b0),.stall(1'b0),.axi_rdata(axi_rdata_i),.cacop_en(1'b0),.cacop_code(2'b00),
  .refill_enable(refill_enable_i),.instr1(instr1),.instr2(instr2),.instr3(instr3),.instr4(instr4),.instr_valid(instr_valid),
  .read_willing(read_willing_i),.axi_write_addr(axi_write_addr_i),.axi_read_addr(axi_read_addr_i),.axi_wdata(axi_wdata_i),
  .handling_cacop(),.miss0(miss_i),.miss1(),.miss2(),.miss3(),.miss4(),.i_rlen(i_rlen),.lower_read_willing(i_arready),.ptag_buf1(ptag_buf1),.vtag_buf1(ptag_buf1),
  .uncache(1'b0)
);

axi_arbitrate  axi_arbitrate_inst (
  .clk(clk),.rstn(rstn),.i_read_willing(read_willing_i),.i_raddr(axi_read_addr_i),.i_rdata(axi_rdata_i),.i_refill_enable(refill_enable_i),
  .i_rlen(i_rlen),.d_read_willing(read_willing_d),.d_raddr(axi_read_addr_d),.d_rdata(axi_rdata_d),.d_refill_enable(refill_enable_d),
  .d_rsize(d_rsize),.d_rlen(d_rlen),.d_write_willing(write_willing_d),.d_waddr(axi_write_addr_d),.d_wdata(axi_wdata_d),
  .d_wlen(d_wlen),.d_wsize(d_wsize),.d_wstrb(d_wstrb),.d_replace_enable(replace_enable_d),.arid(arid),.araddr(araddr),.arlen(arlen),.arsize(arsize),
  .arburst(arburst),.arlock(arlock),.arcache(arcache),.arprot(arprot),.arvalid(arvalid),.arready(arready),.rid(rid),.rdata(axi_rdata),.rresp(rresp),
  .rlast(rlast),.rvalid(rvalid),.rready(rready),.awid(awid),.awaddr(awaddr),.awlen(awlen),.awsize(awsize),.awburst(awburst),.awlock(awlock),
  .awcache(awcache),.awprot(awprot),.awvalid(awvalid),.awready(awready),.wid(wid),.wdata(axi_wdata),.wstrb(wstrb),.wlast(wlast),.wvalid(wvalid),
  .wready(wready),.bid(bid),.bresp(bresp),.bvalid(bvalid),.bready(bready),.i_arready(i_arready),.d_arready(d_arready)
);

blk_mem_gen_0 your_instance_name (
  .rsta_busy(),.rstb_busy(),.s_aclk(clk),.s_aresetn(rstn),.s_axi_awid(awid),.s_axi_awaddr(awaddr),.s_axi_awlen(awlen),.s_axi_awsize(awsize),
  .s_axi_awburst(awburst),.s_axi_awvalid(awvalid),.s_axi_awready(awready),.s_axi_wdata(axi_wdata),.s_axi_wstrb(wstrb),.s_axi_wlast(wlast),
  .s_axi_wvalid(wvalid),.s_axi_wready(wready),.s_axi_bid(bid),.s_axi_bresp(bresp),.s_axi_bvalid(bvalid),.s_axi_bready(bready),
  .s_axi_arid(arid),.s_axi_araddr(araddr),.s_axi_arlen(arlen),.s_axi_arsize(arsize),.s_axi_arburst(arburst),.s_axi_arvalid(arvalid),
  .s_axi_arready(arready),.s_axi_rid(rid),.s_axi_rdata(axi_rdata),.s_axi_rresp(rresp),.s_axi_rlast(rlast),.s_axi_rvalid(rvalid),
  .s_axi_rready(rready)
);

initial begin
  rstn <= 1'b0;
  wdata <= 32'h0000_00ff;
  valid_d <= 1'b0;
  valid_i <= 1'b0;
  commit <= 1'b0;
  code <= CODE_ST_B;
  addr_d <= 32'h0000_0100;
  addr_i <= 32'h0000_1000;
  repeat (30) @ (posedge clk);
  rstn <= 1'b1;
  @ (posedge clk);
  @ (posedge clk);
  commit <= 1'b0;
  valid_d <= 1'b1;
  addr_d <= 32'h0000_0100;
  code <= CODE_ST_B;
  wdata <= 32'h0000_000a;
  valid_i <= 1'b0;
  addr_i <= 32'h0000_1000;
  @ (posedge clk);
  commit <= 1'b0;
  valid_d <= 1'b1;
  addr_d <= 32'h0000_0101;
  code <= CODE_ST_B;
  wdata <= 32'h0000_000b;
  valid_i <= 1'b0;
  addr_i <= 32'h0000_1010;
  @ (posedge clk);
  commit <= 1'b0;
  valid_d <= 1'b1;
  addr_d <= 32'h0000_0102;
  code <= CODE_ST_B;
  wdata <= 32'h0000_000c;
  valid_i <= 1'b0;
  addr_i <= 32'h0000_1020;
  @ (posedge clk);
  commit <= 1'b1;
  valid_d <= 1'b1;
  addr_d <= 32'h0000_0103;
  code <= CODE_ST_B;
  wdata <= 32'h0000_000d;
  valid_i <= 1'b0;
  addr_i = 32'h0000_1030;
  @ (posedge clk);
  commit <= 1'b1;
  valid_d <= 1'b1;
  addr_d <= 32'h0000_0100;
  code <= CODE_LD_W;
  wdata <= 32'h0000_000e;
  valid_i <= 1'b0;
  addr_i <= 32'h0000_1040;
  @ (posedge clk);
  commit <= 1'b0;
  valid_d <= 1'b0;
  repeat (10) @ (posedge clk);
  commit <= 1'b1;
  @ (posedge clk);
  commit <= 1'b1;
  @ (posedge clk);
  commit <= 1'b0;
  repeat (10) @ (posedge clk);
  valid_d <= 1'b1;
  addr_d <= 32'h0000_0100;
  code <= CODE_LD_H;
  @ (posedge clk);
  addr_d <= 32'h0000_0102;
  valid_d <= 1'b1;
  code <= CODE_LD_H;
end
  
endmodule