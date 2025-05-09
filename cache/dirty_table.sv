module dirty_table #(
  parameter DEPTH = 256
) (
  input  logic       clk, rstn,
  input  logic [1:0] write_en,//两位分别对应两路使能
  input  logic [1:0] read_en,
  input  logic [$clog2(DEPTH)-1:0] write_addr,
  input  logic [$clog2(DEPTH)-1:0] read_addr,
  input  logic       write_data,
  output logic       read_data
);
//同步读，异步写
  logic [1:0] dirty_regs [DEPTH-1:0];

  //初始化
  integer i;
  initial begin
    for(i = 0; i < DEPTH; i = i + 1) begin
        dirty_regs[i] = 2'b00;
    end
  end
  
  always @(*) begin
    case (read_en)
      2'b01: read_data = dirty_regs[read_addr][0];
      2'b10: read_data = dirty_regs[read_addr][1];
      default: read_data = 1'b0;
    endcase
  end

  always @(posedge clk) begin
    case (write_en)
      2'b01: dirty_regs[write_addr][0] <= write_data;
      2'b10: dirty_regs[write_addr][1] <= write_data;
      default: dirty_regs[write_addr] <= dirty_regs[write_addr];
    endcase
  end
    
endmodule