`timescale 1ns / 1ps
module axi_write_fsm (
    input  logic         clk,
    input  logic         rstn,
    // from dcache 
    input  logic         d_write_willing,
    input  logic [127:0] d_wdata,
    input  logic [7:0]   d_wlen,//一般是D_CACHE_LINE_SIZE-1，如果是强序非缓存才会发生改变
    output logic         d_replace_enable,

    // from AXI
    // AW
    output logic         awvalid,
    input  logic         awready,
    // W
    output logic [31:0]  wdata,
    output logic         wvalid,
    input  logic         wready,
    output logic         wlast,

    // B
    input  logic         bvalid,
    output logic         bready
);

  localparam IDLE = 2'b00;
  localparam AW = 2'b01;
  localparam W = 2'b10;
  localparam B = 2'b11;

  logic [1:0] cs, ns;
  logic [1:0] counter;

  assign awvalid = d_write_willing & (cs == IDLE || cs == AW);
  assign wvalid = (cs == W);
  assign wlast = (counter == d_wlen[1:0] && cs == W);
  assign bready = (cs == B);
  assign d_replace_enable = bvalid;

  always @(posedge clk) begin
    if (!rstn) cs <= IDLE;
    else cs <= ns;

    if (!rstn | cs == IDLE) counter <= 2'b00;
    else if (cs == W && wready) counter <= counter + 1'b1;
  end

  always @(*) begin
    case (counter)
      2'b00: wdata = d_wdata[31:0];
      2'b01: wdata = d_wdata[63:32];
      2'b10: wdata = d_wdata[95:64];
      2'b11: wdata = d_wdata[127:96];
      default: wdata = 32'b0;
    endcase
  end

  always @(*) begin
    case (cs)
      IDLE: begin
        if (d_write_willing) begin
          if (awready) ns = W;
          else ns = AW;
        end
        else ns = IDLE;
      end
      AW: begin
        if (awready) ns = W;
        else ns = AW;
      end
      W: begin
        if (wready & wlast) ns = B;
        else ns = W;
      end
      B: begin
        if (bvalid) ns = IDLE;
        else ns = B;
      end
      default: ns = IDLE;
    endcase
  end

endmodule