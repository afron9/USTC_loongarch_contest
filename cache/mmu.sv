module mmu #(
  parameter WIDTH = 32
)(
  input logic [WIDTH-1:0] vaddr,
  output logic [WIDTH-1:0] paddr,
  output logic uncache
);

  assign paddr = vaddr;
  assign uncache = 1'b0;
  
endmodule