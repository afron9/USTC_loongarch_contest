module use_table_dcache #(
  parameter DEPTH = 256
) (
  input  logic                     clk, rstn,
  input  logic [1:0]               infer_write_en,//两位分别对应两路使能
  input  logic [1:0]               commit_write_en,
  input  logic [$clog2(DEPTH)-1:0] infer_addr,
  input  logic [$clog2(DEPTH)-1:0] commit_addr,
  output logic [1:0]               infer_use, //read_data默认读出way0的use位
  output logic [1:0]               commit_use //commit_data默认读出way0的use位,
);
//异步读，同步写
  logic [1:0] regs [DEPTH-1:0];

  always @(posedge clk) begin
    if (! rstn) begin
      for(int i = 0; i < DEPTH; i = i + 1) begin
        regs[i] = 2'b01;
      end
    end
    else begin
      if (|infer_write_en) regs[infer_addr] <= infer_write_en;
      if (|commit_write_en) regs[commit_addr] <= commit_write_en;
    end
  end
  
  //读优先
  assign infer_use = regs[infer_addr];
  assign commit_use = regs[commit_addr];

  assign debug_use = regs[8'he8]; // Debug output for way 0
  
endmodule