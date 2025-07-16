module commit2_to_1 (
  input logic clk,
  input logic rstn,
  input logic valid0,
  input logic valid1,
  input logic [4:0] rd0,
  input logic [4:0] rd1,
  input logic [31:0] wdata0,
  input logic [31:0] wdata1,
  input logic [31:0] pc0,
  input logic [31:0] pc1,
  input logic [21:0] op0,
  input logic [21:0] op1,
  input logic [4:0] func0,
  input logic [4:0] func1,
  output logic valid,
  output logic [4:0] rd,
  output logic [31:0] wdata,
  output logic [31:0] pc,
  output logic [21:0] op,
  output logic [4:0] func
);

  reg [4:0] rd_reg [63:0];
  reg [31:0] wdata_reg [63:0];
  reg [31:0] pc_reg [63:0];
  reg [21:0] op_reg [63:0];
  reg [4:0] func_reg [63:0];

  logic [5:0] hptr [0:1];
  logic [5:0] tptr [0:1];

  always @(posedge clk) begin
    if (!rstn) begin
      hptr[0] <= 6'b0;
      hptr[1] <= 6'b0;
      tptr[0] <= 6'b0;
      tptr[1] <= 6'b0;
    end
  end

endmodule