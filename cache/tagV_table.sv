module tagV_table #(
  parameter WIDTH = 32,
  parameter DEPTH = 256
) (
  input  logic                     clk,
  input  logic [$clog2(DEPTH)-1:0] index,
  input  logic                     way_sel,
  input  logic [WIDTH-2:0]         read_tag,
  input  logic [$clog2(DEPTH)-1:0] write_index,
  input  logic [WIDTH-2:0]         write_tagV,
  input  logic [1:0]               write_en,//两位分别对应两路使能
  output logic [WIDTH-2:0]         output_tag,
  output logic [1:0]               hit
);

//约定第0位为有效位，其余位为tag

  logic [WIDTH-1:0] douta_way0, douta_way1;
  logic [WIDTH-1:0] dina_way0, dina_way1;
  logic [$clog2(DEPTH)-1:0] addr_way0, addr_way1;
  logic wea_way0, wea_way1;
  
  assign hit[0] = (read_tag == douta_way0[WIDTH-1:1]) && douta_way0[0];
  assign hit[1] = (read_tag == douta_way1[WIDTH-1:1]) && douta_way1[0];

  assign addr_way0 = write_en[0] ? write_index : index;
  assign addr_way1 = write_en[1] ? write_index : index;

  tagV_bram # (
    .RAM_WIDTH(WIDTH),
    .RAM_DEPTH(DEPTH)
  )
  tagV_way0 (
    .addra(addr_way0),
    .dina(dina_way0),
    .clka(clk),
    .wea(write_en[0]),
    .douta(douta_way0)
  );

  tagV_bram # (
    .RAM_WIDTH(WIDTH),
    .RAM_DEPTH(DEPTH)
  )
  tagV_way1 (
    .addra(addr_way1),
    .dina(dina_way1),
    .clka(clk),
    .wea(write_en[1]),
    .douta(douta_way1)
  );
  
endmodule