module dcache_FSM_for_commit (
  input  logic        clk, rstn,
  input  logic        cacop_en,
  input  logic        uncache,
  input  logic        refill_enable,
  input  logic        replace_enable,
  input  logic        miss,
  input  logic        dirty,
  input  logic        able_complement_cacop,
  input  logic        lower_read_willing,
  input  logic        lower_write_willing,
  output logic        read_willing,
  output logic        write_willing,
  output logic        clear_miss,
  output logic [1:0]  index_sel,
  output logic [1:0]  index_sel_for_read,
  output logic        bram_enable,
  output logic        fake_miss,
  output logic        clear_dirty,
  output logic        handling_index_s2,
  output logic        former_handling_index_s2
);

  localparam IDLE = 3'd0,
             REPLACE = 3'd1,
             REFILL = 3'd2,
             CLEAR_MISS = 3'd3,
             HANDLE_INDEX_S2 = 3'd4;

  logic [2:0] cs, ns;
  logic have_raised_read_willing, have_raised_write_willing;

  assign clear_miss = (cs == REFILL && refill_enable) | (replace_enable && (cs == REPLACE) && (uncache | cacop_en));
  assign index_sel[0] = (cs == CLEAR_MISS);
  assign index_sel[1] = clear_miss;
  assign index_sel_for_read[0] = (cs == CLEAR_MISS);
  assign index_sel_for_read[1] = (cs == REFILL) || clear_miss;
  assign bram_enable = ~((cs == REFILL && ~refill_enable) || (cs == REPLACE && ~replace_enable));
  assign fake_miss = (cs == CLEAR_MISS) || (cs == HANDLE_INDEX_S2);
  assign clear_dirty = (cs == REPLACE && ~replace_enable);
  assign handling_index_s2 = (cs == HANDLE_INDEX_S2);

  always @(posedge clk) begin
    if (! rstn) former_handling_index_s2 <= 1'b0;
    else former_handling_index_s2 <= handling_index_s2;
  end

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
        if (uncache) ns = REPLACE;
        else if (cacop_en) begin
          if (dirty & able_complement_cacop) ns = REPLACE;
          else ns = IDLE;
        end
        else if (miss) 
          if (dirty) ns = REPLACE;
          else ns = REFILL;
        else ns = IDLE;
      end 
      REPLACE: begin
        if (replace_enable) begin
          if (uncache | cacop_en) ns = IDLE;
          else ns = REFILL;
        end
        else ns = REPLACE;
      end
      REFILL: begin
        if (refill_enable) ns = CLEAR_MISS;
        else ns = REFILL;
      end
      CLEAR_MISS: ns = HANDLE_INDEX_S2;
      HANDLE_INDEX_S2: ns = IDLE;
      default: ns = IDLE;
    endcase
  end
endmodule