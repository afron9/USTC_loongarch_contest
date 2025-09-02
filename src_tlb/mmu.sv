`include "defs.vh"
`timescale 1ns / 1ps
module mmu #(
  parameter WIDTH = 32
)(
  input  logic             clk, rstn,
  input  logic [WIDTH-1:0] vaddr_i,
  input  logic [WIDTH-1:0] vaddr_d,
  input  logic             valid_i,
  input  logic             valid_d,
  input  logic             tlb_instr_valid,
  input  logic             csr_asid_changed,
  input  logic [18:0]      TLBEHI_VPPN,
  input  logic [31:0]      TLBIDX,
  input  logic [31:0]      TLBELO1,
  input  logic [31:0]      TLBELO2,
  input  logic [5:0]       ESTATE_Ecode,
  input  logic [9:0]       ASID_ASID,
  input  logic [3:0]       rand_index,
  input  logic [31:0]      rj_data,
  input  logic [31:0]      rk_data,
  input  logic [4:0]       invtlb_op,
  input  logic [4:0]       func,
  input  logic             CRMD_DA,
  input  logic             CRMD_PG,
  input  logic [1:0]       CRMD_DATF,
  input  logic [1:0]       CRMD_DATM,
  input  logic [2:0]       DMW0_PSEG,
  input  logic [2:0]       DMW1_PSEG,
  input  logic [1:0]       DMW0_MAT,
  input  logic [1:0]       DMW1_MAT,
  input  logic [2:0]       DMW0_VSEG,
  input  logic [2:0]       DMW1_VSEG,
  input  logic [1:0]       CRMD_PLV,
  input  logic             DMW0_PLV0,
  input  logic             DMW1_PLV0,
  input  logic             DMW0_PLV3,
  input  logic             DMW1_PLV3,
  input  logic             op,
  output logic             tlbsrch,
  output logic             tlbrd,
  output logic [31:0]      TLBIDX_data,
  output logic [31:0]      TLBEHI_data,
  output logic [31:0]      TLBELO0_data,
  output logic [31:0]      TLBELO1_data,
  output logic [9:0]       ASID_data,
  output logic             tlbsrch_found,
  output logic [3:0]       match_entry_tlbsrch,
  output logic [`EXCEPT_WIDTH-1:0] mem_exception_i,
  output logic [`EXCEPT_WIDTH-1:0] mem_exception_d,
  output logic             tlb_exception_found_i,
  output logic             tlb_exception_found_d,
  output logic             uncache_i,
  output logic             uncache_d,
  output logic [WIDTH-1:0] paddr_i,
  output logic [WIDTH-1:0] paddr_d
);

  logic [19:0] addr_out_i, addr_out_d;
  logic [1:0] TLB_MAT_i, TLB_MAT_d;

  assign uncache_i = (CRMD_DA & ~(|CRMD_DATF)) | 
                     (CRMD_PG & ((vaddr_i[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLV) & DMW0_PLV0) | (&CRMD_PLV & DMW0_PLV3)) & ~(|DMW0_MAT))
                     | (vaddr_i[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLV) & DMW1_PLV0) | (&CRMD_PLV & DMW1_PLV3)) & ~(|DMW1_MAT)))) | (~(|TLB_MAT_i) & ~tlb_exception_forbid_i);

  assign uncache_d = (CRMD_DA & ~(|CRMD_DATM)) | 
                     (CRMD_PG & ((vaddr_d[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLV) & DMW0_PLV0) | (&CRMD_PLV & DMW0_PLV3)) & ~(|DMW0_MAT))
                     | (vaddr_d[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLV) & DMW1_PLV0) | (&CRMD_PLV & DMW1_PLV3)) & ~(|DMW1_MAT)))) | (~(|TLB_MAT_d) & ~tlb_exception_forbid_d);

  tlb  tlb_inst (
    .clk(clk),
    .rstn(rstn),
    .valid_i(valid_i),
    .valid_d(valid_d),
    .tlb_instr_valid(tlb_instr_valid),
    .func(func),
    .addr_in_i(vaddr_i),
    .addr_in_d(vaddr_d),
    .op(op),
    .csr_asid_changed(csr_asid_changed),
    .TLBEHI_VPPN(TLBEHI_VPPN),
    .TLBIDX(TLBIDX),
    .TLBELO1(TLBELO1),
    .TLBELO2(TLBELO2),
    .CRMD_PLV(CRMD_PLV),
    .ESTATE_Ecode(ESTATE_Ecode),
    .ASID_ASID(ASID_ASID),
    .rand_index(rand_index),
    .rj_data(rj_data),
    .rk_data(rk_data),
    .invtlb_op(invtlb_op),
    .tlb_exception_forbid_i(tlb_exception_forbid_i),
    .tlb_exception_forbid_d(tlb_exception_forbid_d),
    .addr_out_i(addr_out_i),
    .TLB_MAT_i(TLB_MAT_i),
    .addr_out_d(addr_out_d),
    .TLB_MAT_d(TLB_MAT_d),
    .tlbsrch(tlbsrch),
    .tlbrd(tlbrd),
    .TLBIDX_data(TLBIDX_data),
    .TLBEHI_data(TLBEHI_data),
    .TLBELO0_data(TLBELO0_data),
    .TLBELO1_data(TLBELO1_data),
    .ASID_data(ASID_data),
    .tlbsrch_found(tlbsrch_found),
    .match_entry_tlbsrch(match_entry_tlbsrch),
    .mem_exception_i(mem_exception_i),
    .mem_exception_d(mem_exception_d),
    .tlb_exception_found_i(tlb_exception_found_i),
    .tlb_exception_found_d(tlb_exception_found_d)
  );

  logic tlb_exception_forbid_i, tlb_exception_forbid_d;

  always @(*) begin
    if (CRMD_DA) begin
      paddr_i = vaddr_i;
      tlb_exception_forbid_i = 1'b1;
    end
    else if (CRMD_PG) begin
      if ((vaddr_i[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLV) & DMW0_PLV0) | (&CRMD_PLV & DMW0_PLV3)))) begin
        paddr_i = {DMW0_PSEG, vaddr_i[WIDTH-4:0]};
        tlb_exception_forbid_i = 1'b1;
      end
      else if ((vaddr_i[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLV) & DMW1_PLV0) | (&CRMD_PLV & DMW1_PLV3)))) begin
        paddr_i = {DMW1_PSEG, vaddr_i[WIDTH-4:0]};
        tlb_exception_forbid_i = 1'b1;
      end
      else begin
        paddr_i = addr_out_i;
        tlb_exception_forbid_i = 1'b0;
      end
    end
    else begin
      paddr_i = addr_out_i;
      tlb_exception_forbid_i = 1'b0;
    end
      
    if (CRMD_DA) begin
      paddr_d = vaddr_d;
      tlb_exception_forbid_d = 1'b1;
    end
    else if (CRMD_PG) begin
      if ((vaddr_d[WIDTH-1:WIDTH-3]==DMW0_VSEG & ((~(|CRMD_PLV) & DMW0_PLV0) | (&CRMD_PLV & DMW0_PLV3)))) begin
        paddr_d = {DMW0_PSEG, vaddr_d[WIDTH-4:0]};
        tlb_exception_forbid_d = 1'b1;
      end
      else if ((vaddr_d[WIDTH-1:WIDTH-3]==DMW1_VSEG & ((~(|CRMD_PLV) & DMW1_PLV0) | (&CRMD_PLV & DMW1_PLV3)))) begin
        paddr_d = {DMW1_PSEG, vaddr_d[WIDTH-4:0]};
        tlb_exception_forbid_d = 1'b1;
      end
      else begin
        paddr_d = addr_out_d;
        tlb_exception_forbid_d = 1'b0;
      end
    end
    else begin
      paddr_d = addr_out_d;
      tlb_exception_forbid_d = 1'b0;
    end
  end

endmodule