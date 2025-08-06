module dirty_table #(
  parameter DEPTH = 256
) (
  input  logic                     clk, rstn,
  input  logic [1:0]               write_en_infer,
  input  logic [$clog2(DEPTH)-1:0] infer_addr,
  input  logic [1:0]               write_en_commit,
  input  logic [$clog2(DEPTH)-1:0] commit_addr,
  input  logic                     infer_write_data,
  input  logic                     commit_write_data,
  output logic [1:0]               infer_read_data,
  output logic [1:0]               commit_read_data,
  output logic [1:0]               debug_dirty // Debug output for way 0
);
//同步读，异步写
  logic [1:0] regs [DEPTH-1:0];

  //初始化
  always @(posedge clk) begin
    if (! rstn) begin
      for(int i = 0; i < DEPTH; i = i + 1) begin
        regs[i] = 2'b00;
      end
    end
    else begin
      if (write_en_infer[0]) regs[infer_addr][0] <= infer_write_data; //同步写
      if (write_en_infer[1]) regs[infer_addr][1] <= infer_write_data; //同步写
      if (write_en_commit[0]) regs[commit_addr][0] <= commit_write_data; //同步写
      if (write_en_commit[1]) regs[commit_addr][1] <= commit_write_data; //同步写
    end
  end
  
  assign infer_read_data =  {write_en_infer[1] ? infer_write_data : regs[infer_addr][1], 
                             write_en_infer[0] ? infer_write_data : regs[infer_addr][0]};
  assign commit_read_data = {write_en_commit[1] ? commit_write_data : regs[commit_addr][1], 
                             write_en_commit[0] ? commit_write_data : regs[commit_addr][0]};
  
endmodule