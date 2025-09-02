`timescale 1ns / 1ps
module use_table_icache #(
  parameter DEPTH = 256
) (
  input  logic                     clk, rstn,
  input  logic [2:0]               write_en,
  input  logic [2:0]               write_data,
  input  logic [$clog2(DEPTH)-1:0] addr,
  output logic [2:0]               use_info
);
//异步读，同步写
  logic [2:0] regs [DEPTH-1:0];

  always @(posedge clk) begin
    if (! rstn) begin
      for(int i = 0; i < DEPTH; i = i + 1) begin
        regs[i] <= 3'b000;
      end
    end
    else begin
      if (write_en[0]) regs[addr][0] <= write_data[0]; //同步写
      if (write_en[1]) regs[addr][1] <= write_data[1]; //同步写
      if (write_en[2]) regs[addr][2] <= write_data[2]; //同步写
    end;
  end
  
  //读优先
  assign use_info = regs[addr];
    
endmodule