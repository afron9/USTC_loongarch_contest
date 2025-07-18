`define WIDTH 90
`define E 0
`define ASID 10:1
`define G 11
`define PS 17:12
`define VPPN 36:18
`define VPPN_small 36:27
`define V1 37
`define D1 38
`define MAT1 40:39
`define PLV1 42:41
`define PPN1 62:43
`define PPN1_small 62:52
`define V2 63
`define D2 64
`define MAT2 66:65
`define PLV2 68:67
`define PPN2 88:69
`define PPN2_small 88:78
`define CONDITION 89
`define TLBIDX_index 3:0
`define TLBIDX_PS 29:24
`define TLBIDX_NE 31
`define TLBELO_PPN 27:8
`define TLBELO_G 6
`define TLBELO_MAT 5:4
`define TLBELO_PLV 3:2
`define TLBELO_D 1
`define TLBELO_V 0


module tlb (
  input  logic        clk,
  input  logic        rstn,
  input  logic        valid_i,
  input  logic        valid_d,
  input  logic        tlb_instr_valid,
  input  logic [4:0]  func,
  input  logic [19:0] addr_in_i,
  input  logic [19:0] addr_in_d,
  input  logic        op, //0代表load，1代表store
  input  logic        csr_asid_changed,
  input  logic [9:0]  csr_asid_value,
  input  logic [18:0] TLBEHI_VPPN,    
  input  logic [31:0] TLBIDX,  
  input  logic [31:0] TLBELO1,
  input  logic [31:0] TLBELO2,
  input  logic [1:0]  CRMD_PLV, 
  input  logic [5:0]  ESTATE_Ecode,
  input  logic [9:0]  ASID_ASID,
  input  logic [3:0]  rand_index,
  input  logic [31:0] rj_data,
  input  logic [31:0] rk_data,
  input  logic [4:0]  invtlb_op,
  output logic [19:0] addr_out_i,
  output logic [1:0]  TLB_MAT_i,
  output logic [19:0] addr_out_d,
  output logic [1:0]  TLB_MAT_d,
  output logic        tlbsrch,
  output logic        tlbrd,
  output logic [31:0] TLBIDX_data,
  output logic [31:0] TLBEHI_data,
  output logic [31:0] TLBELO0_data,
  output logic [31:0] TLBELO1_data,
  output logic [31:0] ASID_data,
  output logic        tlbsrch_found,
  output logic        exception_TLBR,
  output logic        exception_PIF,
  output logic        exception_PIL,
  output logic        exception_PIS,
  output logic        exception_PPI,
  output logic        exception_PME
);

  logic [`WIDTH-1:0] tlb_entries [0:15];
  logic [15:0] match_i, match_d, match_tlbsrch;
  logic [15:0] odd_page_i, odd_page_d, odd_page_tlbsrch;
  logic [3:0] match_entry_i, match_entry_d, match_entry_tlbsrch;
  logic tlbwr, tlbfill, invtlb;

  assign tlbsrch = (func[4:2] == 3'b001) & tlb_instr_valid;
  assign tlbrd = (func[4:2] == 3'b010) & tlb_instr_valid;
  assign tlbwr = (func[4:2] == 3'b011) & tlb_instr_valid;
  assign tlbfill = (func[4:2] == 3'b100) & tlb_instr_valid;
  assign invtlb = (func[4:2] == 3'b101) & tlb_instr_valid;

  assign exception_TLBR = (~(|match_d) & valid_d) | (~(|match_i) & valid_i);
  assign exception_PIF = (odd_page_i[match_entry_i] ? ~tlb_entries[match_entry_i][`V2] : ~tlb_entries[match_entry_i][`V1]) & valid_i;
  assign exception_PIL = (odd_page_d[match_entry_d] ? ~tlb_entries[match_entry_d][`V2] : ~tlb_entries[match_entry_d][`V1]) & ~op & valid_d;
  assign exception_PIS = (odd_page_i[match_entry_i] ? ~tlb_entries[match_entry_i][`V2] : ~tlb_entries[match_entry_i][`V1]) & op & valid_d;
  assign exception_PPI = ((odd_page_i[match_entry_i] ? (tlb_entries[match_entry_i][`PLV2] < CRMD_PLV) : (tlb_entries[match_entry_i][`PLV1] < CRMD_PLV)) && valid_i) ||
                         ((odd_page_d[match_entry_d] ? (tlb_entries[match_entry_d][`PLV2] < CRMD_PLV) : (tlb_entries[match_entry_d][`PLV1] < CRMD_PLV)) && valid_d);
  assign exception_PME = ((odd_page_d[match_entry_d] ? (tlb_entries[match_entry_d][`D2]) : (tlb_entries[match_entry_d][`D1])) & op & valid_d);

  genvar i;
  generate
    for (i = 0; i < 16; i++) begin : tlb_lookup
      always @(*) begin
        odd_page_i[i] = (tlb_entries[i][`PS] == 6'd12) ? addr_in_i[0] : addr_in_i[9];
        match_i[i] = (tlb_entries[i][`CONDITION] && (tlb_entries[i][`PS] == 6'd12 ? addr_in_i[19:1] == tlb_entries[i][`VPPN] : addr_in_i[19:10] == tlb_entries[i][`VPPN_small]));
        odd_page_d[i] = (tlb_entries[i][`PS] == 6'd12) ? addr_in_d[0] : addr_in_d[9];
        match_d[i] = (tlb_entries[i][`CONDITION] && (tlb_entries[i][`PS] == 6'd12 ? addr_in_d[19:1] == tlb_entries[i][`VPPN] : addr_in_d[19:10] == tlb_entries[i][`VPPN_small]));
        odd_page_tlbsrch[i] = (tlb_entries[i][`PS] == 6'd12) ? TLBEHI_VPPN[0] : TLBEHI_VPPN[9];
        match_tlbsrch[i] = (tlb_entries[i][`CONDITION] && (tlb_entries[i][`PS] == 6'd12 ? TLBEHI_VPPN[19:1] == tlb_entries[i][`VPPN] : TLBEHI_VPPN[19:10] == tlb_entries[i][`VPPN_small]));
      end
    end
  endgenerate

  encoder_16_4  encoder_16_4_inst_i (
    .match(match_i),
    .match_entry(match_entry_i)
  );

  encoder_16_4  encoder_16_4_inst_d (
    .match(match_d),
    .match_entry(match_entry_d)
  );

  encoder_16_4  encoder_16_4_inst_tlbsrch (
    .match(match_tlbsrch),
    .match_entry(match_entry_tlbsrch)
  );

  always @(*) begin
    if (tlb_entries[match_entry_i][`PS] == 6'd12) begin
      if (odd_page_i[match_entry_i]) addr_out_i = tlb_entries[match_entry_i][`PPN2];
      else addr_out_i = tlb_entries[match_entry_i][`PPN1];
    end
    else begin
      if (odd_page_i[match_entry_i]) addr_out_i = {tlb_entries[match_entry_i][`PPN2_small], addr_in_i[8:0]};
      else addr_out_i = {tlb_entries[match_entry_i][`PPN1_small], addr_in_i[8:0]};
    end 
  end

  always @(*) begin
    if (tlb_entries[match_entry_d][`PS] == 6'd12) begin
      if (odd_page_d[match_entry_d]) addr_out_d = tlb_entries[match_entry_d][`PPN2];
      else addr_out_d = tlb_entries[match_entry_d][`PPN1];
    end
    else begin
      if (odd_page_d[match_entry_d]) addr_out_d = {tlb_entries[match_entry_d][`PPN2_small], addr_in_d[8:0]};
      else addr_out_d = {tlb_entries[match_entry_d][`PPN1_small], addr_in_d[8:0]};
    end
  end

  logic tlbwr_E_in, tlbwr_CONDITION_in;

  assign tlbwr_E_in = (ESTATE_Ecode == 6'h3F) ? 1'b1 : ~TLBIDX[`TLBIDX_NE];
  assign tlbwr_CONDITION_in = tlbwr_E_in;

  always @(posedge clk) begin
    if (! rstn) begin
      {tlb_entries[0][`E], tlb_entries[0][`V1], tlb_entries[0][`V2]} <= 3'b000;
      {tlb_entries[1][`E], tlb_entries[1][`V1], tlb_entries[1][`V2]} <= 3'b000;
      {tlb_entries[2][`E], tlb_entries[2][`V1], tlb_entries[2][`V2]} <= 3'b000;
      {tlb_entries[3][`E], tlb_entries[3][`V1], tlb_entries[3][`V2]} <= 3'b000;
      {tlb_entries[4][`E], tlb_entries[4][`V1], tlb_entries[4][`V2]} <= 3'b000;
      {tlb_entries[5][`E], tlb_entries[5][`V1], tlb_entries[5][`V2]} <= 3'b000;
      {tlb_entries[6][`E], tlb_entries[6][`V1], tlb_entries[6][`V2]} <= 3'b000;
      {tlb_entries[7][`E], tlb_entries[7][`V1], tlb_entries[7][`V2]} <= 3'b000;
      {tlb_entries[8][`E], tlb_entries[8][`V1], tlb_entries[8][`V2]} <= 3'b000;
      {tlb_entries[9][`E], tlb_entries[9][`V1], tlb_entries[9][`V2]} <= 3'b000;
      {tlb_entries[10][`E], tlb_entries[10][`V1], tlb_entries[10][`V2]} <= 3'b000;
      {tlb_entries[11][`E], tlb_entries[11][`V1], tlb_entries[11][`V2]} <= 3'b000;
      {tlb_entries[12][`E], tlb_entries[12][`V1], tlb_entries[12][`V2]} <= 3'b000;
      {tlb_entries[13][`E], tlb_entries[13][`V1], tlb_entries[13][`V2]} <= 3'b000;
      {tlb_entries[14][`E], tlb_entries[14][`V1], tlb_entries[14][`V2]} <= 3'b000;
      {tlb_entries[15][`E], tlb_entries[15][`V1], tlb_entries[15][`V2]} <= 3'b000;
    end
    else begin
      if (tlbwr) begin
        tlb_entries[TLBIDX_index] <= {tlbwr_CONDITION_in, TLBELO2[`TLBELO_PPN], TLBELO2[`TLBELO_PLV], TLBELO2[`TLBELO_MAT], TLBELO2[`TLBELO_D], TLBELO2[`TLBELO_V], 
                                      TLBELO1[`TLBELO_PPN], TLBELO1[`TLBELO_PLV], TLBELO1[`TLBELO_MAT], TLBELO1[`TLBELO_D], TLBELO1[`TLBELO_V], TLBEHI_VPPN, 
                                      TLBIDX[`TLBIDX_PS], TLBELO2[`TLBELO_G] & TLBELO1[`TLBELO_G], ASID_ASID, tlbwr_E_in};
      end
      if (tlbfill) begin
        tlb_entries[rand_index] <= {tlbwr_CONDITION_in, TLBELO2[`TLBELO_PPN], TLBELO2[`TLBELO_PLV], TLBELO2[`TLBELO_MAT], TLBELO2[`TLBELO_D], TLBELO2[`TLBELO_V], 
                                      TLBELO1[`TLBELO_PPN], TLBELO1[`TLBELO_PLV], TLBELO1[`TLBELO_MAT], TLBELO1[`TLBELO_D], TLBELO1[`TLBELO_V], TLBEHI_VPPN, 
                                      TLBIDX[`TLBIDX_PS], TLBELO2[`TLBELO_G] & TLBELO1[`TLBELO_G], ASID_ASID, tlbwr_E_in};
      end
      if (invtlb) begin
        if (invtlb_op[4:1] == 4'b0000) begin
          tlb_entries[0] <= `WIDTH'b0;
          tlb_entries[1] <= `WIDTH'b0;
          tlb_entries[2] <= `WIDTH'b0;
          tlb_entries[3] <= `WIDTH'b0;
          tlb_entries[4] <= `WIDTH'b0;
          tlb_entries[5] <= `WIDTH'b0;
          tlb_entries[6] <= `WIDTH'b0;
          tlb_entries[7] <= `WIDTH'b0;
          tlb_entries[8] <= `WIDTH'b0;
          tlb_entries[9] <= `WIDTH'b0;
          tlb_entries[10] <= `WIDTH'b0;
          tlb_entries[11] <= `WIDTH'b0;
          tlb_entries[12] <= `WIDTH'b0;
          tlb_entries[13] <= `WIDTH'b0;
          tlb_entries[14] <= `WIDTH'b0;
          tlb_entries[15] <= `WIDTH'b0;
        end

        if (invtlb_op == 5'b00010) begin
          
        end
      end
    end
  end

  assign TLBIDX_data = {~tlb_entries[TLBIDX_index][`E], 27'b0, TLBIDX_index}; 
  assign TLBEHI_data = {tlb_entries[TLBIDX_index][`VPPN], 13'b0};
  assign TLBELO0_data = {4'b0, tlb_entries[TLBIDX_index][`PPN1], 1'b0, tlb_entries[TLBIDX_index][`G], tlb_entries[TLBIDX_index][`MAT1], tlb_entries[TLBIDX_index][`PLV1], tlb_entries[TLBIDX_index][`D1], tlb_entries[TLBIDX_index][`V1]};
  assign TLBELO1_data = {4'b0, tlb_entries[TLBIDX_index][`PPN2], 1'b0, tlb_entries[TLBIDX_index][`G], tlb_entries[TLBIDX_index][`MAT2], tlb_entries[TLBIDX_index][`PLV2], tlb_entries[TLBIDX_index][`D2], tlb_entries[TLBIDX_index][`V2]};
  assign ASID_data = {22'b0, tlb_entries[TLBIDX_index][`ASID]};

endmodule