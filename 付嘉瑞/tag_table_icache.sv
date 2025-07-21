module tag_table_icache #(
  parameter WIDTH = 32,
  parameter DEPTH = 256
) (
  input  logic                     clk,
  input  logic [1:0]               write_en,
  input  logic                     en,
  input  logic [$clog2(DEPTH)-1:0] addr,
  input  logic [WIDTH-1:0]         write_data,
  output logic [WIDTH-1:0]         douta_tag_way0,
  output logic [WIDTH-1:0]         douta_tag_way1
);

  bram_icache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  tag_bram_way0 (
    .addra(addr),
    .dina(write_data),
    .clka(clk),
    .wea(write_en[0]),
    .ena(en),
    .douta(douta_tag_way0)
  );

  bram_icache # (
    .RAMWIDTH(WIDTH),
    .RAMDEPTH(DEPTH)
  )
  tag_bram_way1 (
    .addra(addr),
    .dina(write_data),
    .clka(clk),
    .wea(write_en[1]),
    .ena(en),
    .douta(douta_tag_way1)
  );
  
endmodule