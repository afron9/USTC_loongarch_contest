`timescale 1ns / 1ps
module dcache_FSM_for_infer (
  input  logic        clk, rstn,
  input  logic        uncache,
  input  logic        refill_enable,
  input  logic        replace_enable,
  input  logic        miss,
  input  logic        dirty,
  input  logic        able_complement_uncache_load,
  input  logic        lower_read_willing,
  input  logic        lower_write_willing,
  input  logic        enq_ready,
  input  logic        no_clear_dirty_s3,
  output logic        read_willing,
  output logic        write_willing,
  output logic        clear_miss,
  output logic [1:0]  index_sel,
  output logic [1:0]  index_sel_for_read,
  output logic        bram_enable,
  output logic        clear_dirty,
  output logic        handling_index_s2,
  output logic        fake_miss1,
  output logic        handling_full_s2
);

  localparam IDLE = 3'd0,
             REPLACE = 3'd1,
             REFILL = 3'd2,
             CLEAR_MISS = 3'd3,
             HANDLE_INDEX_S2 = 3'd4,
             HANDLE_FULL1 = 3'd5,
             HANDLE_FULL2 = 3'd6;

  logic [2:0] cs, ns;
  logic have_raised_read_willing, have_raised_write_willing;
  logic first_replace;

  always @(posedge clk) begin
    if (! rstn) first_replace <= 1'b1;
    else if (cs == REPLACE) first_replace <= 1'b0;
    else first_replace <= 1'b1;
  end

  assign clear_miss = ((cs == REFILL) & refill_enable) || ((cs == HANDLE_FULL1) & enq_ready);
  assign index_sel[0] = (cs == CLEAR_MISS) || ((cs == HANDLE_FULL1) && enq_ready);
  assign index_sel[1] = (cs == REFILL) & refill_enable;
  assign index_sel_for_read[0] = (cs == CLEAR_MISS) || ((cs == HANDLE_FULL1) && enq_ready);
  assign index_sel_for_read[1] = (cs == REFILL);
  assign bram_enable = ~((cs == REFILL && ~refill_enable) || (cs == REPLACE && ~replace_enable));
  assign clear_dirty = (cs == REPLACE) && ~no_clear_dirty_s3 && first_replace;

  assign fake_miss1 = (cs == CLEAR_MISS) || (cs == HANDLE_FULL1) || (ns == HANDLE_FULL1);

  assign handling_index_s2 = (cs == HANDLE_INDEX_S2);

  assign handling_full_s2 = (cs == HANDLE_FULL2);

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

  always @(posedge clk) begin
    if (! rstn) have_raised_write_willing <= 1'b0;
    else if (replace_enable) have_raised_write_willing <= 1'b0;
    else if (ns == REPLACE) have_raised_write_willing <= 1'b1;
  end

  always @(posedge clk) begin
    if (! rstn) write_willing <= 1'b0;
    else if (ns == REPLACE & ~have_raised_write_willing) write_willing <= 1'b1;
    else write_willing <= ~lower_write_willing & write_willing;
  end

  always @(*) begin
    case (cs) 
      IDLE: begin
        if (uncache) 
          if (able_complement_uncache_load) ns = REFILL;
          else ns = IDLE;
        else if (miss) 
          if (dirty) ns = REPLACE;
          else ns = REFILL;
        else if (~enq_ready) ns = HANDLE_FULL1;
        else ns = IDLE;
      end 
      REPLACE: begin
        if (replace_enable) ns = REFILL;
        else ns = REPLACE;
      end
      REFILL: begin
        if (refill_enable) ns = CLEAR_MISS;
        else ns = REFILL;
      end
      CLEAR_MISS: ns = HANDLE_INDEX_S2;
      HANDLE_INDEX_S2: ns = IDLE;
      HANDLE_FULL1: begin
        if (enq_ready) ns = HANDLE_FULL2;
        else ns = HANDLE_FULL1;
      end
      HANDLE_FULL2: begin
        if (enq_ready) ns = IDLE;
        else ns = HANDLE_FULL1;
      end
      default: ns = IDLE;
    endcase
  end
endmodule