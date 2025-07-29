`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/04 22:32:44
// Design Name: 
// Module Name: pRAT
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module RAT(
    
    input logic clock,
    input logic reset,

    // input logic reg
    // rj_0, rk_0, rd_0 of three instructions
    input logic [4:0] rj_0,
    input logic [4:0] rk_0,
    input logic [4:0] rd_0,
    input logic [4:0] rj_1,
    input logic [4:0] rk_1,
    input logic [4:0] rd_1,
    input logic [4:0] rj_2,
    input logic [4:0] rk_2,
    input logic [4:0] rd_2,
    // input rdVld signals
    input logic rdVld_0,
    input logic rdVld_1,
    input logic rdVld_2,
    // dispatching Preg
    input logic [6:0] prd_0,
                      prd_1,
                      prd_2,
    // renaming Preg & old rd Preg
    output logic [6:0] prj_0,
                       prj_1,
                       prj_2,
                       prk_0,
                       prk_1,
                       prk_2,
                       pprd_0,
                       pprd_1,
                       pprd_2,
    // commit signals
    input       cmt_rdVld_0,
                cmt_rdVld_1,
    input [4:0] cmt_rd_0,
                cmt_rd_1,
    input [6:0] cmt_prd_0,
                cmt_prd_1,
    input       cmt_flush

    `ifdef DIFFTEST_EN
    ,
    output logic [6:0]reg_logic[0:31]
    `endif
    );
    // PRAT
    reg [6:0] ratRnm_0;
    reg [6:0] ratRnm_1;
    reg [6:0] ratRnm_2;
    reg [6:0] ratRnm_3;
    reg [6:0] ratRnm_4;
    reg [6:0] ratRnm_5;
    reg [6:0] ratRnm_6;
    reg [6:0] ratRnm_7;
    reg [6:0] ratRnm_8;
    reg [6:0] ratRnm_9;
    reg [6:0] ratRnm_10;
    reg [6:0] ratRnm_11;
    reg [6:0] ratRnm_12;
    reg [6:0] ratRnm_13;
    reg [6:0] ratRnm_14;
    reg [6:0] ratRnm_15;
    reg [6:0] ratRnm_16;
    reg [6:0] ratRnm_17;
    reg [6:0] ratRnm_18;
    reg [6:0] ratRnm_19;
    reg [6:0] ratRnm_20;
    reg [6:0] ratRnm_21;
    reg [6:0] ratRnm_22;
    reg [6:0] ratRnm_23;
    reg [6:0] ratRnm_24;
    reg [6:0] ratRnm_25;
    reg [6:0] ratRnm_26;
    reg [6:0] ratRnm_27;
    reg [6:0] ratRnm_28;
    reg [6:0] ratRnm_29;
    reg [6:0] ratRnm_30;
    reg [6:0] ratRnm_31;

    // aRatCmt
    reg [6:0] ratCmt_0;
    reg [6:0] ratCmt_1;
    reg [6:0] ratCmt_2;
    reg [6:0] ratCmt_3;
    reg [6:0] ratCmt_4;
    reg [6:0] ratCmt_5;
    reg [6:0] ratCmt_6;
    reg [6:0] ratCmt_7;
    reg [6:0] ratCmt_8;
    reg [6:0] ratCmt_9;
    reg [6:0] ratCmt_10;
    reg [6:0] ratCmt_11;
    reg [6:0] ratCmt_12;
    reg [6:0] ratCmt_13;
    reg [6:0] ratCmt_14;
    reg [6:0] ratCmt_15;
    reg [6:0] ratCmt_16;
    reg [6:0] ratCmt_17;
    reg [6:0] ratCmt_18;
    reg [6:0] ratCmt_19;
    reg [6:0] ratCmt_20;
    reg [6:0] ratCmt_21;
    reg [6:0] ratCmt_22;
    reg [6:0] ratCmt_23;
    reg [6:0] ratCmt_24;
    reg [6:0] ratCmt_25;
    reg [6:0] ratCmt_26;
    reg [6:0] ratCmt_27;
    reg [6:0] ratCmt_28;
    reg [6:0] ratCmt_29;
    reg [6:0] ratCmt_30;
    reg [6:0] ratCmt_31;

    reg [6:0] casez_tmp;
    // 读出ri_0对应的值
    always @(*) begin
        casez(rj_0)
        5'b00000:
            casez_tmp = ratRnm_0;
        5'b00001:
            casez_tmp = ratRnm_1;
        5'b00010:
            casez_tmp = ratRnm_2;
        5'b00011:
            casez_tmp = ratRnm_3;
        5'b00100:
            casez_tmp = ratRnm_4;
        5'b00101:
            casez_tmp = ratRnm_5;
        5'b00110:
            casez_tmp = ratRnm_6;
        5'b00111:
            casez_tmp = ratRnm_7;
        5'b01000:
            casez_tmp = ratRnm_8;
        5'b01001:
            casez_tmp = ratRnm_9;
        5'b01010:
            casez_tmp = ratRnm_10;
        5'b01011:
            casez_tmp = ratRnm_11;
        5'b01100:
            casez_tmp = ratRnm_12;
        5'b01101:
            casez_tmp = ratRnm_13;
        5'b01110:
            casez_tmp = ratRnm_14;
        5'b01111:
            casez_tmp = ratRnm_15;
        5'b10000:
            casez_tmp = ratRnm_16;
        5'b10001:
            casez_tmp = ratRnm_17;
        5'b10010:
            casez_tmp = ratRnm_18;
        5'b10011:
            casez_tmp = ratRnm_19;
        5'b10100:
            casez_tmp = ratRnm_20;
        5'b10101:
            casez_tmp = ratRnm_21;
        5'b10110:
            casez_tmp = ratRnm_22;
        5'b10111:
            casez_tmp = ratRnm_23;
        5'b11000:
            casez_tmp = ratRnm_24;
        5'b11001:
            casez_tmp = ratRnm_25;
        5'b11010:
            casez_tmp = ratRnm_26;
        5'b11011:
            casez_tmp = ratRnm_27;
        5'b11100:
            casez_tmp = ratRnm_28;
        5'b11101:
            casez_tmp = ratRnm_29;
        5'b11110:
            casez_tmp = ratRnm_30;
        default:
            casez_tmp = ratRnm_31;
        endcase
    end

    // 读出rj_1的值

    reg [6:0] casez_tmp_0;
    always @(*) begin
        casez(rj_1)
        5'b00000:
            casez_tmp_0 = ratRnm_0;
        5'b00001:
            casez_tmp_0 = ratRnm_1;
        5'b00010:
            casez_tmp_0 = ratRnm_2;
        5'b00011:
            casez_tmp_0 = ratRnm_3;
        5'b00100:
            casez_tmp_0 = ratRnm_4;
        5'b00101:
            casez_tmp_0 = ratRnm_5;
        5'b00110:
            casez_tmp_0 = ratRnm_6;
        5'b00111:
            casez_tmp_0 = ratRnm_7;
        5'b01000:
            casez_tmp_0 = ratRnm_8;
        5'b01001:
            casez_tmp_0 = ratRnm_9;
        5'b01010:
            casez_tmp_0 = ratRnm_10;
        5'b01011:
            casez_tmp_0 = ratRnm_11;
        5'b01100:
            casez_tmp_0 = ratRnm_12;
        5'b01101:
            casez_tmp_0 = ratRnm_13;
        5'b01110:
            casez_tmp_0 = ratRnm_14;
        5'b01111:
            casez_tmp_0 = ratRnm_15;
        5'b10000:
            casez_tmp_0 = ratRnm_16;
        5'b10001:
            casez_tmp_0 = ratRnm_17;
        5'b10010:
            casez_tmp_0 = ratRnm_18;
        5'b10011:
            casez_tmp_0 = ratRnm_19;
        5'b10100:
            casez_tmp_0 = ratRnm_20;
        5'b10101:
            casez_tmp_0 = ratRnm_21;
        5'b10110:
            casez_tmp_0 = ratRnm_22;
        5'b10111:
            casez_tmp_0 = ratRnm_23;
        5'b11000:
            casez_tmp_0 = ratRnm_24;
        5'b11001:
            casez_tmp_0 = ratRnm_25;
        5'b11010:
            casez_tmp_0 = ratRnm_26;
        5'b11011:
            casez_tmp_0 = ratRnm_27;
        5'b11100:
            casez_tmp_0 = ratRnm_28;
        5'b11101:
            casez_tmp_0 = ratRnm_29;
        5'b11110:
            casez_tmp_0 = ratRnm_30;
        default:
            casez_tmp_0 = ratRnm_31;
        endcase
    end

    // 读出rj_2的值

    reg [6:0] casez_tmp_1;
    always @(*) begin
        casez(rj_2)
        5'b00000:
            casez_tmp_1 = ratRnm_0;
        5'b00001:
            casez_tmp_1 = ratRnm_1;
        5'b00010:
            casez_tmp_1 = ratRnm_2;
        5'b00011:
            casez_tmp_1 = ratRnm_3;
        5'b00100:
            casez_tmp_1 = ratRnm_4;
        5'b00101:
            casez_tmp_1 = ratRnm_5;
        5'b00110:
            casez_tmp_1 = ratRnm_6;
        5'b00111:
            casez_tmp_1 = ratRnm_7;
        5'b01000:
            casez_tmp_1 = ratRnm_8;
        5'b01001:
            casez_tmp_1 = ratRnm_9;
        5'b01010:
            casez_tmp_1 = ratRnm_10;
        5'b01011:
            casez_tmp_1 = ratRnm_11;
        5'b01100:
            casez_tmp_1 = ratRnm_12;
        5'b01101:
            casez_tmp_1 = ratRnm_13;
        5'b01110:
            casez_tmp_1 = ratRnm_14;
        5'b01111:
            casez_tmp_1 = ratRnm_15;
        5'b10000:
            casez_tmp_1 = ratRnm_16;
        5'b10001:
            casez_tmp_1 = ratRnm_17;
        5'b10010:
            casez_tmp_1 = ratRnm_18;
        5'b10011:
            casez_tmp_1 = ratRnm_19;
        5'b10100:
            casez_tmp_1 = ratRnm_20;
        5'b10101:
            casez_tmp_1 = ratRnm_21;
        5'b10110:
            casez_tmp_1 = ratRnm_22;
        5'b10111:
            casez_tmp_1 = ratRnm_23;
        5'b11000:
            casez_tmp_1 = ratRnm_24;
        5'b11001:
            casez_tmp_1 = ratRnm_25;
        5'b11010:
            casez_tmp_1 = ratRnm_26;
        5'b11011:
            casez_tmp_1 = ratRnm_27;
        5'b11100:
            casez_tmp_1 = ratRnm_28;
        5'b11101:
            casez_tmp_1 = ratRnm_29;
        5'b11110:
            casez_tmp_1 = ratRnm_30;
        default:
            casez_tmp_1 = ratRnm_31;
        endcase
    end
// 读出rk_0的值
    reg [6:0] casez_tmp_2;
    always @(*) begin
        casez(rk_0)
        5'b00000:
            casez_tmp_2 = ratRnm_0;
        5'b00001:
            casez_tmp_2 = ratRnm_1;
        5'b00010:
            casez_tmp_2 = ratRnm_2;
        5'b00011:
            casez_tmp_2 = ratRnm_3;
        5'b00100:
            casez_tmp_2 = ratRnm_4;
        5'b00101:
            casez_tmp_2 = ratRnm_5;
        5'b00110:
            casez_tmp_2 = ratRnm_6;
        5'b00111:
            casez_tmp_2 = ratRnm_7;
        5'b01000:
            casez_tmp_2 = ratRnm_8;
        5'b01001:
            casez_tmp_2 = ratRnm_9;
        5'b01010:
            casez_tmp_2 = ratRnm_10;
        5'b01011:
            casez_tmp_2 = ratRnm_11;
        5'b01100:
            casez_tmp_2 = ratRnm_12;
        5'b01101:
            casez_tmp_2 = ratRnm_13;
        5'b01110:
            casez_tmp_2 = ratRnm_14;
        5'b01111:
            casez_tmp_2 = ratRnm_15;
        5'b10000:
            casez_tmp_2 = ratRnm_16;
        5'b10001:
            casez_tmp_2 = ratRnm_17;
        5'b10010:
            casez_tmp_2 = ratRnm_18;
        5'b10011:
            casez_tmp_2 = ratRnm_19;
        5'b10100:
            casez_tmp_2 = ratRnm_20;
        5'b10101:
            casez_tmp_2 = ratRnm_21;
        5'b10110:
            casez_tmp_2 = ratRnm_22;
        5'b10111:
            casez_tmp_2 = ratRnm_23;
        5'b11000:
            casez_tmp_2 = ratRnm_24;
        5'b11001:
            casez_tmp_2 = ratRnm_25;
        5'b11010:
            casez_tmp_2 = ratRnm_26;
        5'b11011:
            casez_tmp_2 = ratRnm_27;
        5'b11100:
            casez_tmp_2 = ratRnm_28;
        5'b11101:
            casez_tmp_2 = ratRnm_29;
        5'b11110:
            casez_tmp_2 = ratRnm_30;
        default:
            casez_tmp_2 = ratRnm_31;
        endcase
    end
    // 读出rk_1的值
    reg [6:0] casez_tmp_3;
    always @(*) begin
        casez(rk_1)
        5'b00000:
            casez_tmp_3 = ratRnm_0;
        5'b00001:
            casez_tmp_3 = ratRnm_1;
        5'b00010:
            casez_tmp_3 = ratRnm_2;
        5'b00011:
            casez_tmp_3 = ratRnm_3;
        5'b00100:
            casez_tmp_3 = ratRnm_4;
        5'b00101:
            casez_tmp_3 = ratRnm_5;
        5'b00110:
            casez_tmp_3 = ratRnm_6;
        5'b00111:
            casez_tmp_3 = ratRnm_7;
        5'b01000:
            casez_tmp_3 = ratRnm_8;
        5'b01001:
            casez_tmp_3 = ratRnm_9;
        5'b01010:
            casez_tmp_3 = ratRnm_10;
        5'b01011:
            casez_tmp_3 = ratRnm_11;
        5'b01100:
            casez_tmp_3 = ratRnm_12;
        5'b01101:
            casez_tmp_3 = ratRnm_13;
        5'b01110:
            casez_tmp_3 = ratRnm_14;
        5'b01111:
            casez_tmp_3 = ratRnm_15;
        5'b10000:
            casez_tmp_3 = ratRnm_16;
        5'b10001:
            casez_tmp_3 = ratRnm_17;
        5'b10010:
            casez_tmp_3 = ratRnm_18;
        5'b10011:
            casez_tmp_3 = ratRnm_19;
        5'b10100:
            casez_tmp_3 = ratRnm_20;
        5'b10101:
            casez_tmp_3 = ratRnm_21;
        5'b10110:
            casez_tmp_3 = ratRnm_22;
        5'b10111:
            casez_tmp_3 = ratRnm_23;
        5'b11000:
            casez_tmp_3 = ratRnm_24;
        5'b11001:
            casez_tmp_3 = ratRnm_25;
        5'b11010:
            casez_tmp_3 = ratRnm_26;
        5'b11011:
            casez_tmp_3 = ratRnm_27;
        5'b11100:
            casez_tmp_3 = ratRnm_28;
        5'b11101:
            casez_tmp_3 = ratRnm_29;
        5'b11110:
            casez_tmp_3 = ratRnm_30;
        default:
            casez_tmp_3 = ratRnm_31;
        endcase
    end
    // 读出rk_2的值
    reg [6:0] casez_tmp_4;
  always @(*) begin
    casez (rk_2)
      5'b00000:
        casez_tmp_4 = ratRnm_0;
      5'b00001:
        casez_tmp_4 = ratRnm_1;
      5'b00010:
        casez_tmp_4 = ratRnm_2;
      5'b00011:
        casez_tmp_4 = ratRnm_3;
      5'b00100:
        casez_tmp_4 = ratRnm_4;
      5'b00101:
        casez_tmp_4 = ratRnm_5;
      5'b00110:
        casez_tmp_4 = ratRnm_6;
      5'b00111:
        casez_tmp_4 = ratRnm_7;
      5'b01000:
        casez_tmp_4 = ratRnm_8;
      5'b01001:
        casez_tmp_4 = ratRnm_9;
      5'b01010:
        casez_tmp_4 = ratRnm_10;
      5'b01011:
        casez_tmp_4 = ratRnm_11;
      5'b01100:
        casez_tmp_4 = ratRnm_12;
      5'b01101:
        casez_tmp_4 = ratRnm_13;
      5'b01110:
        casez_tmp_4 = ratRnm_14;
      5'b01111:
        casez_tmp_4 = ratRnm_15;
      5'b10000:
        casez_tmp_4 = ratRnm_16;
      5'b10001:
        casez_tmp_4 = ratRnm_17;
      5'b10010:
        casez_tmp_4 = ratRnm_18;
      5'b10011:
        casez_tmp_4 = ratRnm_19;
      5'b10100:
        casez_tmp_4 = ratRnm_20;
      5'b10101:
        casez_tmp_4 = ratRnm_21;
      5'b10110:
        casez_tmp_4 = ratRnm_22;
      5'b10111:
        casez_tmp_4 = ratRnm_23;
      5'b11000:
        casez_tmp_4 = ratRnm_24;
      5'b11001:
        casez_tmp_4 = ratRnm_25;
      5'b11010:
        casez_tmp_4 = ratRnm_26;
      5'b11011:
        casez_tmp_4 = ratRnm_27;
      5'b11100:
        casez_tmp_4 = ratRnm_28;
      5'b11101:
        casez_tmp_4 = ratRnm_29;
      5'b11110:
        casez_tmp_4 = ratRnm_30;
      default:
        casez_tmp_4 = ratRnm_31;
    endcase
  end // always @(*)
// 读出rd_0的值,对应old Preg
  reg [6:0] casez_tmp_5;
  always @(*) begin
    casez (rd_0)
      5'b00000:
        casez_tmp_5 = ratRnm_0;
      5'b00001:
        casez_tmp_5 = ratRnm_1;
      5'b00010:
        casez_tmp_5 = ratRnm_2;
      5'b00011:
        casez_tmp_5 = ratRnm_3;
      5'b00100:
        casez_tmp_5 = ratRnm_4;
      5'b00101:
        casez_tmp_5 = ratRnm_5;
      5'b00110:
        casez_tmp_5 = ratRnm_6;
      5'b00111:
        casez_tmp_5 = ratRnm_7;
      5'b01000:
        casez_tmp_5 = ratRnm_8;
      5'b01001:
        casez_tmp_5 = ratRnm_9;
      5'b01010:
        casez_tmp_5 = ratRnm_10;
      5'b01011:
        casez_tmp_5 = ratRnm_11;
      5'b01100:
        casez_tmp_5 = ratRnm_12;
      5'b01101:
        casez_tmp_5 = ratRnm_13;
      5'b01110:
        casez_tmp_5 = ratRnm_14;
      5'b01111:
        casez_tmp_5 = ratRnm_15;
      5'b10000:
        casez_tmp_5 = ratRnm_16;
      5'b10001:
        casez_tmp_5 = ratRnm_17;
      5'b10010:
        casez_tmp_5 = ratRnm_18;
      5'b10011:
        casez_tmp_5 = ratRnm_19;
      5'b10100:
        casez_tmp_5 = ratRnm_20;
      5'b10101:
        casez_tmp_5 = ratRnm_21;
      5'b10110:
        casez_tmp_5 = ratRnm_22;
      5'b10111:
        casez_tmp_5 = ratRnm_23;
      5'b11000:
        casez_tmp_5 = ratRnm_24;
      5'b11001:
        casez_tmp_5 = ratRnm_25;
      5'b11010:
        casez_tmp_5 = ratRnm_26;
      5'b11011:
        casez_tmp_5 = ratRnm_27;
      5'b11100:
        casez_tmp_5 = ratRnm_28;
      5'b11101:
        casez_tmp_5 = ratRnm_29;
      5'b11110:
        casez_tmp_5 = ratRnm_30;
      default:
        casez_tmp_5 = ratRnm_31;
    endcase
  end // always @(*)
    // 读出rd_1的值,对应old Preg

  reg [6:0] casez_tmp_6;
  always @(*) begin
    casez (rd_1)
      5'b00000:
        casez_tmp_6 = ratRnm_0;
      5'b00001:
        casez_tmp_6 = ratRnm_1;
      5'b00010:
        casez_tmp_6 = ratRnm_2;
      5'b00011:
        casez_tmp_6 = ratRnm_3;
      5'b00100:
        casez_tmp_6 = ratRnm_4;
      5'b00101:
        casez_tmp_6 = ratRnm_5;
      5'b00110:
        casez_tmp_6 = ratRnm_6;
      5'b00111:
        casez_tmp_6 = ratRnm_7;
      5'b01000:
        casez_tmp_6 = ratRnm_8;
      5'b01001:
        casez_tmp_6 = ratRnm_9;
      5'b01010:
        casez_tmp_6 = ratRnm_10;
      5'b01011:
        casez_tmp_6 = ratRnm_11;
      5'b01100:
        casez_tmp_6 = ratRnm_12;
      5'b01101:
        casez_tmp_6 = ratRnm_13;
      5'b01110:
        casez_tmp_6 = ratRnm_14;
      5'b01111:
        casez_tmp_6 = ratRnm_15;
      5'b10000:
        casez_tmp_6 = ratRnm_16;
      5'b10001:
        casez_tmp_6 = ratRnm_17;
      5'b10010:
        casez_tmp_6 = ratRnm_18;
      5'b10011:
        casez_tmp_6 = ratRnm_19;
      5'b10100:
        casez_tmp_6 = ratRnm_20;
      5'b10101:
        casez_tmp_6 = ratRnm_21;
      5'b10110:
        casez_tmp_6 = ratRnm_22;
      5'b10111:
        casez_tmp_6 = ratRnm_23;
      5'b11000:
        casez_tmp_6 = ratRnm_24;
      5'b11001:
        casez_tmp_6 = ratRnm_25;
      5'b11010:
        casez_tmp_6 = ratRnm_26;
      5'b11011:
        casez_tmp_6 = ratRnm_27;
      5'b11100:
        casez_tmp_6 = ratRnm_28;
      5'b11101:
        casez_tmp_6 = ratRnm_29;
      5'b11110:
        casez_tmp_6 = ratRnm_30;
      default:
        casez_tmp_6 = ratRnm_31;
    endcase
  end // always @(*)

  reg [6:0] casez_tmp_7;
    // 读出rd_2的值,对应old Preg
  always @(*) begin
    casez (rd_2)
      5'b00000:
        casez_tmp_7 = ratRnm_0;
      5'b00001:
        casez_tmp_7 = ratRnm_1;
      5'b00010:
        casez_tmp_7 = ratRnm_2;
      5'b00011:
        casez_tmp_7 = ratRnm_3;
      5'b00100:
        casez_tmp_7 = ratRnm_4;
      5'b00101:
        casez_tmp_7 = ratRnm_5;
      5'b00110:
        casez_tmp_7 = ratRnm_6;
      5'b00111:
        casez_tmp_7 = ratRnm_7;
      5'b01000:
        casez_tmp_7 = ratRnm_8;
      5'b01001:
        casez_tmp_7 = ratRnm_9;
      5'b01010:
        casez_tmp_7 = ratRnm_10;
      5'b01011:
        casez_tmp_7 = ratRnm_11;
      5'b01100:
        casez_tmp_7 = ratRnm_12;
      5'b01101:
        casez_tmp_7 = ratRnm_13;
      5'b01110:
        casez_tmp_7 = ratRnm_14;
      5'b01111:
        casez_tmp_7 = ratRnm_15;
      5'b10000:
        casez_tmp_7 = ratRnm_16;
      5'b10001:
        casez_tmp_7 = ratRnm_17;
      5'b10010:
        casez_tmp_7 = ratRnm_18;
      5'b10011:
        casez_tmp_7 = ratRnm_19;
      5'b10100:
        casez_tmp_7 = ratRnm_20;
      5'b10101:
        casez_tmp_7 = ratRnm_21;
      5'b10110:
        casez_tmp_7 = ratRnm_22;
      5'b10111:
        casez_tmp_7 = ratRnm_23;
      5'b11000:
        casez_tmp_7 = ratRnm_24;
      5'b11001:
        casez_tmp_7 = ratRnm_25;
      5'b11010:
        casez_tmp_7 = ratRnm_26;
      5'b11011:
        casez_tmp_7 = ratRnm_27;
      5'b11100:
        casez_tmp_7 = ratRnm_28;
      5'b11101:
        casez_tmp_7 = ratRnm_29;
      5'b11110:
        casez_tmp_7 = ratRnm_30;
      default:
        casez_tmp_7 = ratRnm_31;
    endcase
  end // always @(*)

  reg flush_reg;
  always @(posedge clock)   begin
    if(reset) begin
        ratRnm_0 <= 7'h0;
        ratRnm_1 <= 7'h1;
        ratRnm_2 <= 7'h2;
        ratRnm_3 <= 7'h3;
        ratRnm_4 <= 7'h4;
        ratRnm_5 <= 7'h5;
        ratRnm_6 <= 7'h6;
        ratRnm_7 <= 7'h7;
        ratRnm_8 <= 7'h8;
        ratRnm_9 <= 7'h9;
        ratRnm_10 <= 7'hA;
        ratRnm_11 <= 7'hB;
        ratRnm_12 <= 7'hC;
        ratRnm_13 <= 7'hD;
        ratRnm_14 <= 7'hE;
        ratRnm_15 <= 7'hF;
        ratRnm_16 <= 7'h10;
        ratRnm_17 <= 7'h11;
        ratRnm_18 <= 7'h12;
        ratRnm_19 <= 7'h13;
        ratRnm_20 <= 7'h14;
        ratRnm_21 <= 7'h15;
        ratRnm_22 <= 7'h16;
        ratRnm_23 <= 7'h17;
        ratRnm_24 <= 7'h18;
        ratRnm_25 <= 7'h19;
        ratRnm_26 <= 7'h1A;
        ratRnm_27 <= 7'h1B;
        ratRnm_28 <= 7'h1C;
        ratRnm_29 <= 7'h1D;
        ratRnm_30 <= 7'h1E;
        ratRnm_31 <= 7'h1F;
        ratCmt_0 <= 7'h0;
        ratCmt_1 <= 7'h1;
        ratCmt_2 <= 7'h2;
        ratCmt_3 <= 7'h3;
        ratCmt_4 <= 7'h4;
        ratCmt_5 <= 7'h5;
        ratCmt_6 <= 7'h6;
        ratCmt_7 <= 7'h7;
        ratCmt_8 <= 7'h8;
        ratCmt_9 <= 7'h9;
        ratCmt_10 <= 7'hA;
        ratCmt_11 <= 7'hB;
        ratCmt_12 <= 7'hC;
        ratCmt_13 <= 7'hD;
        ratCmt_14 <= 7'hE;
        ratCmt_15 <= 7'hF;
        ratCmt_16 <= 7'h10;
        ratCmt_17 <= 7'h11;
        ratCmt_18 <= 7'h12;
        ratCmt_19 <= 7'h13;
        ratCmt_20 <= 7'h14;
        ratCmt_21 <= 7'h15;
        ratCmt_22 <= 7'h16;
        ratCmt_23 <= 7'h17;
        ratCmt_24 <= 7'h18;
        ratCmt_25 <= 7'h19;
        ratCmt_26 <= 7'h1A;
        ratCmt_27 <= 7'h1B;
        ratCmt_28 <= 7'h1C;
        ratCmt_29 <= 7'h1D;
        ratCmt_30 <= 7'h1E;
        ratCmt_31 <= 7'h1F;
        flush_reg <= 1'b0;
    end
    else begin
        if(flush_reg) begin //flush逻辑：用aRat替换sRat
            ratRnm_0 <= ratCmt_0;
            ratRnm_1 <= ratCmt_1;
            ratRnm_2 <= ratCmt_2;
            ratRnm_3 <= ratCmt_3;
            ratRnm_4 <= ratCmt_4;
            ratRnm_5 <= ratCmt_5;
            ratRnm_6 <= ratCmt_6;
            ratRnm_7 <= ratCmt_7;
            ratRnm_8 <= ratCmt_8;
            ratRnm_9 <= ratCmt_9;
            ratRnm_10 <= ratCmt_10;
            ratRnm_11 <= ratCmt_11;
            ratRnm_12 <= ratCmt_12;
            ratRnm_13 <= ratCmt_13;
            ratRnm_14 <= ratCmt_14;
            ratRnm_15 <= ratCmt_15;
            ratRnm_16 <= ratCmt_16;
            ratRnm_17 <= ratCmt_17;
            ratRnm_18 <= ratCmt_18;
            ratRnm_19 <= ratCmt_19;
            ratRnm_20 <= ratCmt_20;
            ratRnm_21 <= ratCmt_21;
            ratRnm_22 <= ratCmt_22;
            ratRnm_23 <= ratCmt_23;
            ratRnm_24 <= ratCmt_24;
            ratRnm_25 <= ratCmt_25;
            ratRnm_26 <= ratCmt_26;
            ratRnm_27 <= ratCmt_27;
            ratRnm_28 <= ratCmt_28;
            ratRnm_29 <= ratCmt_29;
            ratRnm_30 <= ratCmt_30;
            ratRnm_31 <= ratCmt_31;
        end
    else begin
        // 写ratRnm_0
        if(rdVld_2 & rd_2 == 5'h0) begin
            ratRnm_0 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h0) begin
            ratRnm_0 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h0) begin
            ratRnm_0 <= prd_0;
        end
        // 写ratRnm_1
        if(rdVld_2 & rd_2 == 5'h1) begin
            ratRnm_1 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h1) begin
            ratRnm_1 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h1) begin
            ratRnm_1 <= prd_0;
        end
        // 写ratRnm_2
        if(rdVld_2 & rd_2 == 5'h2) begin
            ratRnm_2 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h2) begin
            ratRnm_2 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h2) begin
            ratRnm_2 <= prd_0;
        end
        // 写ratRnm_3
        if(rdVld_2 & rd_2 == 5'h3) begin
            ratRnm_3 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h3) begin
            ratRnm_3 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h3) begin
            ratRnm_3 <= prd_0;
        end
        // 写ratRnm_4
        if(rdVld_2 & rd_2 == 5'h4) begin
            ratRnm_4 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h4) begin
            ratRnm_4 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h4) begin
            ratRnm_4 <= prd_0;
        end
        // 写ratRnm_5
        if(rdVld_2 & rd_2 == 5'h5) begin
            ratRnm_5 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h5) begin
            ratRnm_5 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h5) begin
            ratRnm_5 <= prd_0;
        end
        // 写ratRnm_6
        if(rdVld_2 & rd_2 == 5'h6) begin
            ratRnm_6 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h6) begin
            ratRnm_6 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h6) begin
            ratRnm_6 <= prd_0;
        end
        // 写ratRnm_7
        if(rdVld_2 & rd_2 == 5'h7) begin
            ratRnm_7 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h7) begin
            ratRnm_7 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h7) begin
            ratRnm_7 <= prd_0;
        end
        // 写ratRnm_8
        if(rdVld_2 & rd_2 == 5'h8) begin
            ratRnm_8 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h8) begin
            ratRnm_8 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h8) begin
            ratRnm_8 <= prd_0;
        end
        // 写ratRnm_9
        if(rdVld_2 & rd_2 == 5'h9) begin
            ratRnm_9 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h9) begin
            ratRnm_9 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h9) begin
            ratRnm_9 <= prd_0;
        end
        // 写ratRnm_10
        if(rdVld_2 & rd_2 == 5'hA) begin
            ratRnm_10 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'hA) begin
            ratRnm_10 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'hA) begin
            ratRnm_10 <= prd_0;
        end
        // 写ratRnm_11
        if(rdVld_2 & rd_2 == 5'hB) begin
            ratRnm_11 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'hB) begin
            ratRnm_11 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'hB) begin
            ratRnm_11 <= prd_0;
        end
        // 写ratRnm_12
        if(rdVld_2 & rd_2 == 5'hC) begin
            ratRnm_12 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'hC) begin
            ratRnm_12 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'hC) begin
            ratRnm_12 <= prd_0;
        end
        // 写ratRnm_13
        if(rdVld_2 & rd_2 == 5'hD) begin
            ratRnm_13 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'hD) begin
            ratRnm_13 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'hD) begin
            ratRnm_13 <= prd_0;
        end
        // 写ratRnm_14
        if(rdVld_2 & rd_2 == 5'hE) begin
            ratRnm_14 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'hE) begin
            ratRnm_14 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'hE) begin
            ratRnm_14 <= prd_0;
        end
        // 写ratRnm_15
        if(rdVld_2 & rd_2 == 5'hF) begin
            ratRnm_15 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'hF) begin
            ratRnm_15 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'hF) begin
            ratRnm_15 <= prd_0;
        end
        // 写ratRnm_16
        if(rdVld_2 & rd_2 == 5'h10) begin
            ratRnm_16 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h10) begin
            ratRnm_16 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h10) begin
            ratRnm_16 <= prd_0;
        end
        // 写ratRnm_17
        if(rdVld_2 & rd_2 == 5'h11) begin
            ratRnm_17 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h11) begin
            ratRnm_17 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h11) begin
            ratRnm_17 <= prd_0;
        end
        // 写ratRnm_18
        if(rdVld_2 & rd_2 == 5'h12) begin
            ratRnm_18 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h12) begin
            ratRnm_18 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h12) begin
            ratRnm_18 <= prd_0;
        end
        // 写ratRnm_19
        if(rdVld_2 & rd_2 == 5'h13) begin
            ratRnm_19 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h13) begin
            ratRnm_19 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h13) begin
            ratRnm_19 <= prd_0;
        end
        // 写ratRnm_20
        if(rdVld_2 & rd_2 == 5'h14) begin
            ratRnm_20 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h14) begin
            ratRnm_20 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h14) begin
            ratRnm_20 <= prd_0;
        end
        // 写ratRnm_21
        if(rdVld_2 & rd_2 == 5'h15) begin
            ratRnm_21 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h15) begin
            ratRnm_21 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h15) begin
            ratRnm_21 <= prd_0;
        end
        // 写ratRnm_22
        if(rdVld_2 & rd_2 == 5'h16) begin
            ratRnm_22 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h16) begin
            ratRnm_22 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h16) begin
            ratRnm_22 <= prd_0;
        end
        // 写ratRnm_23
        if(rdVld_2 & rd_2 == 5'h17) begin
            ratRnm_23 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h17) begin
            ratRnm_23 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h17) begin
            ratRnm_23 <= prd_0;
        end
        // 写ratRnm_24
        if(rdVld_2 & rd_2 == 5'h18) begin
            ratRnm_24 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h18) begin
            ratRnm_24 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h18) begin
            ratRnm_24 <= prd_0;
        end
        // 写ratRnm_25
        if(rdVld_2 & rd_2 == 5'h19) begin
            ratRnm_25 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h19) begin
            ratRnm_25 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h19) begin
            ratRnm_25 <= prd_0;
        end
        // 写ratRnm_26
        if(rdVld_2 & rd_2 == 5'h1A) begin
            ratRnm_26 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h1A) begin
            ratRnm_26 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h1A) begin
            ratRnm_26 <= prd_0;
        end
        // 写ratRnm_27
        if(rdVld_2 & rd_2 == 5'h1B) begin
            ratRnm_27 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h1B) begin
            ratRnm_27 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h1B) begin
            ratRnm_27 <= prd_0;
        end
        // 写ratRnm_28
        if(rdVld_2 & rd_2 == 5'h1C) begin
            ratRnm_28 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h1C) begin
            ratRnm_28 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h1C) begin
            ratRnm_28 <= prd_0;
        end
        // 写ratRnm_29
        if(rdVld_2 & rd_2 == 5'h1D) begin
            ratRnm_29 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h1D) begin
            ratRnm_29 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h1D) begin
            ratRnm_29 <= prd_0;
        end
        // 写ratRnm_30
        if(rdVld_2 & rd_2 == 5'h1E) begin
            ratRnm_30 <= prd_2;
        end 
        else if(rdVld_1 & rd_1 == 5'h1E) begin
            ratRnm_30 <= prd_1;
        end 
        else if(rdVld_0 & rd_0 == 5'h1E) begin
            ratRnm_30 <= prd_0;
        end
        if(rdVld_2 & (&rd_2)) begin
            ratRnm_31 <= prd_2;
        end 
        else if(rdVld_1 & (&rd_1)) begin
            ratRnm_31 <= prd_1;
        end 
        else if(rdVld_0 & (&rd_0)) begin
            ratRnm_31 <= prd_0;
        end
    end
    // 两条指令都写同一个逻辑寄存器，则将后面的指令赋值
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h0) 
        ratCmt_0 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h0)
        ratCmt_0 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h1) 
        ratCmt_1 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h1)
        ratCmt_1 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h2) 
        ratCmt_2 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h2)
        ratCmt_2 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h3) 
        ratCmt_3 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h3)
        ratCmt_3 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h4)
        ratCmt_4 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h4)
        ratCmt_4 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h5)
        ratCmt_5 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h5)
        ratCmt_5 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h6) 
        ratCmt_6 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h6)
        ratCmt_6 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h7) 
        ratCmt_7 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h7)
        ratCmt_7 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h8) 
        ratCmt_8 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h8)
        ratCmt_8 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h9) 
        ratCmt_9 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h9)
        ratCmt_9 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'hA) 
        ratCmt_10 <= cmt_prd_1;
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'hA)
        ratCmt_10 <= cmt_prd_0;
    if(cmt_rdVld_1 && cmt_rd_1 == 5'hB) 
        ratCmt_11 <= cmt_prd_1; // Updated handling for rd_1 == 5'hB
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'hB)
        ratCmt_11 <= cmt_prd_0; // Updated handling for rd_0 == 5'hB
    if(cmt_rdVld_1 && cmt_rd_1 == 5'hC) 
        ratCmt_12 <= cmt_prd_1; // Updated handling for rd_1 == 5'hC
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'hC)
        ratCmt_12 <= cmt_prd_0; // Updated handling for rd_0 == 5'hC
    if(cmt_rdVld_1 && cmt_rd_1 == 5'hD) 
        ratCmt_13 <= cmt_prd_1; // Updated handling for rd_1 == 5'hD
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'hD)
        ratCmt_13 <= cmt_prd_0; // Updated handling for rd_0 == 5'hD
    if(cmt_rdVld_1 && cmt_rd_1 == 5'hE) 
        ratCmt_14 <= cmt_prd_1; // Updated handling for rd_1 == 5'hE
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'hE)
        ratCmt_14 <= cmt_prd_0; // Updated handling for rd_0 == 5'hE
    if(cmt_rdVld_1 && cmt_rd_1 == 5'hF) 
        ratCmt_15 <= cmt_prd_1; // Updated handling for rd_1 == 5'hF
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'hF)
        ratCmt_15 <= cmt_prd_0; // Updated handling for rd_0 == 5'hF
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h10) 
        ratCmt_16 <= cmt_prd_1; // Updated handling for rd_1 == 5'h10
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h10)
        ratCmt_16 <= cmt_prd_0; // Added handling for rd_0 == 5'h10
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h11) 
        ratCmt_17 <= cmt_prd_1; // Added handling for rd_1 == 5'h11
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h11)
        ratCmt_17 <= cmt_prd_0; // Added handling for rd_0 == 5'h11
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h12) 
        ratCmt_18 <= cmt_prd_1; // Added handling for rd_1 == 5'h12
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h12)
        ratCmt_18 <= cmt_prd_0; // Added handling for rd_0 == 5'h12
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h13) 
        ratCmt_19 <= cmt_prd_1; // Added handling for rd_1 == 5'h13
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h13)
        ratCmt_19 <= cmt_prd_0; // Added handling for rd_0 == 5'h13
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h14)
        ratCmt_20 <= cmt_prd_1; // Added handling for rd_1 == 5'h14
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h14)
        ratCmt_20 <= cmt_prd_0; // Added handling for rd_0 == 5'h14
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h15)
        ratCmt_21 <= cmt_prd_1; // Added handling for rd_1 == 5'h15
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h15)
        ratCmt_21 <= cmt_prd_0; // Added handling for rd_0 == 5'h15
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h16)
        ratCmt_22 <= cmt_prd_1; // Added handling for rd_1 == 5'h16
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h16)
        ratCmt_22 <= cmt_prd_0; // Added handling for rd_0 == 5'h16
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h17)
        ratCmt_23 <= cmt_prd_1; // Added handling for rd_1 == 5'h17
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h17)
        ratCmt_23 <= cmt_prd_0; // Added handling for rd_0 == 5'h17
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h18)
        ratCmt_24 <= cmt_prd_1; // Added handling for rd_1 == 5'h18
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h18)
        ratCmt_24 <= cmt_prd_0; // Added handling for rd_0 == 5'h18
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h19)
        ratCmt_25 <= cmt_prd_1; // Added handling for rd_1 == 5'h19
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h19)
        ratCmt_25 <= cmt_prd_0; // Added handling for rd_0 == 5'h19
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h1A)
        ratCmt_26 <= cmt_prd_1; // Added handling for rd_1 == 5'h1A
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h1A)
        ratCmt_26 <= cmt_prd_0; // Added handling for rd_0 == 5'h1A
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h1B)
        ratCmt_27 <= cmt_prd_1; // Added handling for rd_1 == 5'h1B
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h1B)
        ratCmt_27 <= cmt_prd_0; // Added handling for rd_0 == 5'h1B
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h1C)
        ratCmt_28 <= cmt_prd_1; // Added handling for rd_1 == 5'h1C
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h1C)
        ratCmt_28 <= cmt_prd_0; // Added handling for rd_0 == 5'h1C
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h1D)
        ratCmt_29 <= cmt_prd_1; // Added handling for rd_1 == 5'h1D
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h1D)
        ratCmt_29 <= cmt_prd_0; // Added handling for rd_0 == 5'h1D
    if(cmt_rdVld_1 && cmt_rd_1 == 5'h1E)
        ratCmt_30 <= cmt_prd_1; // Added handling for rd_1 == 5'h1E
    else if(cmt_rdVld_0 && cmt_rd_0 == 5'h1E)
        ratCmt_30 <= cmt_prd_0; // Added handling for rd_0 == 5'h1E
    if(cmt_rdVld_1 && (&cmt_rd_1))
        ratCmt_31 <= cmt_prd_1; // Added handling for rd_1 == 5'h1F
    else if(cmt_rdVld_0 && (&cmt_rd_0))
        ratCmt_31 <= cmt_prd_0; // Added handling for rd_0 == 5'h1F
    flush_reg <= cmt_flush;
    end
  end

  assign prj_0 = casez_tmp;
  assign prj_1 = casez_tmp_0;
  assign prj_2 = casez_tmp_1;
  assign prk_0 = casez_tmp_2;
  assign prk_1 = casez_tmp_3;
  assign prk_2 = casez_tmp_4;
//   old  Preg
  assign pprd_0 = casez_tmp_5;
  assign pprd_1 = casez_tmp_6;
  assign pprd_2 = casez_tmp_7;


  `ifdef DIFFTEST_EN
  assign reg_logic[0] = ratCmt_0;
  assign reg_logic[1] = ratCmt_1;
  assign reg_logic[2] = ratCmt_2;
  assign reg_logic[3] = ratCmt_3;
  assign reg_logic[4] = ratCmt_4;
  assign reg_logic[5] = ratCmt_5;
  assign reg_logic[6] = ratCmt_6;
  assign reg_logic[7] = ratCmt_7;
  assign reg_logic[8] = ratCmt_8;
  assign reg_logic[9] = ratCmt_9;
  assign reg_logic[10] = ratCmt_10;
  assign reg_logic[11] = ratCmt_11;
  assign reg_logic[12] = ratCmt_12;
  assign reg_logic[13] = ratCmt_13;
  assign reg_logic[14] = ratCmt_14;
  assign reg_logic[15] = ratCmt_15;
  assign reg_logic[16] = ratCmt_16;
  assign reg_logic[17] = ratCmt_17;
  assign reg_logic[18] = ratCmt_18;
  assign reg_logic[19] = ratCmt_19;
  assign reg_logic[20] = ratCmt_20;
  assign reg_logic[21] = ratCmt_21;
  assign reg_logic[22] = ratCmt_22;
  assign reg_logic[23] = ratCmt_23;
  assign reg_logic[24] = ratCmt_24;
  assign reg_logic[25] = ratCmt_25;
  assign reg_logic[26] = ratCmt_26;
  assign reg_logic[27] = ratCmt_27;
  assign reg_logic[28] = ratCmt_28;
  assign reg_logic[29] = ratCmt_29;
  assign reg_logic[30] = ratCmt_30;
  assign reg_logic[31] = ratCmt_31;
  `endif
endmodule
