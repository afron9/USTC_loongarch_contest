`define D_CACHE_LINE_NUM 256
`define D_CACHE_LINE_SIZE 4

module dcache (
  input  logic clk, rstn,
  input  logic valid,
  input  logic op,
  input  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index,
  input  logic [$clog2(`D_CACHE_LINE_SIZE)+1:0] offset,
  input  logic [29-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag,
  input  logic [3:0] strb, //字节使能信号
  input  logic [31:0] wdata,
  input  logic cacop_en,
  input  logic uncache,
  output logic [31:0] rdata,
  output logic data_ok, //该次请求的数据传输OK，读：数据返回；写：数据写入完成
  output logic addr_ok //该次请求的地址传输OK，读：地址被接收；写：地址和数据被接收
);

  //请求信息缓存
  logic op_buf;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_buf;
  logic [$clog2(`D_CACHE_LINE_SIZE)+1:0] offset_buf;
  logic [29-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_buf;
  logic [3:0] strb_buf;
  logic [31:0] wdata_buf;

  //axi
  logic arready, awready, rready, wready, arvalid, awvalid, rvalid, wvalid;
  logic rlast, wlast;
  logic [3:0] awlen, arlen;
  logic [2:0] awsize, arsize;
  logic [31:0] axi_read_data, axi_write_data;

  //tagV表信号
  logic [1:0] tagV_hit;
  logic tagV_write_en;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] tagV_write_addr;
  logic [29-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] write_tag;

  //data表信号
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] data_table_index, data_table_write_index;
  logic data_table_wea;
  logic [31:0] data_table_write_data, data_table_dout;

  //use表信号
  logic [1:0] use_table_write_en, use_table_read_en;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] use_table_write_addr, use_table_read_addr;
  logic use_table_write_data, use_table_read_data;

  logic request_buffer_we;

  assign hit = |tagV_hit;

  assign request_buffer_we = valid & data_ok; //阻塞式cache

  dcache_FSM  dcache_FSM_inst (
    .clk(clk),
    .rstn(rstn),
    .read_req(read_req),
    .write_req(write_req),
    .addr(addr),
    .write_data(write_data),
    .cacop_en(cacop_en),
    .uncache(uncache),
    .arready(arready),
    .awready(awready),
    .rvalid(rvalid),
    .wready(wready),
    .cacop_finish(cacop_finish),
    .refill_finish(refill_finish),
    .replace_finish(replace_finish),
    .hit(hit),
    .dirty(dirty),
    .arvalid(arvalid),
    .awvalid(awvalid),
    .rready(rready),
    .wvalid(wvalid),
    .read_data(read_data),
    .data_ok(data_ok),
    .addr_ok(addr_ok)
  );

  //缓存CPU发来的请求信息
  register # (
    .WIDTH(1+32+32+4)
  )
  request_buffer (
    .clk(clk),
    .rstn(rstn),
    .we(request_buffer_we),//阻塞式cache
    .din({op, index, offset, tag, wdata, strb}),
    .dout({op_buf, index_buf, offset_buf, tag_buf, wdata_buf, strb_buf})
  );

  register # (
    .WIDTH(1+$clog2(`D_CACHE_LINE_NUM)+$clog2(`D_CACHE_LINE_SIZE)+2+32)
  )
  write_buffer (
    .clk(clk),
    .rstn(rstn),
    .we(write_buffer_we),
    .din({write_way, write_index, write_offset, write_data}),
    .dout({write_way_buf, write_index_buf, write_offset_buf, write_data_buf})
  )

  //脏位表
  dirty_table # (
    .DEPTH(`D_CACHE_LINE_NUM)
  )
  dirty_table (
    .clk(clk),
    .rstn(rstn),
    .write_en(write_en),
    .read_en(read_en),
    .write_addr(write_addr),
    .read_addr(read_addr),
    .write_data(write_data),
    .read_data(read_data)
  );

  //使用位表
  use_table # (
    .DEPTH(`D_CACHE_LINE_NUM)
  )
  use_table (
    .clk(clk),
    .rstn(rstn),
    .write_en(use_table_write_en),
    .write_addr(use_table_write_addr),
    .read_addr(use_table_read_addr),
    .read_data(use_table_read_data)
  );

  tagV_table # (
    .WIDTH(31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE)),
    .DEPTH(D_CACHE_LINE_NUM)
  )
  tagV_table_inst (
    .clk(clk),
    .index(index),
    .read_tag(tag_buf),
    .write_addr(tagV_write_index),
    .write_tag(write_tag),
    .write_en(write_en),
    .hit(tagV_hit)
  );

  assign data_table_index = data_table_wea ? index : data_table_write_index;

  //data表
  bram # (
    .RAM_WIDTH(32),
    .RAM_DEPTH(D_CACHE_LINE_NUM)
  )
  data_table (
    .addra(data_table_index),
    .dina(data_table_write_data),
    .clka(clk),
    .wea(data_table_wea),
    .douta(data_table_dout)
  );

endmodule