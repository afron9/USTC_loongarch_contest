`timescale 1ns / 1ps
module decode_cache (
  input logic [13:0] code,
  input logic        valid,
  output logic [1:0] load_type_infer,
  output logic [1:0] store_type_sb,
  output logic       cacop_en_sb,
  output logic       sign_extend_infer,
  output logic       valid_infer,
  output logic       valid_sb,
  output logic       llbit_check
);

  assign load_type_infer[0] = (code[6] & ~code[7]) | code[11];
  assign load_type_infer[1] = code[7]; 
  assign store_type_sb[0] = code[1] & ~code[2];
  assign store_type_sb[1] = code[2];
  assign cacop_en_sb = code[12] & valid;
  assign sign_extend_infer = code[5];
  assign valid_infer = (code[5] | code[10]) & valid;
  assign valid_sb = ~valid_infer & valid;
  assign llbit_check = code[4];

endmodule