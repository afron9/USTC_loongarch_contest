module use_table_icache #(
  parameter DEPTH = 256
) (
  input  logic                     clk, rstn,
  input  logic [1:0]               write_en,
  input  logic [$clog2(DEPTH)-1:0] addr,
  output logic [1:0]               use_info
);
//异步读，同步写
  logic [1:0] regs [DEPTH-1:0];

  always @(posedge clk) begin
    if (! rstn) begin
      for(int i = 0; i < DEPTH; i = i + 1) begin
        regs[i] = 2'b01;
      end
    end
    else if (|write_en) regs[addr] <= write_en;
  end
  
  //读优先
  assign use_info = regs[addr];
    
endmodule