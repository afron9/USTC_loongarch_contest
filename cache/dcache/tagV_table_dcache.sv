module tagV_table_dcache #(
  parameter WIDTH = 32,
  parameter DEPTH = 256
) (
  input  logic                     clk,
  input  logic [1:0]               infer_write_en,
  input  logic [1:0]               commit_write_en,
  input  logic                     en_infer,
  input  logic                     en_commit,
  input  logic [$clog2(DEPTH)-1:0] infer_addr,
  input  logic [WIDTH-1:0]         infer_write_data,
  input  logic [WIDTH-2:0]         infer_read_tag,
  input  logic [$clog2(DEPTH)-1:0] commit_addr,
  input  logic [WIDTH-1:0]         commit_write_data,
  input  logic [WIDTH-2:0]         commit_read_tag,
  input  logic                     cacop_operate_only_tag,
  input  logic                     cacop_operate_only_valid,
  output logic [1:0]               infer_hit,
  output logic [1:0]               commit_hit,
  output logic [WIDTH-2:0]         infer_douta_tag_way0,
  output logic [WIDTH-2:0]         infer_douta_tag_way1,
  output logic [WIDTH-2:0]         commit_douta_tag_way0,
  output logic [WIDTH-2:0]         commit_douta_tag_way1
);

//约定第0位为有效位，其余位为tag

  logic [WIDTH-1:0] infer_douta_way0, infer_douta_way1, commit_douta_way0, commit_douta_way1;

  assign infer_douta_tag_way0 = infer_douta_way0[WIDTH-1:1];
  assign infer_douta_tag_way1 = infer_douta_way1[WIDTH-1:1];
  assign commit_douta_tag_way0 = commit_douta_way0[WIDTH-1:1];
  assign commit_douta_tag_way1 = commit_douta_way1[WIDTH-1:1];

  assign infer_hit[0] = (infer_read_tag == infer_douta_tag_way0) && infer_douta_way0[0];
  assign infer_hit[1] = (infer_read_tag == infer_douta_tag_way1) && infer_douta_way1[0];
  assign commit_hit[0] = (commit_read_tag == commit_douta_tag_way0) && commit_douta_way0[0];
  assign commit_hit[1] = (commit_read_tag == commit_douta_tag_way1) && commit_douta_way1[0];

  tagV_bram_dcache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  tagV_bram_way0 (
    .addra(infer_addr),
    .addrb(commit_addr),
    .dina(infer_write_data),
    .dinb(commit_write_data),
    .clka(clk),
    .wea(infer_write_en[0]),
    .web(commit_write_en[0]),
    .ena(en_infer),
    .enb(en_commit),
    .cacop_operate_only_valid(cacop_operate_only_valid),
    .cacop_operate_only_tag(cacop_operate_only_tag),
    .douta(infer_douta_way0),
    .doutb(commit_douta_way0)
  );

  tagV_bram_dcache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  tagV_bram_way1 (
    .addra(infer_addr),
    .addrb(commit_addr),
    .dina(infer_write_data),
    .dinb(commit_write_data),
    .clka(clk),
    .wea(infer_write_en[1]),
    .web(commit_write_en[1]),
    .ena(en_infer),
    .enb(en_commit),
    .cacop_operate_only_valid(cacop_operate_only_valid),
    .cacop_operate_only_tag(cacop_operate_only_tag),
    .douta(infer_douta_way1),
    .doutb(commit_douta_way1)
  );
  
endmodule