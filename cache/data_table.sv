module data_table #(
  parameter DEPTH = 256,
  parameter WIDTH = 128
) (
  input  logic                        clk, rstn,
  input  logic [1:0]                  write_en,//两位分别对应两路使能
  input  logic [$clog2(DEPTH)-1:0]    write_addr,
  input  logic [$clog2(DEPTH)-1:0]    read_addr,
  input  logic [$clog2(WIDTH/32)-1:0] write_offset,
  input  logic [$clog2(WIDTH/32)-1:0] read_offset,
  input  logic [31:0]                 write_data,
  input  logic [3:0]                  strb,
  output logic [31:0]                 read_data_way0,
  output logic [31:0]                 read_data_way1
);

  logic [31:0] dina_way0, dina_way1;

  data_bram # (
    .NB_COL(),
    .COL_WIDTH(),
    .RAM_DEPTH()
  )
  data_bram_inst (
    .addra(write_addr),
    .addrb(read_addr),
    .dina(dina),
    .clka(clka),
    .wea(wea),
    .doutb(doutb)
  );

  bram # (
    .RAM_WIDTH(32),
    .RAM_DEPTH(DEPTH)
  )
  data_way1 (
    .addra(addra),
    .dina(write_data),
    .clka(clk),
    .wea(write_en[1]),
    .douta(read_data_way1)
  );
  
endmodule