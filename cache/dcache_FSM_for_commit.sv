module dcache_FSM(
  input  logic        clk, rstn,
  input  logic        valid,
  input  logic        cacop_en,
  input  logic        uncache,
  input  logic        refill_enable,
  input  logic        replace_enable,
  input  logic        miss,
  input  logic        dirty,
  input  logic [1:0]  cacop_code,
  output logic        read_willing,
  output logic        write_willing,
  output logic        clear_miss,
  output logic [2:0]  index_sel,
  output logic        reserved_time
);

  localparam IDLE = 3'd0,
             REPLACE = 3'd1,
             REFILL = 3'd2,
             CLEAR_MISS = 3'd3,
             HANDLE_INDEX_S2 = 3'd4;

  logic [2:0] cs, ns;
  logic uncache_read, uncache_write;
  logic miss_caused_by_cacop;

  assign read_willing = (cs == REFILL);
  assign write_willing = (cs == REPLACE);
  assign clear_miss = (read_willing & refill_enable) | (replace_enable & write_willing & (uncache | cacop_en));
  assign reserved_time = (cs == HANDLE_INDEX_S2);
  assign index_sel[0] = ~(reserved_time | index_sel[2]);
  assign index_sel[1] = reserved_time;
  assign index_sel[2] = (cs == CLEAR_MISS);
  assign miss_caused_by_cacop = cacop_en & (ns == REPLACE);

  always @(posedge clk) begin
    if (! rstn) begin
      cs <= IDLE;
    end
    else cs <= ns;
  end

  always @(*) begin
    case (cs) 
      IDLE: begin
        if (uncache) ns = REPLACE;
        else if (cacop_en) begin
          case (cacop_code)
            2'b01: begin
              if (dirty) ns = REPLACE;
              else ns = IDLE;
            end
            2'b10: begin
              if (~miss & dirty) ns = REPLACE;
              else ns = IDLE;
            end
            default: ns = IDLE;
          endcase
        end
        else if (miss & valid) 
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
      HANDLE_INDEX_S2: begin
        if (uncache) ns = REFILL;
        else if (cacop_en) begin
          case (cacop_code)
            2'b01: begin
              if (dirty) ns = REPLACE;
              else ns = IDLE;
            end
            2'b10: begin
              if (~miss & dirty) ns = REPLACE;
              else ns = IDLE;
            end
            default: ns = IDLE;
          endcase
        end
        else if (miss & valid)
          if (dirty) ns = REPLACE;
          else ns = REFILL;
        else ns = IDLE;
      end
    endcase
  end
endmodule