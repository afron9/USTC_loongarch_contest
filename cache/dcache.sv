`define D_CACHE_LINE_NUM 256
`define D_CACHE_LINE_SIZE 4

module dcache (
  input  logic clk, rstn,
  input  logic valid_infer,
  input  logic valid_sb,
  input  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_infer,
  input  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_sb,
  input  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_infer,
  input  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_sb,
  input  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset_infer,
  input  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset_sb,
  input  logic [3:0] strb_sb,
  input  logic [31:0] wdata,
  input  logic cacop_en_infer,
  input  logic cacop_en_sb,
  input  logic uncache_infer,
  input  logic uncache_sb,
  input  logic refill_enable,
  input  logic replace_enable,
  input  logic [`D_CACHE_LINE_SIZE*32-1:0] axi_rdata,//我希望转接桥能直接将数据组装好给我
  input  logic flush,
  input  logic commit,
  output logic [31:0] rdata,
  output logic [`D_CACHE_LINE_SIZE*32-1:0] axi_wdata,//我希望转接桥能自己拆分数据
  output logic [31:0] axi_write_addr,
  output logic [31:0] axi_read_addr,
  output logic read_willing,
  output logic write_willing,
  output logic miss //一定要注意cache miss的时序，不能让它从状态机的组合逻辑出来
);

  logic cacop_en_infer, cacop_en_commit, cacop_finish_infer, cacop_finish_commit;
  logic uncache_infer, uncache_commit, hit_infer, hit_commit, dirty_infer, dirty_commit;
  logic read_willing_infer, read_willing_commit, write_willing_infer, write_willing_commit;
  logic clear_miss_infer, clear_miss_commit;
  logic [2:0] index_sel_infer, index_sel_commit;
  logic bram_enable_infer;
  logic reserved_time_infer, reserved_time_commit;
  logic refill_enable_infer, refill_enable_commit, replace_enable_infer, replace_enable_commit;

  miss_arbitrate # (
    .WIDTH(32*`D_CACHE_LINE_SIZE)
  )
  miss_arbitrate_inst (
    .read_willing_infer(read_willing_infer),
    .read_willing_commit(read_willing_commit),
    .write_willing_infer(write_willing_infer),
    .write_willing_commit(write_willing_commit),
    .addr_infer(addr_infer),
    .addr_commit(addr_commit),
    .refill_enable(refill_enable),
    .replace_enable(replace_enable),
    .axi_wdata_infer(axi_wdata_infer),
    .axi_wdata_commit(axi_wdata_commit),
    .read_willing(read_willing),
    .write_willing(write_willing),
    .write_addr(write_addr),
    .read_addr(read_addr),
    .refill_enable_infer(refill_enable_infer),
    .refill_enable_commit(refill_enable_commit),
    .replace_enable_infer(replace_enable_infer),
    .replace_enable_commit(replace_enable_commit),
    .axi_wdata(axi_wdata)
  );

  assign uncache_infer = uncache & ~op; //读操作
  assign uncache_commit = uncache & op; //写操作

  dcache_FSM  dcache_FSM_for_infer (
    .clk(clk),
    .rstn(rstn),
    .valid(valid),
    .cacop_en(cacop_en_infer),
    .uncache(uncache),
    .cacop_finish(cacop_finish_infer),
    .refill_enable(refill_enable_infer),
    .replace_enable(replace_enable_infer),
    .hit(hit_infer),
    .dirty(dirty_infer),
    .read_willing(read_willing_infer),
    .write_willing(write_willing_infer),
    .clear_miss(clear_miss_infer),
    .index_sel(index_sel_infer),
    .reserved_time(reserved_time_infer),
    .read_enable(bram_enable_infer)
  );

  dcache_FSM  dcache_FSM_for_commit (
    .clk(clk),
    .rstn(rstn),
    .valid(valid),
    .cacop_en(cacop_en_commit),
    .uncache(uncache),
    .cacop_finish(cacop_finish_commit),
    .refill_enable(refill_enable_commit),
    .replace_enable(replace_enable_commit),
    .hit(hit_commit),
    .dirty(dirty_commit),
    .read_willing(read_willing_commit),
    .write_willing(write_willing_commit),
    .clear_miss(clear_miss_commit),
    .index_sel(index_sel_commit),
    .reserved_time(reserved_time_commit)
  );

  logic miss_infer, miss_commit;

  always @(posedge clk) begin
    if (! rstn) miss_infer <= 1'b0;
    else if (miss_infer & clear_miss_infer) miss_infer <= 1'b0;
    else miss_infer <= ~hit & request_buffer_we_buf;

    if (! rstn) miss_commit <= 1'b0;
    else if (miss_commit & clear_miss_commit) miss_commit <= 1'b0;
    else miss_commit <= ~hit_commit & request_buffer_we_buf;
  end
  
  logic uncache_buf1_infer, uncache_buf2_infer, uncache_buf1_commit, uncache_buf2_commit;
  logic valid_infer, valid_commit, valid_buf1_infer, valid_buf1_commit;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_buf1_infer, index_buf2_infer, index_buf1_commit, index_buf2_commit;
  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset_buf1_infer, offset_buf2_infer, offset_buf1_commit, offset_buf2_commit;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_buf1_infer, tag_buf1_commit;
  logic [3:0] strb_buf1_infer, strb_buf2_infer, strb_buf1_commit, strb_buf2_commit;
  logic [31:0] wdata_commit, wdata_buf1_commit, wdata_buf2_commit;
  logic cacop_en_buf1_infer, cacop_en_buf1_commit;

  //缓存CPU发来的请求信息
  register # (
    .WIDTH(1+32+1+1)
  )
  request_buffer_1_infer (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_infer),
    .din({valid_infer, index_infer, offset_infer, tag_infer, uncache_infer, cacop_en_infer}),
    .dout({valid_buf1_infer, index_buf1_infer, offset_buf1_infer, tag_buf1_infer, uncache_buf1_infer, cacop_en_buf1_commit})
  );

  //缓存CPU发来的请求信息
  register # (
    .WIDTH(1+32+32+4+1+1)
  )
  request_buffer_1_commit (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_commit),
    .din({valid_commit, index_commit, offset_commit, tag_commit, wdata_commit, strb_commit, uncache_commit, cacop_en_commit}),
    .dout({valid_buf1_commit, index_buf1_commit, offset_buf1_commit, tag_buf1_commit, wdata_buf1, strb_buf1_commit, uncache_buf1_commit, cacop_en_buf1_commit})
  );

  //这里记录上上个周期的请求信息，为了得到miss时需要写入cache的地址，但是如果是uncache请求就不需要写入
  register # (
    .WIDTH($clog2(`D_CACHE_LINE_NUM)+$clog2(`D_CACHE_LINE_SIZE)+1)
  )
  request_buffer_2_infer (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_infer),
    .din({index_buf1_infer, offset_buf1_infer, uncache_buf1_infer}),
    .dout({index_buf2_infer, offset_buf2_infer, uncache_buf2_infer})
  );

  register # (
    .WIDTH($clog2(`D_CACHE_LINE_NUM)+$clog2(`D_CACHE_LINE_SIZE)+32+4+1)
  )
  request_buffer_2_commit (
    .clk(clk),
    .rstn(rstn),
    .we(~miss_commit),
    .din({index_buf1_commit, offset_buf1_commit, wdata_buf1_commit, strb_buf1_commit, uncache_buf1_commit}),
    .dout({index_buf2_commit, offset_buf2_commit, wdata_buf2_commit, strb_buf2_commit, uncache_buf2_commit})
  );

  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_sel_value_infer, index_sel_value_commit;
  logic [3:0] strb_sel_value_infer, strb_sel_value_commit;
  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset_sel_value_infer, offset_sel_value_commit;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_sel_value_infer, tag_sel_value_commit;
  logic commit_write_en;

  always @(*) begin
    if (index_sel_infer[0]) begin
      index_sel_value_infer = index_infer;
      strb_sel_value_infer = strb_infer;
      offset_sel_value_infer = offset_infer;
      tag_sel_value_infer = tag_infer;
    end
    else if (index_sel_infer[1]) begin
      index_sel_value_infer = index_buf1_infer;
      strb_sel_value_infer = strb_buf1_infer;
      offset_sel_value_infer = offset_buf1_infer;
      tag_sel_value_infer = tag_buf1_infer;
    end
    else begin
      index_sel_value_infer = index_buf2_infer;
      strb_sel_value_infer = strb_buf2_infer;
      offset_sel_value_infer = offset_buf2_infer;
      tag_sel_value_infer = tag_buf2_infer;
    end

    if (index_sel_commit[0]) begin
      index_sel_value_commit = index_commit;
      strb_sel_value_commit = strb_commit;
      offset_sel_value_commit = offset_commit;
      tag_sel_value_commit = tag_commit;
      commit_write_en = valid_commit & ~miss_commit & ~uncache_commit;
      commit_write_data = wdata_commit;
    end
    else if (index_sel_commit[1]) begin
      index_sel_value_commit = index_buf1_commit;
      strb_sel_value_commit = strb_buf1_commit;
      offset_sel_value_commit = offset_buf1_commit;
      tag_sel_value_commit = tag_buf1_commit;
      commit_write_en = valid_buf1_commit & ~uncache_buf1_commit;
      commit_write_data = wdata_buf1_commit;
    end
    else begin
      index_sel_value_commit = index_buf2_commit;
      strb_sel_value_commit = strb_buf2_commit;
      offset_sel_value_commit = offset_buf2_commit;
      tag_sel_value_commit = tag_buf2_commit;
      commit_write_en = ~uncache_buf2_commit;
      commit_write_data = axi_rdata;
    end
  end

  logic [31:0] read_data_way0, read_data_way1;

  data_table # (
    .DEPTH(`D_CACHE_LINE_NUM),
    .WIDTH(`D_CACHE_LINE_SIZE * 32)
  )
  data_table_inst (
    .clk(clk),
    .infer_write_en(index_sel_infer[2]&~uncache_buf2_infer),
    .commit_write_en(commit_write_en),
    .en_infer(bram_enable_infer),
    .en_commit(commit_write_en),
    .infer_addr(index_sel_value_infer),
    .infer_offset(offset_sel_value_infer),
    .infer_write_data(axi_rdata),
    .infer_strb(strb_sel_value_infer),
    .commit_addr(index_sel_value_commit),
    .commit_offset(offset_sel_value_commit),
    .commit_write_data(commit_write_data),
    .commit_strb(commit_strb),
    .read_data_way0(read_data_way0),
    .read_data_way1(read_data_way1)
  );


endmodule