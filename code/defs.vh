// `define DIFFTEST_EN


`define Fetch_Queue_Depth 8
// `define Fetch_Queue_Width 113
`define Fetch_Queue_Width 147

`define Preg_FL_Depth 12
`define Preg_FL_Width 7
// `define PKG_WIDTH 230
`define PKG_WIDTH 232
`define cpucfg_op 14'b10_0000_0000_0000
`define TIME_TID 5'b00000
`define TIME_TVL 5'b00001
`define TIME_TVH 5'b00010
`define ALU_REG 5'b00011
`define DIV 5'b00100
`define SYS 5'b00101
`define SHIFT_UI5 5'b00110
`define ALU_SI12 5'b00111
`define ALU_UI12 5'b01000
`define CSR 5'b01001
//`define CACOP 5'b01010
`define IDLE 5'b01011
`define INVTLB 5'b01100
`define REG_SI20 5'b01101
`define LL 5'b01110
`define SC 5'b01111
`define LD 5'b10000
`define ST 5'b10001
`define BR 5'b10010
`define BAR 5'b10011
`define BL 5'b10100
`define JIAL 5'b10101
`define NO_DEFINE 5'b10110
`define NO_RESULT 5'b10111

`define FUNC_WIDTH 5
`define EXCEPT_WIDTH 7


`define PALEN 36



//CRMD
`define PLV 1:0
`define IE 2
`define DA 3
`define PG 4
`define DATF 6:5
`define DATM 8:7

//PRMD
`define PPLV 1:0
`define PIE 2

//ECFG
`define LIE 12:0
`define LIE1 9:0
`define LIE2 12:11

//ESTAT
`define IS 12:0
`define ECODE 21:16
`define ESUBCODE 30:22

`define ECODE_INT  6'h0
`define ECODE_PIL  6'h1
`define ECODE_PIS  6'h2
`define ECODE_PIF  6'h3
`define ECODE_PME  6'h4
`define ECODE_PPI  6'h7
`define ECODE_ADEF 6'h8
`define ECODE_ALE  6'h9
`define ECODE_SYS  6'hb
`define ECODE_BRK  6'hc
`define ECODE_INE  6'hd
`define ECODE_IPE  6'he
`define ECODE_FPD  6'hf
`define ECODE_TLBR 6'h3f

`define ESUBCODE_ADEF  9'h0

//EENTRY
`define EENTRY_VA 31:6

//CPUID 
`define COREID 8:0

//LLBCTL
`define ROLLB 0
`define WCLLB 1
`define KLO 2

//TLBIDX
`define INDEX 4:0 //
`define PS 29:24
`define NE 31

//TLBEHI
`define VPPN 31:13

//TLBELO0
`define TLB_V 0
`define TLB_D 1
`define TLB_PLV 3:2
`define TLB_MAT 5:4
`define TLB_G 6
`define TLB_PPN 31:8
`define TLB_PPN_EN 27:8//

//ASID
`define TLB_ASID 9:0

//PGDL PGDH PGD
`define BASE 31:12

//TLBRENTRY
`define TLBRENTRY_PA 31:6

//DMW0 DMW1
`define PLV0 0
`define PLV3 3
`define DMW_MAT 5:4
`define PSEG 27:25
`define VSEG 31:29

//TICLR
`define TICLR_CLR 0

//TCFG
`define EN        0
`define PERIODIC  1
`define INITVAL   31:2


