//默认i_rsize为010，i_rlen为1111

module axi_read_fsm (
  input  logic         clk,
  input  logic         rstn,
  // from icache
  input  logic         i_read_willing,
  input  logic [31:0]  i_raddr,
  output logic [511:0] i_rdata,
  output logic         i_refill_enable,
  input  logic [7:0]   i_rlen,
  output logic         i_arready,
  // from dcache
  input  logic         d_read_willing,
  input  logic [31:0]  d_raddr,
  output logic [127:0] d_rdata,
  output logic         d_refill_enable,
  input  logic [2:0]   d_rsize,
  input  logic [7:0]   d_rlen,
  output logic         d_arready,

  // from AXI 
  // AR
  output logic [31:0]  araddr,
  output logic         arvalid,
  input  logic         arready,
  output logic [ 7:0]  arlen,
  output logic [ 2:0]  arsize,
  // R
  input  logic [31:0]  rdata,
  input  logic         rvalid,
  output logic         rready,
  input  logic         rlast
);

  localparam IDLE = 3'b000,
             D_AR = 3'b001,
             D_R  = 3'b010,
             I_AR = 3'b011,
             I_R  = 3'b100;

  logic [2:0] cs, ns;
  logic [1:0] counter_d;
  logic [3:0] counter_i;
  logic [127:0] d_rdata_buffer;
  logic [511:0] i_rdata_buffer;

  logic d_arlen_buf, arlen_reg;
  //dcache存住arlen的第1位，因为其值只能是11或00

  always @(posedge clk) begin
    if (! rstn) d_arlen_buf <= 1'b0;
    else if (d_arready) d_arlen_buf <= d_rlen[1];
  end

  always @(posedge clk) begin
    if (! rstn) arlen_reg <= 1'b0;
    else if (arvalid) arlen_reg <= 1'b1;
    else if (rlast & rvalid) arlen_reg <= 1'b0;
  end

  always @(*) begin
    if (cs == D_AR || cs == D_R || (cs == IDLE && (ns == D_AR || ns == D_R))) begin
      araddr = d_raddr;
      arlen = d_rlen;
    end
    else begin
      araddr = i_raddr;
      arlen = i_rlen;
    end
  end

  assign arvalid = (d_read_willing | i_read_willing) & ~rready;
  //assign arlen = (cs == D_AR || cs == D_R) ? d_rlen : i_rlen;
  assign arsize = (cs == D_AR || ns == D_R || cs == D_R) ? d_rsize : 3'b010;// icache默认32位数据传输
  assign rready = (cs == D_R) || (cs == I_R); 
  assign i_rdata = {rdata, i_rdata_buffer[479:0]};
  assign d_rdata = d_arlen_buf ? {rdata, d_rdata_buffer[95:0]} : {96'b0, rdata};
  assign i_refill_enable = (counter_i == i_rlen[3:0]) && (cs == I_R) && rvalid;
  assign d_refill_enable = (counter_d == d_rlen[1:0]) && (cs == D_R) && rvalid;
  assign i_arready = (cs == I_AR || ns == I_R) && arready;
  assign d_arready = (cs == D_AR || ns == D_R) && arready;

  always @(posedge clk) begin
    if (!rstn) cs <= IDLE;
    else cs <= ns;

    if (!rstn | cs != D_R) counter_d <= 2'b00; 
    else if (rvalid && cs == D_R) counter_d <= counter_d + 1;

    if (!rstn | cs != I_R) counter_i <= 4'b0000; 
    else if (rvalid && cs == I_R) counter_i <= counter_i + 1;
  end

  always @(posedge clk) begin
    if (!rstn | cs == IDLE) d_rdata_buffer <= 128'b0;
    else begin
      case (counter_d)
        2'b00: d_rdata_buffer[31:0] <= rdata;
        2'b01: d_rdata_buffer[63:32] <= rdata;
        2'b10: d_rdata_buffer[95:64] <= rdata;
        default: d_rdata_buffer[127:96] <= rdata;
      endcase
    end
  end

  always @(posedge clk) begin
    if (!rstn | cs == IDLE) i_rdata_buffer <= 512'b0;
    else begin
      case (counter_i)
        4'b0000: i_rdata_buffer[31:0] <= rdata;
        4'b0001: i_rdata_buffer[63:32] <= rdata;
        4'b0010: i_rdata_buffer[95:64] <= rdata;
        4'b0011: i_rdata_buffer[127:96] <= rdata;
        4'b0100: i_rdata_buffer[159:128] <= rdata;
        4'b0101: i_rdata_buffer[191:160] <= rdata;
        4'b0110: i_rdata_buffer[223:192] <= rdata;
        4'b0111: i_rdata_buffer[255:224] <= rdata;
        4'b1000: i_rdata_buffer[287:256] <= rdata;
        4'b1001: i_rdata_buffer[319:288] <= rdata;
        4'b1010: i_rdata_buffer[351:320] <= rdata;
        4'b1011: i_rdata_buffer[383:352] <= rdata;
        4'b1100: i_rdata_buffer[415:384] <= rdata;
        4'b1101: i_rdata_buffer[447:416] <= rdata;
        4'b1110: i_rdata_buffer[479:448] <= rdata;
        default: i_rdata_buffer[511:480] <= rdata;
      endcase
    end
  end

  always @(*) begin
    case (cs)
      IDLE: begin
        if (d_read_willing) begin
          if (arready) ns = D_R;
          else ns = D_AR;
        end
        else if (i_read_willing) begin
          if (arready) ns = I_R;
          else ns = I_AR;
        end
        else ns = IDLE;
      end
      D_AR: begin
        if (arready) ns = D_R;
        else ns = D_AR;
      end
      D_R: begin
        if (rvalid && rlast) begin
          if (d_read_willing) begin
            // if (arready) ns = D_R;
            // else ns = D_AR;
            ns = D_AR;
          end
          else if (i_read_willing) begin
            // if (arready) ns = I_R;
            // else ns = I_AR;
            ns = I_AR;
          end
          else ns = IDLE;
        end
        else ns = D_R;
      end
      I_AR: begin
        if (arready) ns = I_R;
        else ns = I_AR;
      end
      I_R: begin
        if (rvalid && rlast) begin
          if (d_read_willing) begin
            // if (arready) ns = D_R;
            // else ns = D_AR;
            ns = D_AR;
          end
          else if (i_read_willing) begin
            // if (arready) ns = I_R;
            // else ns = I_AR;
            ns = I_AR;
          end
          else ns = IDLE;
        end
        else ns = I_R;
      end
      default: ns = IDLE;
    endcase
  end

endmodule