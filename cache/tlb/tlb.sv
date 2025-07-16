`define WIDTH 65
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
`define V2 63
`define D2 64
`define MAT2 66:65
`define PLV2 68:67
`define PPN2 88:69
`define CONDITION 89

module tlb (
  input  logic clk,
  input  logic rstn,
  input  logic valid,
  input  logic [4:0] func,
  input  logic [19:0] addr_in_i,
  output logic [19:0] addr_out_i,
  input  logic [19:0] addr_in_d,
  output logic [19:0] addr_out_d
);

  logic [`WIDTH-1:0] tlb_entries [0:15];
  logic [15:0] match_i, match_d;
  logic [15:0] odd_page_i, odd_page_d;
  logic [3:0] match_entry_i, match_entry_d;

  genvar i;
  generate
    for (i = 0; i < 16; i++) begin : tlb_lookup
      always @(*) begin
        odd_page_i[i] = (tlb_entries[i][`PS] == 6'd12) ? addr_in_i[0] : addr_in_i[9];
        match_i[i] = (tlb_entries[i][`CONDITION] && (tlb_entries[i][`PS] == 6'd12 ? addr_in_i[19:1] == tlb_entries[i][`VPPN] : addr_in_i[19:10] == tlb_entries[i][`VPPN_small]));
        odd_page_d[i] = (tlb_entries[i][`PS] == 6'd12) ? addr_in_d[0] : addr_in_d[9];
        match_d[i] = (tlb_entries[i][`CONDITION] && (tlb_entries[i][`PS] == 6'd12 ? addr_in_d[19:1] == tlb_entries[i][`VPPN] : addr_in_d[19:10] == tlb_entries[i][`VPPN_small]));
      end
    end
  endgenerate

  encoder_16_4_normal  encoder_16_4_normal_inst_i (
    .match(match_i),
    .match_entry(match_entry_i)
  );

  encoder_16_4_normal  encoder_16_4_normal_inst_d (
    .match(match_d),
    .match_entry(match_entry_d)
  );

  always @(*) begin
    if (tlb_entries[match_entry_i][`PS] == 6'd12) begin
      if (odd_page_i[match_entry_i]) addr_out_i = tlb_entries[match_entry_i][`PPN1];
      else addr_out_i = {tlb_entries[match_entry_i][`PPN1], addr_in_i[9:0]};
    end
  end
  assign addr_out_i = (tlb_entries[match_entry_i][`PS] == 6'd12) ? tlb_entries[match_entry_i][`PPN] : {tlb_entries[match_entry_i][`VPPN_small], addr_in_i[9:0]};

endmodule