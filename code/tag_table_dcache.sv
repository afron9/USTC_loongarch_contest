module tag_table_dcache #(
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
  input  logic [$clog2(DEPTH)-1:0] commit_addr,
  input  logic [WIDTH-1:0]         commit_write_data,
  output logic [WIDTH-1:0]         infer_douta_tag_way0,
  output logic [WIDTH-1:0]         infer_douta_tag_way1,
  output logic [WIDTH-1:0]         commit_douta_tag_way0,
  output logic [WIDTH-1:0]         commit_douta_tag_way1,
  output logic [WIDTH-1:0]         debug_tag_way0,
  output logic [WIDTH-1:0]         debug_tag_way1
);

//约定第0位为有效位，其余位为tag

  tag_bram_dcache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  tag_bram_way0 (
    .addra(infer_addr),
    .addrb(commit_addr),
    .dina(infer_write_data),
    .dinb(commit_write_data),
    .clka(clk),
    .wea(infer_write_en[0]),
    .web(commit_write_en[0]),
    .ena(en_infer),
    .enb(en_commit),
    .douta(infer_douta_tag_way0),
    .doutb(commit_douta_tag_way0)
  );

  tag_bram_dcache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  tag_bram_way1 (
    .addra(infer_addr),
    .addrb(commit_addr),
    .dina(infer_write_data),
    .dinb(commit_write_data),
    .clka(clk),
    .wea(infer_write_en[1]),
    .web(commit_write_en[1]),
    .ena(en_infer),
    .enb(en_commit),
    .douta(infer_douta_tag_way1),
    .doutb(commit_douta_tag_way1)
  );
  
endmodule