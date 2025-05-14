`define D_CACHE_LINE_NUM 256
`define D_CACHE_LINE_SIZE 4

module dcache (
  input  logic clk, rstn,
  input  logic valid,
  input  logic op,
  input  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index,//在miss信号恢复前
  input  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset,
  input  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag,
  input  logic [3:0] strb, //字节使能信号
  input  logic [31:0] wdata,
  input  logic cacop_en,
  input  logic uncache,
  input  logic refill_finish,
  input  logic replace_finish,
  input  logic [`D_CACHE_LINE_SIZE*32-1:0] axi_rdata,
  output logic [31:0] rdata,
  output logic [`D_CACHE_LINE_SIZE*32-1:0] axi_wdata,
  output logic rdata_valid,
  output logic read_willing,
  output logic write_willing,
  output logic miss //一定要注意cache miss的时序，不能让它从状态机的组合逻辑出来
);

  //请求信息缓存
  logic op_buf;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_buf;
  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset_buf;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_buf;
  logic [3:0] strb_buf;
  logic [31:0] wdata_buf;

  //tagV表信号
  logic [1:0] tagV_hit;
  logic tagV_write_en;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] tagV_write_addr;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] write_tag;

  //data表信号
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] data_table_index, data_table_write_index;
  logic data_table_wea;
  logic [31:0] data_table_write_data, data_table_dout;

  //use表信号
  logic way0_use;

  logic will_be_idle;//状态机下一个状态即将变为IDLE状态，意味着cache已完成上一个请求

  logic request_buffer_we;
  //用于将上个周期收到的请求保存一个阶段，以便确认现在的hit为0是否真的没hit
  logic request_buffer_we_buf;

  logic read_data_temp;

  assign hit = |tagV_hit;

  //时序：发现miss，在下一个周期传出miss信号，此时状态机变为REFILL/REPALCE，给转接桥发送读/写地址
  //miss信号用来阻塞CPU，当cache处理完目前的请求才会拉低miss
  always @(posedge clk) begin
    request_buffer_we_buf <= request_buffer_we;

    //miss逻辑
    if (! rstn) miss <= 1'b0;
    else if (miss) begin
      if (will_be_idle) miss <= 1'b0;
      else miss <= 1'b1;
    end
    else miss <= ~hit & request_buffer_we_buf;

    if (request_buffer_we_buf & hit) begin
      rdata_valid <= 1'b1;
      read_data <= read_data_temp;
    end
    else rdata_valid <= 1'b0;
  end

  //处理完请求之前，请求缓冲池的数据不允许变化
  assign request_buffer_we = valid & ~miss; 

  dcache_FSM  dcache_FSM_inst (
    .clk(clk),
    .rstn(rstn),
    .op(op),
    .valid(valid),
    .cacop_en(cacop_en),
    .uncache(uncache),
    .cacop_finish(cacop_finish),
    .refill_enable(refill_enable),
    .replace_enable(replace_enable),
    .hit(hit),
    .dirty(dirty),
    .read_willing(read_willing),
    .write_willing(write_willing),
    .will_be_idle(will_be_idle)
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
    .WIDTH(1+$clog2(`D_CACHE_LINE_NUM)+$clog2(`D_CACHE_LINE_SIZE)+32)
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
    .write_en(tagV_hit & {2{request_buffer_we_buf}}),
    .write_addr(index_buf),
    .read_addr(index_buf),
    .way0_use(way0_use)
  );

  tagV_table # (
    .WIDTH(33-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE)),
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

  assign data_table_index = |data_table_wea ? data_table_write_index : index;
  assign read_data_temp = tagV_hit[0] ? read_data_way0 : read_data_way1;

  data_table # (
    .DEPTH(D_CACHE_LINE_NUM),
    .WIDTH(32*`D_CACHE_LINE_SIZE)
  )
  data_table_inst (
    .clk(clk),
    .rstn(rstn),
    .write_en(data_table_wea),
    .write_addr(write_addr),
    .read_addr(data_table_index),
    .write_data(write_data),
    .strb(strb),
    .read_data_way0(read_data_way0),
    .read_data_way1(read_data_way1)
  );

endmodule