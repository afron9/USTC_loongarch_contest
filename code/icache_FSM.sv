`timescale 1ns / 1ps
module icache_FSM (
  input  logic       clk, rstn,
  input  logic       refill_enable,
  input  logic       miss,
  input  logic       uncache,
  input  logic       lower_read_willing,
  output logic       read_willing,
  output logic       clear_miss,
  output logic [1:0] index_sel,
  output logic       bram_enable
);

  localparam IDLE = 2'd0,
             REFILL = 2'd1,
             CLEAR_MISS = 2'd2;

  logic [1:0] cs, ns;
  logic have_raised_read_willing;

  assign clear_miss = (cs == REFILL & refill_enable);
  assign index_sel[0] = (cs == CLEAR_MISS);
  assign index_sel[1] = clear_miss;
  assign bram_enable = ~((cs == REFILL & ~refill_enable));

  always @(posedge clk) begin
    if (! rstn) begin
      cs <= IDLE;
    end
    else cs <= ns;
  end

  always @(posedge clk) begin
    if (! rstn) have_raised_read_willing <= 1'b0;
    else if (refill_enable) have_raised_read_willing <= 1'b0;
    else if (ns == REFILL) have_raised_read_willing <= 1'b1;
  end

  always @(posedge clk) begin
    if (! rstn) read_willing <= 1'b0;
    else if (ns == REFILL & ~have_raised_read_willing) read_willing <= 1'b1;
    else read_willing <= ~lower_read_willing & read_willing;
  end

  always @(*) begin
    case (cs)
      IDLE: begin
        if (miss | uncache) ns = REFILL;
        else ns = IDLE;
      end
      REFILL: begin
        if (refill_enable) ns = CLEAR_MISS;
        else ns = REFILL;
      end
      CLEAR_MISS: ns = IDLE;
      default: ns = IDLE;
    endcase
  end
  
endmodule