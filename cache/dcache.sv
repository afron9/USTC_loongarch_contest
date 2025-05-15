`define D_CACHE_LINE_NUM 256
`define D_CACHE_LINE_SIZE 4

module dcache (
  input  logic clk, rstn,
  input  logic valid,//一次请求valid只能维持一个周期！（否则按照目前代码逻辑无法处理假hit）
  input  logic op,//操作类型，0表示读，1表示写
  input  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index,
  input  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset,
  input  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag,
  input  logic [3:0] strb, //字节使能信号
  input  logic [31:0] wdata,
  input  logic cacop_en,
  input  logic uncache,
  input  logic refill_enable,
  input  logic replace_enable,
  input  logic [`D_CACHE_LINE_SIZE*32-1:0] axi_rdata,//我希望转接桥能直接将数据组装好给我
  input  logic axi_rdata_valid,
  output logic [31:0] rdata,
  output logic [`D_CACHE_LINE_SIZE*32-1:0] axi_wdata,//我希望转接桥能自己拆分数据
  output logic [31:0] axi_write_addr,
  output logic [31:0] axi_read_addr,
  output logic rdata_valid,
  output logic read_willing,
  output logic write_willing,
  output logic miss, //一定要注意cache miss的时序，不能让它从状态机的组合逻辑出来
  output logic busy
);

  //请求信息缓存
  logic op_buf, uncache_buf;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] index_buf;
  logic [$clog2(`D_CACHE_LINE_SIZE)-1:0] offset_buf;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] tag_buf;
  logic [3:0] strb_buf;
  logic [31:0] wdata_buf;

  //tagV表信号
  logic [1:0] tagV_hit;
  logic tagV_write_en, tagV_valid;
  logic [$clog2(`D_CACHE_LINE_NUM)-1:0] tagV_write_addr;
  logic [32-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] write_tagV;
  logic [31-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE):0] output_tag;

  //data表信号
  logic [1:0] data_table_write_en;
  logic [31:0] data_table_write_data;

  //use表信号
  logic way0_use;
  logic [1:0] direct_write_en;
  logic [1:0] use_table_write_en;

  //脏位表信号
  logic [1:0] dirty_table_write_en;
  logic dirty_table_write_data;

  logic will_be_idle;//状态机下一个状态即将变为IDLE状态，意味着cache已完成上一个请求

  logic request_buffer_we;
  //用于将上个周期收到的请求保存一个阶段，以便确认现在的hit为0是否真的没hit
  logic request_buffer_we_buf;

  logic [`D_CACHE_LINE_SIZE*32-1:0] read_data_temp;

  //处理完请求之前，请求缓冲池的数据不允许变化
  assign request_buffer_we = valid & ~miss; 

  assign hit = |tagV_hit;

  assign axi_write_addr = {output_tag, index_buf, {clog2(`D_CACHE_LINE_SIZE){1'b0}}};

  assign busy = request_buffer_we_buf;

  assign axi_read_addr = {tag_buf, index_buf, {clog2(`D_CACHE_LINE_SIZE){1'b0}}};

  //时序：发现miss，在下一个周期传出miss信号，此时状态机变为REFILL/REPALCE，给转接桥发送读/写地址
  //miss信号用来阻塞CPU，当cache处理完目前的请求才会拉低miss
  always @(posedge clk) begin
    rdata_valid <= 1'b0;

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
      rdata <= read_data_temp;
    end
    else rdata_valid <= 1'b0;
    if (axi_rdata_valid) begin
      rdata_valid <= 1'b1;
      rdata <= axi_rdata_temp[31:0];
    end
  end

  assign axi_rdata_temp = axi_rdata >> {offset_buf, 5'b00000};

  dcache_FSM  dcache_FSM_inst (
    .clk(clk),
    .rstn(rstn),
    .op(op),
    .valid(request_buffer_we_buf),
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
    .WIDTH(1+32+32+4+1)
  )
  request_buffer (
    .clk(clk),
    .rstn(rstn),
    .we(request_buffer_we),//阻塞式cache
    .din({op, index, offset, tag, wdata, strb, uncache}),
    .dout({op_buf, index_buf, offset_buf, tag_buf, wdata_buf, strb_buf, uncache_buf})
  );

  assign dirty_table_write_en = ({2{op_buf}} & direct_write_en) | {2{axi_rdata_valid}} & ~uncache_buf;
  assign dirty_table_write_data = (hit & request_buffer_we_buf) ? 1'b1 : 1'b0;

  //脏位表
  dirty_table # (
    .DEPTH(`D_CACHE_LINE_NUM)
  )
  dirty_table (
    .clk(clk),
    .rstn(rstn),
    .write_en(dirty_table_write_en),
    .read_en(way0_use),
    .write_addr(index_buf),
    .read_addr(index_buf),
    .write_data(dirty_table_write_data),
    .read_data(dirty)
  );

  assign direct_write_en = tagV_hit & {2{request_buffer_we_buf}};
  assign use_table_write_en = (direct_write_en | ({2{axi_rdata_valid}} & {way0_use, ~way0_use})) & ~uncache_buf;
  //当axi_rdata_valid为1时，这时转接桥会同时发来数据，此时需要将use位反转

  //使用位表
  use_table # (
    .DEPTH(`D_CACHE_LINE_NUM)
  )
  use_table (
    .clk(clk),
    .rstn(rstn),
    .write_en(use_table_write_en),
    .write_addr(index_buf),
    .read_addr(index_buf),
    .way0_use(way0_use)
  );

  assign tagV_write_en = ({2{axi_rdata_valid}} & {way0_use, ~way0_use}) & ~uncache_buf;
  assign write_tagV = {tag_buf, 1'b1};

  tagV_table # (
    .WIDTH(33-$clog2(`D_CACHE_LINE_NUM)-$clog2(`D_CACHE_LINE_SIZE)),
    .DEPTH(D_CACHE_LINE_NUM)
  )
  tagV_table_inst (
    .clk(clk),
    .index(index),
    .read_tag(tag_buf),
    .write_addr(tagV_write_index),
    .write_tagV(write_tagV),
    .write_en(tagV_write_en),
    .output_tag(output_tag),
    .hit(tagV_hit)
  );

  assign read_data_temp = tagV_hit[0] ? read_data_way0 : read_data_way1;
  //uncache情况下不允许写入任何表
  assign data_table_write_en = (({2{op_buf}} & direct_write_en) | ({2{axi_rdata_valid}} & {~way0_use, way0_use})) & {2{~uncache_buf}};
  assign data_table_write_data = axi_rdata_valid ? axi_rdata : wdata_buf;

  data_table # (
    .DEPTH(D_CACHE_LINE_NUM),
    .WIDTH(32*`D_CACHE_LINE_SIZE)
  )
  data_table_inst (
    .clk(clk),
    .rstn(rstn),
    .write_en(data_table_write_en),
    .write_addr(index_buf),
    .read_addr(index),
    .write_data(data_table_write_data),
    .strb(strb),
    .read_data_way0(read_data_way0),
    .read_data_way1(read_data_way1)
  );

  assign axi_wdata = uncache_buf ? wdata_buf : (way0_use ? read_data_way1 : read_data_way0);

endmodule