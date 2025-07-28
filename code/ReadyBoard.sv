`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// 
// 模块名称: ReadyBoard
// 功能描述: 处理器寄存器就绪状态管理模块
//           负责跟踪和更新物理寄存器的就绪状态和级别并行向量(LPV)信息
//           用于支持处理器的乱序执行和寄存器重命名
//
//////////////////////////////////////////////////////////////////////////////////


module ReadyBoard(

    // 基本控制信号
    input clk,               // 时钟信号
    input rst,               // 复位信号

    input logic info_0_prd_valid,
    input logic info_1_prd_valid,
    input logic info_2_prd_valid,

    // 指令信息输入 - 记录指令的物理寄存器信息
    input [6:0] info_0_prj,  // 指令0的物理寄存器j
    input [6:0] info_0_prk,  // 指令0的物理寄存器k
    input [6:0] info_0_prd,  // 指令0的物理寄存器d(目标寄存器)
    input [6:0] info_1_prj,  // 指令1的物理寄存器j
    input [6:0] info_1_prk,  // 指令1的物理寄存器k
    input [6:0] info_1_prd,  // 指令1的物理寄存器d(目标寄存器)
    input [6:0] info_2_prj,  // 指令2的物理寄存器j
    input [6:0] info_2_prk,  // 指令2的物理寄存器k
    input [6:0] info_2_prd,  // 指令2的物理寄存器d(目标寄存器)
    
    // 唤醒总线信号 - 用于通知依赖的指令某寄存器已就绪
    input [6:0] wakeBus_0_prd,  // 唤醒总线0的物理寄存器号
    input [2:0] wakeBus_0_lpv,  // 唤醒总线0的级别并行向量
    input [6:0] wakeBus_1_prd,  // 唤醒总线1的物理寄存器号
    input [2:0] wakeBus_1_lpv,  // 唤醒总线1的级别并行向量
    input [6:0] wakeBus_2_prd,  // 唤醒总线2的物理寄存器号
    input [2:0] wakeBus_2_lpv,  // 唤醒总线2的级别并行向量
    input [6:0] wakeBus_3_prd,  // 唤醒总线3的物理寄存器号
    input [2:0] wakeBus_3_lpv,  // 唤醒总线3的级别并行向量
    input [6:0] wakeBus_4_prd,  // 唤醒总线4的物理寄存器号
    input [2:0] wakeBus_4_lpv,  // 唤醒总线4的级别并行向量
    input [6:0] wakeBus_5_prd,  // 唤醒总线5的物理寄存器号
    input [2:0] wakeBus_5_lpv,  // 唤醒总线5的级别并行向量


    // 寄存器就绪状态输出 - 告知指令调度单元各源操作数是否就绪
    output prj_0_ready,      // 指令0的j寄存器就绪状态
    output [2:0]prj_0_lpv,   // 指令0的j寄存器级别并行向量
    output prj_1_ready,      // 指令1的j寄存器就绪状态
    output [2:0]prj_1_lpv,   // 指令1的j寄存器级别并行向量
    output prj_2_ready,      // 指令2的j寄存器就绪状态
    output [2:0]prj_2_lpv,   // 指令2的j寄存器级别并行向量
    output prk_0_ready,      // 指令0的k寄存器就绪状态
    output [2:0]prk_0_lpv,   // 指令0的k寄存器级别并行向量
    output prk_1_ready,      // 指令1的k寄存器就绪状态
    output [2:0]prk_1_lpv,   // 指令1的k寄存器级别并行向量
    output prk_2_ready,      // 指令2的k寄存器就绪状态
    output [2:0]prk_2_lpv,   // 指令2的k寄存器级别并行向量

    // 回放总线 - 用于指令重新执行时更新LPV值
    // input [6:0] rplyBus_prd,  // 回放总线的物理寄存器号
    // input rplyBus_replay,     // 回放信号

    // 流水线清除信号
    input flush              // 流水线刷新信号，用于异常或分支预测错误时
    );

    reg board_1_ready;
    reg [2:0] board_1_lpv;
    reg board_2_ready;
    reg [2:0] board_2_lpv;
    reg board_3_ready;
    reg [2:0] board_3_lpv;
    reg board_4_ready;
    reg [2:0] board_4_lpv;
    reg board_5_ready;
    reg [2:0] board_5_lpv;
    reg board_6_ready;
    reg [2:0] board_6_lpv;
    reg board_7_ready;
    reg [2:0] board_7_lpv;
    reg board_8_ready;
    reg [2:0] board_8_lpv;
    reg board_9_ready;
    reg [2:0] board_9_lpv;
    reg board_10_ready;
    reg [2:0] board_10_lpv;
    reg board_11_ready;
    reg [2:0] board_11_lpv;
    reg board_12_ready;
    reg [2:0] board_12_lpv;
    reg board_13_ready;
    reg [2:0] board_13_lpv;
    reg board_14_ready;
    reg [2:0] board_14_lpv;
    reg board_15_ready;
    reg [2:0] board_15_lpv;
    reg board_16_ready;
    reg [2:0] board_16_lpv;
    reg board_17_ready;
    reg [2:0] board_17_lpv;
    reg board_18_ready;
    reg [2:0] board_18_lpv;
    reg board_19_ready;
    reg [2:0] board_19_lpv;
    reg board_20_ready;
    reg [2:0] board_20_lpv;
    reg board_21_ready;
    reg [2:0] board_21_lpv;
    reg board_22_ready;
    reg [2:0] board_22_lpv;
    reg board_23_ready;
    reg [2:0] board_23_lpv;
    reg board_24_ready;
    reg [2:0] board_24_lpv;
    reg board_25_ready;
    reg [2:0] board_25_lpv;
    reg board_26_ready;
    reg [2:0] board_26_lpv;
    reg board_27_ready;
    reg [2:0] board_27_lpv;
    reg board_28_ready;
    reg [2:0] board_28_lpv;
    reg board_29_ready;
    reg [2:0] board_29_lpv;
    reg board_30_ready;
    reg [2:0] board_30_lpv;
    reg board_31_ready;
    reg [2:0] board_31_lpv;
    reg board_32_ready;
    reg [2:0] board_32_lpv;
    reg board_33_ready;
    reg [2:0] board_33_lpv;
    reg board_34_ready;
    reg [2:0] board_34_lpv;
    reg board_35_ready;
    reg [2:0] board_35_lpv;
    reg board_36_ready;
    reg [2:0] board_36_lpv;
    reg board_37_ready;
    reg [2:0] board_37_lpv;
    reg board_38_ready;
    reg [2:0] board_38_lpv;
    reg board_39_ready;
    reg [2:0] board_39_lpv;
    reg board_40_ready;
    reg [2:0] board_40_lpv;
    reg board_41_ready;
    reg [2:0] board_41_lpv;
    reg board_42_ready;
    reg [2:0] board_42_lpv;
    reg board_43_ready;
    reg [2:0] board_43_lpv;
    reg board_44_ready;
    reg [2:0] board_44_lpv;
    reg board_45_ready;
    reg [2:0] board_45_lpv;
    reg board_46_ready;
    reg [2:0] board_46_lpv;
    reg board_47_ready;
    reg [2:0] board_47_lpv;
    reg board_48_ready;
    reg [2:0] board_48_lpv;
    reg board_49_ready;
    reg [2:0] board_49_lpv;
    reg board_50_ready;
    reg [2:0] board_50_lpv;
    reg board_51_ready;
    reg [2:0] board_51_lpv;
    reg board_52_ready;
    reg [2:0] board_52_lpv;
    reg board_53_ready;
    reg [2:0] board_53_lpv;
    reg board_54_ready;
    reg [2:0] board_54_lpv;
    reg board_55_ready;
    reg [2:0] board_55_lpv;
    reg board_56_ready;
    reg [2:0] board_56_lpv;
    reg board_57_ready;
    reg [2:0] board_57_lpv;
    reg board_58_ready;
    reg [2:0] board_58_lpv;
    reg board_59_ready;
    reg [2:0] board_59_lpv;
    reg board_60_ready;
    reg [2:0] board_60_lpv;
    reg board_61_ready;
    reg [2:0] board_61_lpv;
    reg board_62_ready;
    reg [2:0] board_62_lpv;
    reg board_63_ready;
    reg [2:0] board_63_lpv;
    reg board_64_ready;
    reg [2:0] board_64_lpv;
    reg board_65_ready;
    reg [2:0] board_65_lpv;
    reg board_66_ready;
    reg [2:0] board_66_lpv;
    reg board_67_ready;
    reg [2:0] board_67_lpv;


    // read board
    reg info_0_prj_ready_T;
    reg [2:0]info_0_prj_lpv_T;
    always @(*) begin
        casez (info_0_prj)
            7'b0000000: begin
                info_0_prj_ready_T = 1'b1;
                info_0_prj_lpv_T = 3'h0;    
            end
            7'b0000001: begin
                info_0_prj_ready_T = board_1_ready;
                info_0_prj_lpv_T = board_1_lpv;
            end
            7'b0000010: begin
                info_0_prj_ready_T = board_2_ready;
                info_0_prj_lpv_T = board_2_lpv;
            end
            7'b0000011: begin
                info_0_prj_ready_T = board_3_ready;
                info_0_prj_lpv_T = board_3_lpv;
            end
            7'b0000100: begin
                info_0_prj_ready_T = board_4_ready;
                info_0_prj_lpv_T = board_4_lpv;
            end
            7'b0000101: begin
                info_0_prj_ready_T = board_5_ready;
                info_0_prj_lpv_T = board_5_lpv;
            end
            7'b0000110: begin
                info_0_prj_ready_T = board_6_ready;
                info_0_prj_lpv_T = board_6_lpv;
            end
            7'b0000111: begin
                info_0_prj_ready_T = board_7_ready;
                info_0_prj_lpv_T = board_7_lpv;
            end
            7'b0001000: begin
                info_0_prj_ready_T = board_8_ready;
                info_0_prj_lpv_T = board_8_lpv;
            end
            7'b0001001: begin
                info_0_prj_ready_T = board_9_ready;
                info_0_prj_lpv_T = board_9_lpv;
            end
            7'b0001010: begin
                info_0_prj_ready_T = board_10_ready;
                info_0_prj_lpv_T = board_10_lpv;
            end
            7'b0001011: begin
                info_0_prj_ready_T = board_11_ready;
                info_0_prj_lpv_T = board_11_lpv;
            end
            7'b0001100: begin
                info_0_prj_ready_T = board_12_ready;
                info_0_prj_lpv_T = board_12_lpv;
            end
            7'b0001101: begin
                info_0_prj_ready_T = board_13_ready;
                info_0_prj_lpv_T = board_13_lpv;
            end
            7'b0001110: begin
                info_0_prj_ready_T = board_14_ready;
                info_0_prj_lpv_T = board_14_lpv;
            end
            7'b0001111: begin
                info_0_prj_ready_T = board_15_ready;
                info_0_prj_lpv_T = board_15_lpv;
            end
            7'b0010000: begin
                info_0_prj_ready_T = board_16_ready;
                info_0_prj_lpv_T = board_16_lpv;
            end
            7'b0010001: begin
                info_0_prj_ready_T = board_17_ready;
                info_0_prj_lpv_T = board_17_lpv;
            end
            7'b0010010: begin
                info_0_prj_ready_T = board_18_ready;
                info_0_prj_lpv_T = board_18_lpv;
            end
            7'b0010011: begin
                info_0_prj_ready_T = board_19_ready;
                info_0_prj_lpv_T = board_19_lpv;
            end
            7'b0010100: begin
                info_0_prj_ready_T = board_20_ready;
                info_0_prj_lpv_T = board_20_lpv;
            end

            7'b0010101: begin
                info_0_prj_ready_T = board_21_ready;
                info_0_prj_lpv_T = board_21_lpv;
            end

            7'b0010110: begin
                info_0_prj_ready_T = board_22_ready;
                info_0_prj_lpv_T = board_22_lpv;
            end
            7'b0010111: begin
                info_0_prj_ready_T = board_23_ready;
                info_0_prj_lpv_T = board_23_lpv;
            end
            7'b0011000: begin
                info_0_prj_ready_T = board_24_ready;
                info_0_prj_lpv_T = board_24_lpv;
            end
            7'b0011001: begin
                info_0_prj_ready_T = board_25_ready;
                info_0_prj_lpv_T = board_25_lpv;
            end
            7'b0011010: begin
                info_0_prj_ready_T = board_26_ready;
                info_0_prj_lpv_T = board_26_lpv;
            end
            7'b0011011: begin
                info_0_prj_ready_T = board_27_ready;
                info_0_prj_lpv_T = board_27_lpv;
            end
            7'b0011100: begin
                info_0_prj_ready_T = board_28_ready;
                info_0_prj_lpv_T = board_28_lpv;
            end
            7'b0011101: begin
                info_0_prj_ready_T = board_29_ready;
                info_0_prj_lpv_T = board_29_lpv;
            end
            7'b0011110: begin
                info_0_prj_ready_T = board_30_ready;
                info_0_prj_lpv_T = board_30_lpv;
            end
            7'b0011111: begin
                info_0_prj_ready_T = board_31_ready;
                info_0_prj_lpv_T = board_31_lpv;
            end
            7'b0100000: begin
                info_0_prj_ready_T = board_32_ready;
                info_0_prj_lpv_T = board_32_lpv;
            end
            7'b0100001: begin
                info_0_prj_ready_T = board_33_ready;
                info_0_prj_lpv_T = board_33_lpv;
            end
            7'b0100010: begin
                info_0_prj_ready_T = board_34_ready;
                info_0_prj_lpv_T = board_34_lpv;
            end
            7'b0100011: begin
                info_0_prj_ready_T = board_35_ready;
                info_0_prj_lpv_T = board_35_lpv;
            end
            7'b0100100: begin
                info_0_prj_ready_T = board_36_ready;
                info_0_prj_lpv_T = board_36_lpv;
            end
            7'b0100101: begin
                info_0_prj_ready_T = board_37_ready;
                info_0_prj_lpv_T = board_37_lpv;
            end
            7'b0100110: begin
                info_0_prj_ready_T = board_38_ready;
                info_0_prj_lpv_T = board_38_lpv;
            end
            7'b0100111: begin
                info_0_prj_ready_T = board_39_ready;
                info_0_prj_lpv_T = board_39_lpv;
            end
            7'b0101000: begin
                info_0_prj_ready_T = board_40_ready;
                info_0_prj_lpv_T = board_40_lpv;
            end
            7'b0101001: begin
                info_0_prj_ready_T = board_41_ready;
                info_0_prj_lpv_T = board_41_lpv;
            end
            7'b0101010: begin
                info_0_prj_ready_T = board_42_ready;
                info_0_prj_lpv_T = board_42_lpv;
            end
            7'b0101011: begin
                info_0_prj_ready_T = board_43_ready;
                info_0_prj_lpv_T = board_43_lpv;
            end
            7'b0101100: begin
                info_0_prj_ready_T = board_44_ready;
                info_0_prj_lpv_T = board_44_lpv;
            end
            7'b0101101: begin
                info_0_prj_ready_T = board_45_ready;
                info_0_prj_lpv_T = board_45_lpv;
            end
            7'b0101110: begin
                info_0_prj_ready_T = board_46_ready;
                info_0_prj_lpv_T = board_46_lpv;
            end
            7'b0101111: begin
                info_0_prj_ready_T = board_47_ready;
                info_0_prj_lpv_T = board_47_lpv;
            end
            7'b0110000: begin
                info_0_prj_ready_T = board_48_ready;
                info_0_prj_lpv_T = board_48_lpv;
            end
            7'b0110001: begin
                info_0_prj_ready_T = board_49_ready;
                info_0_prj_lpv_T = board_49_lpv;
            end
            7'b0110010: begin
                info_0_prj_ready_T = board_50_ready;
                info_0_prj_lpv_T = board_50_lpv;
            end
            7'b0110011: begin
                info_0_prj_ready_T = board_51_ready;
                info_0_prj_lpv_T = board_51_lpv;
            end
            7'b0110100: begin
                info_0_prj_ready_T = board_52_ready;
                info_0_prj_lpv_T = board_52_lpv;
            end
            7'b0110101: begin
                info_0_prj_ready_T = board_53_ready;
                info_0_prj_lpv_T = board_53_lpv;
            end
            7'b0110110: begin
                info_0_prj_ready_T = board_54_ready;
                info_0_prj_lpv_T = board_54_lpv;
            end
            7'b0110111: begin
                info_0_prj_ready_T = board_55_ready;
                info_0_prj_lpv_T = board_55_lpv;
            end
            7'b0111000: begin
                info_0_prj_ready_T = board_56_ready;
                info_0_prj_lpv_T = board_56_lpv;
            end
            7'b0111001: begin
                info_0_prj_ready_T = board_57_ready;
                info_0_prj_lpv_T = board_57_lpv;
            end
            7'b0111010: begin
                info_0_prj_ready_T = board_58_ready;
                info_0_prj_lpv_T = board_58_lpv;
            end
            7'b0111011: begin
                info_0_prj_ready_T = board_59_ready;
                info_0_prj_lpv_T = board_59_lpv;
            end
            7'b0111100: begin
                info_0_prj_ready_T = board_60_ready;
                info_0_prj_lpv_T = board_60_lpv;
            end
            7'b0111101: begin
                info_0_prj_ready_T = board_61_ready;
                info_0_prj_lpv_T = board_61_lpv;
            end
            7'b0111110: begin
                info_0_prj_ready_T = board_62_ready;
                info_0_prj_lpv_T = board_62_lpv;
            end
            7'b0111111: begin
                info_0_prj_ready_T = board_63_ready;
                info_0_prj_lpv_T = board_63_lpv;
            end
            7'b1000000: begin
                info_0_prj_ready_T = board_64_ready;
                info_0_prj_lpv_T = board_64_lpv;
            end
            7'b1000001: begin
                info_0_prj_ready_T = board_65_ready;
                info_0_prj_lpv_T = board_65_lpv;
            end
            7'b1000010: begin
                info_0_prj_ready_T = board_66_ready;
                info_0_prj_lpv_T = board_66_lpv;
            end
            7'b1000011: begin
                info_0_prj_ready_T = board_67_ready;
                info_0_prj_lpv_T = board_67_lpv;
            end
            default: begin
                info_0_prj_ready_T = 1'b1;
                info_0_prj_lpv_T = 3'h0;
            end
        endcase
    end

    reg info_1_prj_ready_T; 
    reg [2:0]info_1_prj_lpv_T;
    always @(*) begin
        casez (info_1_prj)
            7'b0000000: begin
                info_1_prj_ready_T = 1'b1;
                info_1_prj_lpv_T = 3'h0;    
            end
            7'b0000001: begin
                info_1_prj_ready_T = board_1_ready;
                info_1_prj_lpv_T = board_1_lpv;
            end
            7'b0000010: begin
                info_1_prj_ready_T = board_2_ready;
                info_1_prj_lpv_T = board_2_lpv;
            end
            7'b0000011: begin
                info_1_prj_ready_T = board_3_ready;
                info_1_prj_lpv_T = board_3_lpv;
            end
            7'b0000100: begin
                info_1_prj_ready_T = board_4_ready;
                info_1_prj_lpv_T = board_4_lpv;
            end
            7'b0000101: begin
                info_1_prj_ready_T = board_5_ready;
                info_1_prj_lpv_T = board_5_lpv;
            end
            7'b0000110: begin
                info_1_prj_ready_T = board_6_ready;
                info_1_prj_lpv_T = board_6_lpv;
            end
            7'b0000111: begin
                info_1_prj_ready_T = board_7_ready;
                info_1_prj_lpv_T = board_7_lpv;
            end
            7'b0001000: begin
                info_1_prj_ready_T = board_8_ready;
                info_1_prj_lpv_T = board_8_lpv;
            end
            7'b0001001: begin
                info_1_prj_ready_T = board_9_ready;
                info_1_prj_lpv_T = board_9_lpv;
            end
            7'b0001010: begin
                info_1_prj_ready_T = board_10_ready;
                info_1_prj_lpv_T = board_10_lpv;
            end
            7'b0001011: begin
                info_1_prj_ready_T = board_11_ready;
                info_1_prj_lpv_T = board_11_lpv;
            end
            7'b0001100: begin
                info_1_prj_ready_T = board_12_ready;
                info_1_prj_lpv_T = board_12_lpv;
            end
            7'b0001101: begin
                info_1_prj_ready_T = board_13_ready;
                info_1_prj_lpv_T = board_13_lpv;
            end
            7'b0001110: begin
                info_1_prj_ready_T = board_14_ready;
                info_1_prj_lpv_T = board_14_lpv;
            end
            7'b0001111: begin
                info_1_prj_ready_T = board_15_ready;
                info_1_prj_lpv_T = board_15_lpv;
            end
            7'b0010000: begin
                info_1_prj_ready_T = board_16_ready;
                info_1_prj_lpv_T = board_16_lpv;
            end
            7'b0010001: begin
                info_1_prj_ready_T = board_17_ready;
                info_1_prj_lpv_T = board_17_lpv;
            end
            7'b0010010: begin
                info_1_prj_ready_T = board_18_ready;
                info_1_prj_lpv_T = board_18_lpv;
            end
            7'b0010011: begin
                info_1_prj_ready_T = board_19_ready;
                info_1_prj_lpv_T = board_19_lpv;
            end
            7'b0010100: begin
                info_1_prj_ready_T = board_20_ready;
                info_1_prj_lpv_T = board_20_lpv;
            end
            7'b0010101: begin
                info_1_prj_ready_T = board_21_ready;
                info_1_prj_lpv_T = board_21_lpv;
            end
            7'b0010110: begin
                info_1_prj_ready_T = board_22_ready;
                info_1_prj_lpv_T = board_22_lpv;
            end
            7'b0010111: begin
                info_1_prj_ready_T = board_23_ready;
                info_1_prj_lpv_T = board_23_lpv;
            end
            7'b0011000: begin
                info_1_prj_ready_T = board_24_ready;
                info_1_prj_lpv_T = board_24_lpv;
            end
            7'b0011001: begin
                info_1_prj_ready_T = board_25_ready;
                info_1_prj_lpv_T = board_25_lpv;
            end
            7'b0011010: begin
                info_1_prj_ready_T = board_26_ready;
                info_1_prj_lpv_T = board_26_lpv;
            end
            7'b0011011: begin
                info_1_prj_ready_T = board_27_ready;
                info_1_prj_lpv_T = board_27_lpv;
            end
            7'b0011100: begin
                info_1_prj_ready_T = board_28_ready;
                info_1_prj_lpv_T = board_28_lpv;
            end
            7'b0011101: begin
                info_1_prj_ready_T = board_29_ready;
                info_1_prj_lpv_T = board_29_lpv;
            end
            7'b0011110: begin
                info_1_prj_ready_T = board_30_ready;
                info_1_prj_lpv_T = board_30_lpv;
            end
            7'b0011111: begin
                info_1_prj_ready_T = board_31_ready;
                info_1_prj_lpv_T = board_31_lpv;
            end
            7'b0100000: begin
                info_1_prj_ready_T = board_32_ready;
                info_1_prj_lpv_T = board_32_lpv;
            end
            7'b0100001: begin
                info_1_prj_ready_T = board_33_ready;
                info_1_prj_lpv_T = board_33_lpv;
            end
            7'b0100010: begin
                info_1_prj_ready_T = board_34_ready;
                info_1_prj_lpv_T = board_34_lpv;
            end
            7'b0100011: begin
                info_1_prj_ready_T = board_35_ready;
                info_1_prj_lpv_T = board_35_lpv;
            end
            7'b0100100: begin
                info_1_prj_ready_T = board_36_ready;
                info_1_prj_lpv_T = board_36_lpv;
            end
            7'b0100101: begin
                info_1_prj_ready_T = board_37_ready;
                info_1_prj_lpv_T = board_37_lpv;
            end
            7'b0100110: begin
                info_1_prj_ready_T = board_38_ready;
                info_1_prj_lpv_T = board_38_lpv;
            end
            7'b0100111: begin
                info_1_prj_ready_T = board_39_ready;
                info_1_prj_lpv_T = board_39_lpv;
            end
            7'b0101000: begin
                info_1_prj_ready_T = board_40_ready;
                info_1_prj_lpv_T = board_40_lpv;
            end
            7'b0101001: begin
                info_1_prj_ready_T = board_41_ready;
                info_1_prj_lpv_T = board_41_lpv;
            end
            7'b0101010: begin
                info_1_prj_ready_T = board_42_ready;
                info_1_prj_lpv_T = board_42_lpv;
            end
            7'b0101011: begin
                info_1_prj_ready_T = board_43_ready;
                info_1_prj_lpv_T = board_43_lpv;
            end
            7'b0101100: begin
                info_1_prj_ready_T = board_44_ready;
                info_1_prj_lpv_T = board_44_lpv;
            end
            7'b0101101: begin
                info_1_prj_ready_T = board_45_ready;
                info_1_prj_lpv_T = board_45_lpv;
            end
            7'b0101110: begin
                info_1_prj_ready_T = board_46_ready;
                info_1_prj_lpv_T = board_46_lpv;
            end
            7'b0101111: begin
                info_1_prj_ready_T = board_47_ready;
                info_1_prj_lpv_T = board_47_lpv;
            end
            7'b0110000: begin
                info_1_prj_ready_T = board_48_ready;
                info_1_prj_lpv_T = board_48_lpv;
            end
            7'b0110001: begin
                info_1_prj_ready_T = board_49_ready;
                info_1_prj_lpv_T = board_49_lpv;
            end
            7'b0110010: begin
                info_1_prj_ready_T = board_50_ready;
                info_1_prj_lpv_T = board_50_lpv;
            end
            7'b0110011: begin
                info_1_prj_ready_T = board_51_ready;
                info_1_prj_lpv_T = board_51_lpv;
            end
            7'b0110100: begin
                info_1_prj_ready_T = board_52_ready;
                info_1_prj_lpv_T = board_52_lpv;
            end
            7'b0110101: begin
                info_1_prj_ready_T = board_53_ready;
                info_1_prj_lpv_T = board_53_lpv;
            end
            7'b0110110: begin
                info_1_prj_ready_T = board_54_ready;
                info_1_prj_lpv_T = board_54_lpv;
            end
            7'b0110111: begin
                info_1_prj_ready_T = board_55_ready;
                info_1_prj_lpv_T = board_55_lpv;
            end
            7'b0111000: begin
                info_1_prj_ready_T = board_56_ready;
                info_1_prj_lpv_T = board_56_lpv;
            end
            7'b0111001: begin
                info_1_prj_ready_T = board_57_ready;
                info_1_prj_lpv_T = board_57_lpv;
            end
            7'b0111010: begin
                info_1_prj_ready_T = board_58_ready;
                info_1_prj_lpv_T = board_58_lpv;
            end
            7'b0111011: begin
                info_1_prj_ready_T = board_59_ready;
                info_1_prj_lpv_T = board_59_lpv;
            end
            7'b0111100: begin
                info_1_prj_ready_T = board_60_ready;
                info_1_prj_lpv_T = board_60_lpv;
            end
            7'b0111101: begin
                info_1_prj_ready_T = board_61_ready;
                info_1_prj_lpv_T = board_61_lpv;
            end
            7'b0111110: begin
                info_1_prj_ready_T = board_62_ready;
                info_1_prj_lpv_T = board_62_lpv;
            end
            7'b0111111: begin
                info_1_prj_ready_T = board_63_ready;
                info_1_prj_lpv_T = board_63_lpv;
            end
            7'b1000000: begin
                info_1_prj_ready_T = board_64_ready;
                info_1_prj_lpv_T = board_64_lpv;
            end
            7'b1000001: begin
                info_1_prj_ready_T = board_65_ready;
                info_1_prj_lpv_T = board_65_lpv;
            end
            7'b1000010: begin
                info_1_prj_ready_T = board_66_ready;
                info_1_prj_lpv_T = board_66_lpv;
            end
            7'b1000011: begin
                info_1_prj_ready_T = board_67_ready;
                info_1_prj_lpv_T = board_67_lpv;
            end
            default: begin
                info_1_prj_ready_T = 1'b1;
                info_1_prj_lpv_T = 3'h0;
            end
        endcase
    end

    reg info_2_prj_ready_T;
    reg [2:0]info_2_prj_lpv_T;
    always @(*) begin
        casez (info_2_prj)
            7'b0000000: begin
                info_2_prj_ready_T = 1'b1;
                info_2_prj_lpv_T = 3'h0;    
            end
            7'b0000001: begin
                info_2_prj_ready_T = board_1_ready;
                info_2_prj_lpv_T = board_1_lpv;
            end
            7'b0000010: begin
                info_2_prj_ready_T = board_2_ready;
                info_2_prj_lpv_T = board_2_lpv;
            end
            7'b0000011: begin
                info_2_prj_ready_T = board_3_ready;
                info_2_prj_lpv_T = board_3_lpv;
            end
            7'b0000100: begin
                info_2_prj_ready_T = board_4_ready;
                info_2_prj_lpv_T = board_4_lpv;
            end
            7'b0000101: begin
                info_2_prj_ready_T = board_5_ready;
                info_2_prj_lpv_T = board_5_lpv;
            end
            7'b0000110: begin
                info_2_prj_ready_T = board_6_ready;
                info_2_prj_lpv_T = board_6_lpv;
            end
            7'b0000111: begin
                info_2_prj_ready_T = board_7_ready;
                info_2_prj_lpv_T = board_7_lpv;
            end
            7'b0001000: begin
                info_2_prj_ready_T = board_8_ready;
                info_2_prj_lpv_T = board_8_lpv;
            end
            7'b0001001: begin
                info_2_prj_ready_T = board_9_ready;
                info_2_prj_lpv_T = board_9_lpv;
            end
            7'b0001010: begin
                info_2_prj_ready_T = board_10_ready;
                info_2_prj_lpv_T = board_10_lpv;
            end
            7'b0001011: begin
                info_2_prj_ready_T = board_11_ready;
                info_2_prj_lpv_T = board_11_lpv;
            end
            7'b0001100: begin
                info_2_prj_ready_T = board_12_ready;
                info_2_prj_lpv_T = board_12_lpv;
            end
            7'b0001101: begin
                info_2_prj_ready_T = board_13_ready;
                info_2_prj_lpv_T = board_13_lpv;
            end
            7'b0001110: begin
                info_2_prj_ready_T = board_14_ready;
                info_2_prj_lpv_T = board_14_lpv;
            end
            7'b0001111: begin
                info_2_prj_ready_T = board_15_ready;
                info_2_prj_lpv_T = board_15_lpv;
            end
            7'b0010000: begin
                info_2_prj_ready_T = board_16_ready;
                info_2_prj_lpv_T = board_16_lpv;
            end 
            7'b0010001: begin
                info_2_prj_ready_T = board_17_ready;
                info_2_prj_lpv_T = board_17_lpv;
            end
            7'b0010010: begin
                info_2_prj_ready_T = board_18_ready;
                info_2_prj_lpv_T = board_18_lpv;
            end
            7'b0010011: begin
                info_2_prj_ready_T = board_19_ready;
                info_2_prj_lpv_T = board_19_lpv;
            end
            7'b0010100: begin
                info_2_prj_ready_T = board_20_ready;
                info_2_prj_lpv_T = board_20_lpv;
            end
            7'b0010101: begin
                info_2_prj_ready_T = board_21_ready;
                info_2_prj_lpv_T = board_21_lpv;
            end
            7'b0010110: begin
                info_2_prj_ready_T = board_22_ready;    
                info_2_prj_lpv_T = board_22_lpv;
            end
            7'b0010111: begin
                info_2_prj_ready_T = board_23_ready;
                info_2_prj_lpv_T = board_23_lpv;
            end
            7'b0011000: begin
                info_2_prj_ready_T = board_24_ready;
                info_2_prj_lpv_T = board_24_lpv;
            end
            7'b0011001: begin
                info_2_prj_ready_T = board_25_ready;
                info_2_prj_lpv_T = board_25_lpv;
            end
            7'b0011010: begin
                info_2_prj_ready_T = board_26_ready;
                info_2_prj_lpv_T = board_26_lpv;
            end
            7'b0011011: begin
                info_2_prj_ready_T = board_27_ready;
                info_2_prj_lpv_T = board_27_lpv;
            end
            7'b0011100: begin
                info_2_prj_ready_T = board_28_ready;
                info_2_prj_lpv_T = board_28_lpv;    
            end
            7'b0011101: begin
                info_2_prj_ready_T = board_29_ready;
                info_2_prj_lpv_T = board_29_lpv;
            end
            7'b0011110: begin
                info_2_prj_ready_T = board_30_ready;
                info_2_prj_lpv_T = board_30_lpv;
            end
            7'b0011111: begin
                info_2_prj_ready_T = board_31_ready;
                info_2_prj_lpv_T = board_31_lpv;
            end
            7'b0100000: begin
                info_2_prj_ready_T = board_32_ready;
                info_2_prj_lpv_T = board_32_lpv;
            end
            7'b0100001: begin
                info_2_prj_ready_T = board_33_ready;
                info_2_prj_lpv_T = board_33_lpv;
            end
            7'b0100010: begin
                info_2_prj_ready_T = board_34_ready;
                info_2_prj_lpv_T = board_34_lpv;
            end
            7'b0100011: begin
                info_2_prj_ready_T = board_35_ready;
                info_2_prj_lpv_T = board_35_lpv;
            end
            7'b0100100: begin
                info_2_prj_ready_T = board_36_ready;
                info_2_prj_lpv_T = board_36_lpv;
            end
            7'b0100101: begin
                info_2_prj_ready_T = board_37_ready;
                info_2_prj_lpv_T = board_37_lpv;
            end
            7'b0100110: begin
                info_2_prj_ready_T = board_38_ready;
                info_2_prj_lpv_T = board_38_lpv;
            end
            7'b0100111: begin
                info_2_prj_ready_T = board_39_ready;
                info_2_prj_lpv_T = board_39_lpv;
            end
            7'b0101000: begin
                info_2_prj_ready_T = board_40_ready;
                info_2_prj_lpv_T = board_40_lpv;
            end
            7'b0101001: begin
                info_2_prj_ready_T = board_41_ready;
                info_2_prj_lpv_T = board_41_lpv;
            end
            7'b0101010: begin
                info_2_prj_ready_T = board_42_ready;
                info_2_prj_lpv_T = board_42_lpv;
            end
            7'b0101011: begin
                info_2_prj_ready_T = board_43_ready;
                info_2_prj_lpv_T = board_43_lpv;
            end
            7'b0101100: begin
                info_2_prj_ready_T = board_44_ready;
                info_2_prj_lpv_T = board_44_lpv;
            end
            7'b0101101: begin
                info_2_prj_ready_T = board_45_ready;
                info_2_prj_lpv_T = board_45_lpv;
            end
            7'b0101110: begin
                info_2_prj_ready_T = board_46_ready;
                info_2_prj_lpv_T = board_46_lpv;
            end
            7'b0101111: begin
                info_2_prj_ready_T = board_47_ready;
                info_2_prj_lpv_T = board_47_lpv;
            end
            7'b0110000: begin
                info_2_prj_ready_T = board_48_ready;
                info_2_prj_lpv_T = board_48_lpv;
            end
            7'b0110001: begin
                info_2_prj_ready_T = board_49_ready;
                info_2_prj_lpv_T = board_49_lpv;
            end
            7'b0110010: begin
                info_2_prj_ready_T = board_50_ready;
                info_2_prj_lpv_T = board_50_lpv;
            end
            7'b0110011: begin
                info_2_prj_ready_T = board_51_ready;
                info_2_prj_lpv_T = board_51_lpv;
            end
            7'b0110100: begin
                info_2_prj_ready_T = board_52_ready;
                info_2_prj_lpv_T = board_52_lpv;
            end
            7'b0110101: begin
                info_2_prj_ready_T = board_53_ready;
                info_2_prj_lpv_T = board_53_lpv;
            end
            7'b0110110: begin   
                info_2_prj_ready_T = board_54_ready;
                info_2_prj_lpv_T = board_54_lpv;
            end
            7'b0110111: begin
                info_2_prj_ready_T = board_55_ready;
                info_2_prj_lpv_T = board_55_lpv;
            end
            7'b0111000: begin
                info_2_prj_ready_T = board_56_ready;
                info_2_prj_lpv_T = board_56_lpv;
            end
            7'b0111001: begin
                info_2_prj_ready_T = board_57_ready;
                info_2_prj_lpv_T = board_57_lpv;
            end
            7'b0111010: begin
                info_2_prj_ready_T = board_58_ready;
                info_2_prj_lpv_T = board_58_lpv;
            end
            7'b0111011: begin
                info_2_prj_ready_T = board_59_ready;
                info_2_prj_lpv_T = board_59_lpv;
            end
            7'b0111100: begin
                info_2_prj_ready_T = board_60_ready;
                info_2_prj_lpv_T = board_60_lpv;
            end
            7'b0111101: begin
                info_2_prj_ready_T = board_61_ready;
                info_2_prj_lpv_T = board_61_lpv;
            end
            7'b0111110: begin
                info_2_prj_ready_T = board_62_ready;
                info_2_prj_lpv_T = board_62_lpv;
            end
            7'b0111111: begin
                info_2_prj_ready_T = board_63_ready;
                info_2_prj_lpv_T = board_63_lpv;
            end
            7'b1000000: begin
                info_2_prj_ready_T = board_64_ready;
                info_2_prj_lpv_T = board_64_lpv;
            end
            7'b1000001: begin
                info_2_prj_ready_T = board_65_ready;
                info_2_prj_lpv_T = board_65_lpv;
            end
            7'b1000010: begin
                info_2_prj_ready_T = board_66_ready;
                info_2_prj_lpv_T = board_66_lpv;
            end
            7'b1000011: begin
                info_2_prj_ready_T = board_67_ready;
                info_2_prj_lpv_T = board_67_lpv;
            end
            default: begin
                info_2_prj_ready_T = 1'b1;
                info_2_prj_lpv_T = 3'h0;
            end
        endcase
    end

    reg info_0_prk_ready_T;
    reg [2:0]info_0_prk_lpv_T;
    always @(*) begin
        casez (info_0_prk)
            7'b0000000: begin
                info_0_prk_ready_T = 1'b1;
                info_0_prk_lpv_T = 3'h0;
            end
            7'b0000001: begin
                info_0_prk_ready_T = board_1_ready;
                info_0_prk_lpv_T = board_1_lpv;
            end
            7'b0000010: begin
                info_0_prk_ready_T = board_2_ready;
                info_0_prk_lpv_T = board_2_lpv;
            end
            7'b0000011: begin
                info_0_prk_ready_T = board_3_ready;
                info_0_prk_lpv_T = board_3_lpv;
            end
            7'b0000100: begin
                info_0_prk_ready_T = board_4_ready;
                info_0_prk_lpv_T = board_4_lpv;
            end
            7'b0000101: begin
                info_0_prk_ready_T = board_5_ready;
                info_0_prk_lpv_T = board_5_lpv;
            end
            7'b0000110: begin
                info_0_prk_ready_T = board_6_ready;
                info_0_prk_lpv_T = board_6_lpv;
            end
            7'b0000111: begin
                info_0_prk_ready_T = board_7_ready;
                info_0_prk_lpv_T = board_7_lpv;
            end
            7'b0001000: begin
                info_0_prk_ready_T = board_8_ready;
                info_0_prk_lpv_T = board_8_lpv;
            end
            7'b0001001: begin
                info_0_prk_ready_T = board_9_ready;
                info_0_prk_lpv_T = board_9_lpv; 
            end
            7'b0001010: begin
                info_0_prk_ready_T = board_10_ready;
                info_0_prk_lpv_T = board_10_lpv;
            end
            7'b0001011: begin
                info_0_prk_ready_T = board_11_ready;
                info_0_prk_lpv_T = board_11_lpv;
            end
            7'b0001100: begin
                info_0_prk_ready_T = board_12_ready;
                info_0_prk_lpv_T = board_12_lpv;
            end
            7'b0001101: begin
                info_0_prk_ready_T = board_13_ready;
                info_0_prk_lpv_T = board_13_lpv;
            end
            7'b0001110: begin
                info_0_prk_ready_T = board_14_ready;
                info_0_prk_lpv_T = board_14_lpv;
            end
            7'b0001111: begin
                info_0_prk_ready_T = board_15_ready;
                info_0_prk_lpv_T = board_15_lpv;
            end
            7'b0010000: begin
                info_0_prk_ready_T = board_16_ready;
                info_0_prk_lpv_T = board_16_lpv;
            end
            7'b0010001: begin
                info_0_prk_ready_T = board_17_ready;
                info_0_prk_lpv_T = board_17_lpv;
            end
            7'b0010010: begin
                info_0_prk_ready_T = board_18_ready;
                info_0_prk_lpv_T = board_18_lpv;
            end
            7'b0010011: begin
                info_0_prk_ready_T = board_19_ready;
                info_0_prk_lpv_T = board_19_lpv;
            end
            7'b0010100: begin
                info_0_prk_ready_T = board_20_ready;
                info_0_prk_lpv_T = board_20_lpv;
            end
            7'b0010101: begin
                info_0_prk_ready_T = board_21_ready;
                info_0_prk_lpv_T = board_21_lpv;
            end
            7'b0010110: begin   
                info_0_prk_ready_T = board_22_ready;
                info_0_prk_lpv_T = board_22_lpv;
            end
            7'b0010111: begin
                info_0_prk_ready_T = board_23_ready;
                info_0_prk_lpv_T = board_23_lpv;
            end
            7'b0011000: begin
                info_0_prk_ready_T = board_24_ready;
                info_0_prk_lpv_T = board_24_lpv;
            end
            7'b0011001: begin   
                info_0_prk_ready_T = board_25_ready;
                info_0_prk_lpv_T = board_25_lpv;
            end
            7'b0011010: begin
                info_0_prk_ready_T = board_26_ready;
                info_0_prk_lpv_T = board_26_lpv;
            end
            7'b0011011: begin
                info_0_prk_ready_T = board_27_ready;
                info_0_prk_lpv_T = board_27_lpv;
            end
            7'b0011100: begin   
                info_0_prk_ready_T = board_28_ready;
                info_0_prk_lpv_T = board_28_lpv;
            end
            7'b0011101: begin
                info_0_prk_ready_T = board_29_ready;
                info_0_prk_lpv_T = board_29_lpv;
            end
            7'b0011110: begin
                info_0_prk_ready_T = board_30_ready;
                info_0_prk_lpv_T = board_30_lpv;    
            end
            7'b0011111: begin
                info_0_prk_ready_T = board_31_ready;
                info_0_prk_lpv_T = board_31_lpv;
            end
            7'b0100000: begin
                info_0_prk_ready_T = board_32_ready;
                info_0_prk_lpv_T = board_32_lpv;
            end
            7'b0100001: begin
                info_0_prk_ready_T = board_33_ready;
                info_0_prk_lpv_T = board_33_lpv;
            end
            7'b0100010: begin
                info_0_prk_ready_T = board_34_ready;
                info_0_prk_lpv_T = board_34_lpv;
            end
            7'b0100011: begin
                info_0_prk_ready_T = board_35_ready;
                info_0_prk_lpv_T = board_35_lpv;
            end
            7'b0100100: begin
                info_0_prk_ready_T = board_36_ready;
                info_0_prk_lpv_T = board_36_lpv;
            end
            7'b0100101: begin
                info_0_prk_ready_T = board_37_ready;
                info_0_prk_lpv_T = board_37_lpv;
            end
            7'b0100110: begin
                info_0_prk_ready_T = board_38_ready;
                info_0_prk_lpv_T = board_38_lpv;
            end
            7'b0100111: begin
                info_0_prk_ready_T = board_39_ready;
                info_0_prk_lpv_T = board_39_lpv;
            end
            7'b0101000: begin
                info_0_prk_ready_T = board_40_ready;
                info_0_prk_lpv_T = board_40_lpv;
            end
            7'b0101001: begin
                info_0_prk_ready_T = board_41_ready;
                info_0_prk_lpv_T = board_41_lpv;
            end
            7'b0101010: begin
                info_0_prk_ready_T = board_42_ready;
                info_0_prk_lpv_T = board_42_lpv;
            end
            7'b0101011: begin
                info_0_prk_ready_T = board_43_ready;
                info_0_prk_lpv_T = board_43_lpv;
            end
            7'b0101100: begin
                info_0_prk_ready_T = board_44_ready;
                info_0_prk_lpv_T = board_44_lpv;
            end
            7'b0101101: begin
                info_0_prk_ready_T = board_45_ready;
                info_0_prk_lpv_T = board_45_lpv;
            end
            7'b0101110: begin
                info_0_prk_ready_T = board_46_ready;
                info_0_prk_lpv_T = board_46_lpv;
            end
            7'b0101111: begin
                info_0_prk_ready_T = board_47_ready;
                info_0_prk_lpv_T = board_47_lpv;
            end
            7'b0110000: begin
                info_0_prk_ready_T = board_48_ready;
                info_0_prk_lpv_T = board_48_lpv;
            end
            7'b0110001: begin
                info_0_prk_ready_T = board_49_ready;
                info_0_prk_lpv_T = board_49_lpv;
            end
            7'b0110010: begin
                info_0_prk_ready_T = board_50_ready;
                info_0_prk_lpv_T = board_50_lpv;
            end
            7'b0110011: begin
                info_0_prk_ready_T = board_51_ready;
                info_0_prk_lpv_T = board_51_lpv;
            end
            7'b0110100: begin
                info_0_prk_ready_T = board_52_ready;
                info_0_prk_lpv_T = board_52_lpv;
            end
            7'b0110101: begin
                info_0_prk_ready_T = board_53_ready;
                info_0_prk_lpv_T = board_53_lpv;
            end
            7'b0110110: begin
                info_0_prk_ready_T = board_54_ready;
                info_0_prk_lpv_T = board_54_lpv;
            end
            7'b0110111: begin
                info_0_prk_ready_T = board_55_ready;
                info_0_prk_lpv_T = board_55_lpv;
            end
            7'b0111000: begin
                info_0_prk_ready_T = board_56_ready;
                info_0_prk_lpv_T = board_56_lpv;
            end
            7'b0111001: begin
                info_0_prk_ready_T = board_57_ready;
                info_0_prk_lpv_T = board_57_lpv;
            end
            7'b0111010: begin
                info_0_prk_ready_T = board_58_ready;
                info_0_prk_lpv_T = board_58_lpv;
            end
            7'b0111011: begin
                info_0_prk_ready_T = board_59_ready;
                info_0_prk_lpv_T = board_59_lpv;
            end
            7'b0111100: begin
                info_0_prk_ready_T = board_60_ready;
                info_0_prk_lpv_T = board_60_lpv;
            end
            7'b0111101: begin
                info_0_prk_ready_T = board_61_ready;
                info_0_prk_lpv_T = board_61_lpv;
            end
            7'b0111110: begin
                info_0_prk_ready_T = board_62_ready;
                info_0_prk_lpv_T = board_62_lpv;
            end
            7'b0111111: begin
                info_0_prk_ready_T = board_63_ready;
                info_0_prk_lpv_T = board_63_lpv;
            end
            7'b1000000: begin
                info_0_prk_ready_T = board_64_ready;
                info_0_prk_lpv_T = board_64_lpv;
            end
            7'b1000001: begin
                info_0_prk_ready_T = board_65_ready;
                info_0_prk_lpv_T = board_65_lpv;
            end 
            7'b1000010: begin
                info_0_prk_ready_T = board_66_ready;
                info_0_prk_lpv_T = board_66_lpv;
            end
            7'b1000011: begin
                info_0_prk_ready_T = board_67_ready;
                info_0_prk_lpv_T = board_67_lpv;
            end
            default: begin
                info_0_prk_ready_T = 1'b1;
                info_0_prk_lpv_T = 3'h0;
            end
        endcase
    end

    reg info_1_prk_ready_T;
    reg [2:0]info_1_prk_lpv_T;
    always @(*) begin
        casez (info_1_prk)
            7'b0000000: begin
                info_1_prk_ready_T = 1'b1;
                info_1_prk_lpv_T = 3'h0;
            end
            7'b0000001: begin
                info_1_prk_ready_T = board_1_ready;
                info_1_prk_lpv_T = board_1_lpv;
            end
            7'b0000010: begin
                info_1_prk_ready_T = board_2_ready;
                info_1_prk_lpv_T = board_2_lpv;
            end
            7'b0000011: begin
                info_1_prk_ready_T = board_3_ready;
                info_1_prk_lpv_T = board_3_lpv;
            end
            7'b0000100: begin
                info_1_prk_ready_T = board_4_ready;
                info_1_prk_lpv_T = board_4_lpv;
            end
            7'b0000101: begin
                info_1_prk_ready_T = board_5_ready;
                info_1_prk_lpv_T = board_5_lpv;
            end
            7'b0000110: begin
                info_1_prk_ready_T = board_6_ready;
                info_1_prk_lpv_T = board_6_lpv;
            end
            7'b0000111: begin
                info_1_prk_ready_T = board_7_ready; 
                info_1_prk_lpv_T = board_7_lpv;
            end
            7'b0001000: begin
                info_1_prk_ready_T = board_8_ready;
                info_1_prk_lpv_T = board_8_lpv;
            end
            7'b0001001: begin
                info_1_prk_ready_T = board_9_ready;
                info_1_prk_lpv_T = board_9_lpv;
            end
            7'b0001010: begin
                info_1_prk_ready_T = board_10_ready;
                info_1_prk_lpv_T = board_10_lpv;
            end
            7'b0001011: begin
                info_1_prk_ready_T = board_11_ready;
                info_1_prk_lpv_T = board_11_lpv;
            end
            7'b0001100: begin
                info_1_prk_ready_T = board_12_ready;
                info_1_prk_lpv_T = board_12_lpv;
            end
            7'b0001101: begin
                info_1_prk_ready_T = board_13_ready;
                info_1_prk_lpv_T = board_13_lpv;
            end
            7'b0001110: begin
                info_1_prk_ready_T = board_14_ready;
                info_1_prk_lpv_T = board_14_lpv;
            end
            7'b0001111: begin
                info_1_prk_ready_T = board_15_ready;
                info_1_prk_lpv_T = board_15_lpv;
            end
            7'b0010000: begin
                info_1_prk_ready_T = board_16_ready;
                info_1_prk_lpv_T = board_16_lpv;
            end
            7'b0010001: begin
                info_1_prk_ready_T = board_17_ready;
                info_1_prk_lpv_T = board_17_lpv;
            end
            7'b0010010: begin
                info_1_prk_ready_T = board_18_ready;
                info_1_prk_lpv_T = board_18_lpv;
            end
            7'b0010011: begin
                info_1_prk_ready_T = board_19_ready;
                info_1_prk_lpv_T = board_19_lpv;
            end
            7'b0010100: begin
                info_1_prk_ready_T = board_20_ready;
                info_1_prk_lpv_T = board_20_lpv;
            end 
            7'b0010101: begin
                info_1_prk_ready_T = board_21_ready;
                info_1_prk_lpv_T = board_21_lpv;
            end
            7'b0010110: begin
                info_1_prk_ready_T = board_22_ready;
                info_1_prk_lpv_T = board_22_lpv;
            end
            7'b0010111: begin
                info_1_prk_ready_T = board_23_ready;
                info_1_prk_lpv_T = board_23_lpv;
            end
            7'b0011000: begin
                info_1_prk_ready_T = board_24_ready;
                info_1_prk_lpv_T = board_24_lpv;
            end
            7'b0011001: begin
                info_1_prk_ready_T = board_25_ready;
                info_1_prk_lpv_T = board_25_lpv;
            end
            7'b0011010: begin
                info_1_prk_ready_T = board_26_ready;
                info_1_prk_lpv_T = board_26_lpv;
            end
            7'b0011011: begin
                info_1_prk_ready_T = board_27_ready;
                info_1_prk_lpv_T = board_27_lpv;
            end
            7'b0011100: begin
                info_1_prk_ready_T = board_28_ready;
                info_1_prk_lpv_T = board_28_lpv;
            end
            7'b0011101: begin
                info_1_prk_ready_T = board_29_ready;
                info_1_prk_lpv_T = board_29_lpv;
            end
            7'b0011110: begin
                info_1_prk_ready_T = board_30_ready;
                info_1_prk_lpv_T = board_30_lpv;
            end
            7'b0011111: begin
                info_1_prk_ready_T = board_31_ready;
                info_1_prk_lpv_T = board_31_lpv;
            end
            7'b0100000: begin
                info_1_prk_ready_T = board_32_ready;
                info_1_prk_lpv_T = board_32_lpv;    
            end
            7'b0100001: begin
                info_1_prk_ready_T = board_33_ready;
                info_1_prk_lpv_T = board_33_lpv;
            end
            7'b0100010: begin   
                info_1_prk_ready_T = board_34_ready;
                info_1_prk_lpv_T = board_34_lpv;
            end
            7'b0100011: begin
                info_1_prk_ready_T = board_35_ready;
                info_1_prk_lpv_T = board_35_lpv;
            end
            7'b0100100: begin
                info_1_prk_ready_T = board_36_ready;
                info_1_prk_lpv_T = board_36_lpv;
            end
            7'b0100101: begin
                info_1_prk_ready_T = board_37_ready;
                info_1_prk_lpv_T = board_37_lpv;
            end
            7'b0100110: begin
                info_1_prk_ready_T = board_38_ready;
                info_1_prk_lpv_T = board_38_lpv;
            end
            7'b0100111: begin
                info_1_prk_ready_T = board_39_ready;
                info_1_prk_lpv_T = board_39_lpv;
            end
            7'b0101000: begin
                info_1_prk_ready_T = board_40_ready;
                info_1_prk_lpv_T = board_40_lpv;
            end
            7'b0101001: begin
                info_1_prk_ready_T = board_41_ready;
                info_1_prk_lpv_T = board_41_lpv;
            end
            7'b0101010: begin
                info_1_prk_ready_T = board_42_ready;
                info_1_prk_lpv_T = board_42_lpv;
            end 
            7'b0101011: begin
                info_1_prk_ready_T = board_43_ready;
                info_1_prk_lpv_T = board_43_lpv;
            end
            7'b0101100: begin
                info_1_prk_ready_T = board_44_ready;
                info_1_prk_lpv_T = board_44_lpv;
            end
            7'b0101101: begin
                info_1_prk_ready_T = board_45_ready;
                info_1_prk_lpv_T = board_45_lpv;
            end
            7'b0101110: begin
                info_1_prk_ready_T = board_46_ready;
                info_1_prk_lpv_T = board_46_lpv;
            end
            7'b0101111: begin
                info_1_prk_ready_T = board_47_ready;
                info_1_prk_lpv_T = board_47_lpv;
            end
            7'b0110000: begin
                info_1_prk_ready_T = board_48_ready;
                info_1_prk_lpv_T = board_48_lpv;
            end
            7'b0110001: begin
                info_1_prk_ready_T = board_49_ready;
                info_1_prk_lpv_T = board_49_lpv;
            end
            7'b0110010: begin   
                info_1_prk_ready_T = board_50_ready;
                info_1_prk_lpv_T = board_50_lpv;
            end
            7'b0110011: begin
                info_1_prk_ready_T = board_51_ready;
                info_1_prk_lpv_T = board_51_lpv;
            end
            7'b0110100: begin
                info_1_prk_ready_T = board_52_ready;
                info_1_prk_lpv_T = board_52_lpv;
            end
            7'b0110101: begin   
                info_1_prk_ready_T = board_53_ready;
                info_1_prk_lpv_T = board_53_lpv;
            end
            7'b0110110: begin
                info_1_prk_ready_T = board_54_ready;
                info_1_prk_lpv_T = board_54_lpv;
            end
            7'b0110111: begin
                info_1_prk_ready_T = board_55_ready;
                info_1_prk_lpv_T = board_55_lpv;
            end
            7'b0111000: begin
                info_1_prk_ready_T = board_56_ready;
                info_1_prk_lpv_T = board_56_lpv;
            end
            7'b0111001: begin
                info_1_prk_ready_T = board_57_ready;
                info_1_prk_lpv_T = board_57_lpv;
            end
            7'b0111010: begin
                info_1_prk_ready_T = board_58_ready;
                info_1_prk_lpv_T = board_58_lpv;
            end
            7'b0111011: begin
                info_1_prk_ready_T = board_59_ready;
                info_1_prk_lpv_T = board_59_lpv;
            end
            7'b0111100: begin
                info_1_prk_ready_T = board_60_ready;
                info_1_prk_lpv_T = board_60_lpv;
            end
            7'b0111101: begin
                info_1_prk_ready_T = board_61_ready;
                info_1_prk_lpv_T = board_61_lpv;
            end
            7'b0111110: begin
                info_1_prk_ready_T = board_62_ready;
                info_1_prk_lpv_T = board_62_lpv;
            end
            7'b0111111: begin
                info_1_prk_ready_T = board_63_ready;
                info_1_prk_lpv_T = board_63_lpv;
            end
            7'b1000000: begin
                info_1_prk_ready_T = board_64_ready;
                info_1_prk_lpv_T = board_64_lpv;
            end
            7'b1000001: begin
                info_1_prk_ready_T = board_65_ready;
                info_1_prk_lpv_T = board_65_lpv;
            end
            7'b1000010: begin
                info_1_prk_ready_T = board_66_ready;
                info_1_prk_lpv_T = board_66_lpv;
            end
            7'b1000011: begin
                info_1_prk_ready_T = board_67_ready;
                info_1_prk_lpv_T = board_67_lpv;
            end
            default: begin
                info_1_prk_ready_T = 1'b1;
                info_1_prk_lpv_T = 3'h0;
            end
        endcase
    end

    reg info_2_prk_ready_T;
    reg [2:0]info_2_prk_lpv_T;
    always @(*) begin
        casez (info_2_prk)
            7'b0000000: begin
                info_2_prk_ready_T = 1'b1;
                info_2_prk_lpv_T = 3'h0;
            end
            7'b0000001: begin
                info_2_prk_ready_T = board_1_ready;
                info_2_prk_lpv_T = board_1_lpv;
            end
            7'b0000010: begin
                info_2_prk_ready_T = board_2_ready;
                info_2_prk_lpv_T = board_2_lpv;
            end
            7'b0000011: begin
                info_2_prk_ready_T = board_3_ready;
                info_2_prk_lpv_T = board_3_lpv;
            end
            7'b0000100: begin
                info_2_prk_ready_T = board_4_ready;
                info_2_prk_lpv_T = board_4_lpv;
            end
            7'b0000101: begin
                info_2_prk_ready_T = board_5_ready;
                info_2_prk_lpv_T = board_5_lpv;
            end
            7'b0000110: begin
                info_2_prk_ready_T = board_6_ready;
                info_2_prk_lpv_T = board_6_lpv;
            end
            7'b0000111: begin
                info_2_prk_ready_T = board_7_ready;
                info_2_prk_lpv_T = board_7_lpv;
            end
            7'b0001000: begin
                info_2_prk_ready_T = board_8_ready;
                info_2_prk_lpv_T = board_8_lpv; 
            end
            7'b0001001: begin
                info_2_prk_ready_T = board_9_ready;
                info_2_prk_lpv_T = board_9_lpv;
            end
            7'b0001010: begin
                info_2_prk_ready_T = board_10_ready;
                info_2_prk_lpv_T = board_10_lpv;
            end
            7'b0001011: begin
                info_2_prk_ready_T = board_11_ready;
                info_2_prk_lpv_T = board_11_lpv;    
            end
            7'b0001100: begin
                info_2_prk_ready_T = board_12_ready;
                info_2_prk_lpv_T = board_12_lpv;
            end
            7'b0001101: begin
                info_2_prk_ready_T = board_13_ready;
                info_2_prk_lpv_T = board_13_lpv;
            end
            7'b0001110: begin
                info_2_prk_ready_T = board_14_ready;
                info_2_prk_lpv_T = board_14_lpv;
            end
            7'b0001111: begin
                info_2_prk_ready_T = board_15_ready;
                info_2_prk_lpv_T = board_15_lpv;
            end
            7'b0010000: begin
                info_2_prk_ready_T = board_16_ready;
                info_2_prk_lpv_T = board_16_lpv;
            end
            7'b0010001: begin
                info_2_prk_ready_T = board_17_ready;
                info_2_prk_lpv_T = board_17_lpv;
            end
            7'b0010010: begin
                info_2_prk_ready_T = board_18_ready;
                info_2_prk_lpv_T = board_18_lpv;
            end
            7'b0010011: begin
                info_2_prk_ready_T = board_19_ready;
                info_2_prk_lpv_T = board_19_lpv;
            end
            7'b0010100: begin
                info_2_prk_ready_T = board_20_ready;
                info_2_prk_lpv_T = board_20_lpv;
            end
            7'b0010101: begin   
                info_2_prk_ready_T = board_21_ready;
                info_2_prk_lpv_T = board_21_lpv;
            end
            7'b0010110: begin
                info_2_prk_ready_T = board_22_ready;
                info_2_prk_lpv_T = board_22_lpv;
            end
            7'b0010111: begin
                info_2_prk_ready_T = board_23_ready;
                info_2_prk_lpv_T = board_23_lpv;
            end
            7'b0011000: begin
                info_2_prk_ready_T = board_24_ready;
                info_2_prk_lpv_T = board_24_lpv;
            end
            7'b0011001: begin
                info_2_prk_ready_T = board_25_ready;
                info_2_prk_lpv_T = board_25_lpv;    
            end 
            7'b0011010: begin
                info_2_prk_ready_T = board_26_ready;
                info_2_prk_lpv_T = board_26_lpv;
            end
            7'b0011011: begin
                info_2_prk_ready_T = board_27_ready;
                info_2_prk_lpv_T = board_27_lpv;
            end
            7'b0011100: begin
                info_2_prk_ready_T = board_28_ready;
                info_2_prk_lpv_T = board_28_lpv;
            end
            7'b0011101: begin
                info_2_prk_ready_T = board_29_ready;
                info_2_prk_lpv_T = board_29_lpv;
            end
            7'b0011110: begin
                info_2_prk_ready_T = board_30_ready;
                info_2_prk_lpv_T = board_30_lpv;
            end
            7'b0011111: begin
                info_2_prk_ready_T = board_31_ready;
                info_2_prk_lpv_T = board_31_lpv;
            end
            7'b0100000: begin
                info_2_prk_ready_T = board_32_ready;
                info_2_prk_lpv_T = board_32_lpv;
            end
            7'b0100001: begin
                info_2_prk_ready_T = board_33_ready;
                info_2_prk_lpv_T = board_33_lpv;
            end
            7'b0100010: begin
                info_2_prk_ready_T = board_34_ready;
                info_2_prk_lpv_T = board_34_lpv;
            end
            7'b0100011: begin
                info_2_prk_ready_T = board_35_ready;
                info_2_prk_lpv_T = board_35_lpv;
            end
            7'b0100100: begin
                info_2_prk_ready_T = board_36_ready;
                info_2_prk_lpv_T = board_36_lpv;
            end
            7'b0100101: begin
                info_2_prk_ready_T = board_37_ready;
                info_2_prk_lpv_T = board_37_lpv;
            end
            7'b0100110: begin
                info_2_prk_ready_T = board_38_ready;
                info_2_prk_lpv_T = board_38_lpv;
            end
            7'b0100111: begin
                info_2_prk_ready_T = board_39_ready;
                info_2_prk_lpv_T = board_39_lpv;
            end
            7'b0101000: begin
                info_2_prk_ready_T = board_40_ready;
                info_2_prk_lpv_T = board_40_lpv;
            end
            7'b0101001: begin
                info_2_prk_ready_T = board_41_ready;
                info_2_prk_lpv_T = board_41_lpv;
            end
            7'b0101010: begin
                info_2_prk_ready_T = board_42_ready;
                info_2_prk_lpv_T = board_42_lpv;
            end
            7'b0101011: begin
                info_2_prk_ready_T = board_43_ready;
                info_2_prk_lpv_T = board_43_lpv;
            end
            7'b0101100: begin   
                info_2_prk_ready_T = board_44_ready;
                info_2_prk_lpv_T = board_44_lpv;
            end
            7'b0101101: begin
                info_2_prk_ready_T = board_45_ready;
                info_2_prk_lpv_T = board_45_lpv;
            end
            7'b0101110: begin
                info_2_prk_ready_T = board_46_ready;
                info_2_prk_lpv_T = board_46_lpv;
            end
            7'b0101111: begin
                info_2_prk_ready_T = board_47_ready;
                info_2_prk_lpv_T = board_47_lpv;
            end
            7'b0110000: begin
                info_2_prk_ready_T = board_48_ready;
                info_2_prk_lpv_T = board_48_lpv;
            end
            7'b0110001: begin
                info_2_prk_ready_T = board_49_ready;
                info_2_prk_lpv_T = board_49_lpv;
            end
            7'b0110010: begin
                info_2_prk_ready_T = board_50_ready;
                info_2_prk_lpv_T = board_50_lpv;
            end
            7'b0110011: begin
                info_2_prk_ready_T = board_51_ready;
                info_2_prk_lpv_T = board_51_lpv;
            end
            7'b0110100: begin
                info_2_prk_ready_T = board_52_ready;
                info_2_prk_lpv_T = board_52_lpv;
            end
            7'b0110101: begin
                info_2_prk_ready_T = board_53_ready;
                info_2_prk_lpv_T = board_53_lpv;
            end
            7'b0110110: begin
                info_2_prk_ready_T = board_54_ready;
                info_2_prk_lpv_T = board_54_lpv;
            end
            7'b0110111: begin
                info_2_prk_ready_T = board_55_ready;
                info_2_prk_lpv_T = board_55_lpv;
            end
            7'b0111000: begin
                info_2_prk_ready_T = board_56_ready;
                info_2_prk_lpv_T = board_56_lpv;
            end
            7'b0111001: begin
                info_2_prk_ready_T = board_57_ready;
                info_2_prk_lpv_T = board_57_lpv;
            end
            7'b0111010: begin
                info_2_prk_ready_T = board_58_ready;
                info_2_prk_lpv_T = board_58_lpv;
            end
            7'b0111011: begin
                info_2_prk_ready_T = board_59_ready;
                info_2_prk_lpv_T = board_59_lpv;
            end
            7'b0111100: begin
                info_2_prk_ready_T = board_60_ready;
                info_2_prk_lpv_T = board_60_lpv;
            end
            7'b0111101: begin
                info_2_prk_ready_T = board_61_ready;
                info_2_prk_lpv_T = board_61_lpv;
            end
            7'b0111110: begin
                info_2_prk_ready_T = board_62_ready;
                info_2_prk_lpv_T = board_62_lpv;
            end
            7'b0111111: begin
                info_2_prk_ready_T = board_63_ready;
                info_2_prk_lpv_T = board_63_lpv;
            end
            7'b1000000: begin
                info_2_prk_ready_T = board_64_ready;
                info_2_prk_lpv_T = board_64_lpv;
            end
            7'b1000001: begin
                info_2_prk_ready_T = board_65_ready;
                info_2_prk_lpv_T = board_65_lpv;
            end
            7'b1000010: begin
                info_2_prk_ready_T = board_66_ready;
                info_2_prk_lpv_T = board_66_lpv;
            end
            7'b1000011: begin
                info_2_prk_ready_T = board_67_ready;
                info_2_prk_lpv_T = board_67_lpv;
            end
            default: begin
                info_2_prk_ready_T = 1'b1;
                info_2_prk_lpv_T = 3'h0;
            end
        endcase
    end

    // 实现左移；补0的目的：防止位宽溢出

    wire [3:0] board_1_lpv_sll = {1'b0, board_1_lpv}<<1;
    wire [3:0] board_2_lpv_sll = {1'b0, board_2_lpv}<<1;
    wire [3:0] board_3_lpv_sll = {1'b0, board_3_lpv}<<1;
    wire [3:0] board_4_lpv_sll = {1'b0, board_4_lpv}<<1;
    wire [3:0] board_5_lpv_sll = {1'b0, board_5_lpv}<<1;
    wire [3:0] board_6_lpv_sll = {1'b0, board_6_lpv}<<1;
    wire [3:0] board_7_lpv_sll = {1'b0, board_7_lpv}<<1;
    wire [3:0] board_8_lpv_sll = {1'b0, board_8_lpv}<<1;
    wire [3:0] board_9_lpv_sll = {1'b0, board_9_lpv}<<1;
    wire [3:0] board_10_lpv_sll = {1'b0, board_10_lpv}<<1;
    wire [3:0] board_11_lpv_sll = {1'b0, board_11_lpv}<<1;
    wire [3:0] board_12_lpv_sll = {1'b0, board_12_lpv}<<1;
    wire [3:0] board_13_lpv_sll = {1'b0, board_13_lpv}<<1;
    wire [3:0] board_14_lpv_sll = {1'b0, board_14_lpv}<<1;
    wire [3:0] board_15_lpv_sll = {1'b0, board_15_lpv}<<1;
    wire [3:0] board_16_lpv_sll = {1'b0, board_16_lpv}<<1;
    wire [3:0] board_17_lpv_sll = {1'b0, board_17_lpv}<<1;
    wire [3:0] board_18_lpv_sll = {1'b0, board_18_lpv}<<1;
    wire [3:0] board_19_lpv_sll = {1'b0, board_19_lpv}<<1;
    wire [3:0] board_20_lpv_sll = {1'b0, board_20_lpv}<<1;
    wire [3:0] board_21_lpv_sll = {1'b0, board_21_lpv}<<1;
    wire [3:0] board_22_lpv_sll = {1'b0, board_22_lpv}<<1;
    wire [3:0] board_23_lpv_sll = {1'b0, board_23_lpv}<<1;
    wire [3:0] board_24_lpv_sll = {1'b0, board_24_lpv}<<1;
    wire [3:0] board_25_lpv_sll = {1'b0, board_25_lpv}<<1;
    wire [3:0] board_26_lpv_sll = {1'b0, board_26_lpv}<<1;
    wire [3:0] board_27_lpv_sll = {1'b0, board_27_lpv}<<1;
    wire [3:0] board_28_lpv_sll = {1'b0, board_28_lpv}<<1;
    wire [3:0] board_29_lpv_sll = {1'b0, board_29_lpv}<<1;
    wire [3:0] board_30_lpv_sll = {1'b0, board_30_lpv}<<1;
    wire [3:0] board_31_lpv_sll = {1'b0, board_31_lpv}<<1;
    wire [3:0] board_32_lpv_sll = {1'b0, board_32_lpv}<<1;
    wire [3:0] board_33_lpv_sll = {1'b0, board_33_lpv}<<1;
    wire [3:0] board_34_lpv_sll = {1'b0, board_34_lpv}<<1;
    wire [3:0] board_35_lpv_sll = {1'b0, board_35_lpv}<<1;
    wire [3:0] board_36_lpv_sll = {1'b0, board_36_lpv}<<1;
    wire [3:0] board_37_lpv_sll = {1'b0, board_37_lpv}<<1;
    wire [3:0] board_38_lpv_sll = {1'b0, board_38_lpv}<<1;
    wire [3:0] board_39_lpv_sll = {1'b0, board_39_lpv}<<1;
    wire [3:0] board_40_lpv_sll = {1'b0, board_40_lpv}<<1;
    wire [3:0] board_41_lpv_sll = {1'b0, board_41_lpv}<<1;
    wire [3:0] board_42_lpv_sll = {1'b0, board_42_lpv}<<1;
    wire [3:0] board_43_lpv_sll = {1'b0, board_43_lpv}<<1;
    wire [3:0] board_44_lpv_sll = {1'b0, board_44_lpv}<<1;
    wire [3:0] board_45_lpv_sll = {1'b0, board_45_lpv}<<1;
    wire [3:0] board_46_lpv_sll = {1'b0, board_46_lpv}<<1;
    wire [3:0] board_47_lpv_sll = {1'b0, board_47_lpv}<<1;
    wire [3:0] board_48_lpv_sll = {1'b0, board_48_lpv}<<1;
    wire [3:0] board_49_lpv_sll = {1'b0, board_49_lpv}<<1;
    wire [3:0] board_50_lpv_sll = {1'b0, board_50_lpv}<<1;
    wire [3:0] board_51_lpv_sll = {1'b0, board_51_lpv}<<1;
    wire [3:0] board_52_lpv_sll = {1'b0, board_52_lpv}<<1;
    wire [3:0] board_53_lpv_sll = {1'b0, board_53_lpv}<<1;
    wire [3:0] board_54_lpv_sll = {1'b0, board_54_lpv}<<1;
    wire [3:0] board_55_lpv_sll = {1'b0, board_55_lpv}<<1;
    wire [3:0] board_56_lpv_sll = {1'b0, board_56_lpv}<<1;
    wire [3:0] board_57_lpv_sll = {1'b0, board_57_lpv}<<1;
    wire [3:0] board_58_lpv_sll = {1'b0, board_58_lpv}<<1;
    wire [3:0] board_59_lpv_sll = {1'b0, board_59_lpv}<<1;
    wire [3:0] board_60_lpv_sll = {1'b0, board_60_lpv}<<1;
    wire [3:0] board_61_lpv_sll = {1'b0, board_61_lpv}<<1;
    wire [3:0] board_62_lpv_sll = {1'b0, board_62_lpv}<<1;
    wire [3:0] board_63_lpv_sll = {1'b0, board_63_lpv}<<1;
    wire [3:0] board_64_lpv_sll = {1'b0, board_64_lpv}<<1;
    wire [3:0] board_65_lpv_sll = {1'b0, board_65_lpv}<<1;
    wire [3:0] board_66_lpv_sll = {1'b0, board_66_lpv}<<1;
    wire [3:0] board_67_lpv_sll = {1'b0, board_67_lpv}<<1;

    
    wire wakeBus_0_prd_is_p1 = (wakeBus_0_prd == 7'd1);
    wire wakeBus_0_prd_is_p2 = (wakeBus_0_prd == 7'd2);
    wire wakeBus_0_prd_is_p3 = (wakeBus_0_prd == 7'd3);
    wire wakeBus_0_prd_is_p4 = (wakeBus_0_prd == 7'd4);
    wire wakeBus_0_prd_is_p5 = (wakeBus_0_prd == 7'd5);
    wire wakeBus_0_prd_is_p6 = (wakeBus_0_prd == 7'd6);
    wire wakeBus_0_prd_is_p7 = (wakeBus_0_prd == 7'd7);
    wire wakeBus_0_prd_is_p8 = (wakeBus_0_prd == 7'd8);
    wire wakeBus_0_prd_is_p9 = (wakeBus_0_prd == 7'd9);
    wire wakeBus_0_prd_is_p10 = (wakeBus_0_prd == 7'd10);
    wire wakeBus_0_prd_is_p11 = (wakeBus_0_prd == 7'd11);
    wire wakeBus_0_prd_is_p12 = (wakeBus_0_prd == 7'd12);
    wire wakeBus_0_prd_is_p13 = (wakeBus_0_prd == 7'd13);
    wire wakeBus_0_prd_is_p14 = (wakeBus_0_prd == 7'd14);
    wire wakeBus_0_prd_is_p15 = (wakeBus_0_prd == 7'd15);
    wire wakeBus_0_prd_is_p16 = (wakeBus_0_prd == 7'd16);
    wire wakeBus_0_prd_is_p17 = (wakeBus_0_prd == 7'd17);
    wire wakeBus_0_prd_is_p18 = (wakeBus_0_prd == 7'd18);
    wire wakeBus_0_prd_is_p19 = (wakeBus_0_prd == 7'd19);
    wire wakeBus_0_prd_is_p20 = (wakeBus_0_prd == 7'd20);
    wire wakeBus_0_prd_is_p21 = (wakeBus_0_prd == 7'd21);
    wire wakeBus_0_prd_is_p22 = (wakeBus_0_prd == 7'd22);
    wire wakeBus_0_prd_is_p23 = (wakeBus_0_prd == 7'd23);
    wire wakeBus_0_prd_is_p24 = (wakeBus_0_prd == 7'd24);
    wire wakeBus_0_prd_is_p25 = (wakeBus_0_prd == 7'd25);
    wire wakeBus_0_prd_is_p26 = (wakeBus_0_prd == 7'd26);
    wire wakeBus_0_prd_is_p27 = (wakeBus_0_prd == 7'd27);
    wire wakeBus_0_prd_is_p28 = (wakeBus_0_prd == 7'd28);
    wire wakeBus_0_prd_is_p29 = (wakeBus_0_prd == 7'd29);
    wire wakeBus_0_prd_is_p30 = (wakeBus_0_prd == 7'd30);
    wire wakeBus_0_prd_is_p31 = (wakeBus_0_prd == 7'd31);
    wire wakeBus_0_prd_is_p32 = (wakeBus_0_prd == 7'd32);
    wire wakeBus_0_prd_is_p33 = (wakeBus_0_prd == 7'd33);
    wire wakeBus_0_prd_is_p34 = (wakeBus_0_prd == 7'd34);
    wire wakeBus_0_prd_is_p35 = (wakeBus_0_prd == 7'd35);
    wire wakeBus_0_prd_is_p36 = (wakeBus_0_prd == 7'd36);
    wire wakeBus_0_prd_is_p37 = (wakeBus_0_prd == 7'd37);
    wire wakeBus_0_prd_is_p38 = (wakeBus_0_prd == 7'd38);
    wire wakeBus_0_prd_is_p39 = (wakeBus_0_prd == 7'd39);
    wire wakeBus_0_prd_is_p40 = (wakeBus_0_prd == 7'd40);
    wire wakeBus_0_prd_is_p41 = (wakeBus_0_prd == 7'd41);
    wire wakeBus_0_prd_is_p42 = (wakeBus_0_prd == 7'd42);
    wire wakeBus_0_prd_is_p43 = (wakeBus_0_prd == 7'd43);
    wire wakeBus_0_prd_is_p44 = (wakeBus_0_prd == 7'd44);
    wire wakeBus_0_prd_is_p45 = (wakeBus_0_prd == 7'd45);
    wire wakeBus_0_prd_is_p46 = (wakeBus_0_prd == 7'd46);
    wire wakeBus_0_prd_is_p47 = (wakeBus_0_prd == 7'd47);
    wire wakeBus_0_prd_is_p48 = (wakeBus_0_prd == 7'd48);
    wire wakeBus_0_prd_is_p49 = (wakeBus_0_prd == 7'd49);
    wire wakeBus_0_prd_is_p50 = (wakeBus_0_prd == 7'd50);
    wire wakeBus_0_prd_is_p51 = (wakeBus_0_prd == 7'd51);
    wire wakeBus_0_prd_is_p52 = (wakeBus_0_prd == 7'd52);
    wire wakeBus_0_prd_is_p53 = (wakeBus_0_prd == 7'd53);
    wire wakeBus_0_prd_is_p54 = (wakeBus_0_prd == 7'd54);
    wire wakeBus_0_prd_is_p55 = (wakeBus_0_prd == 7'd55);
    wire wakeBus_0_prd_is_p56 = (wakeBus_0_prd == 7'd56);
    wire wakeBus_0_prd_is_p57 = (wakeBus_0_prd == 7'd57);
    wire wakeBus_0_prd_is_p58 = (wakeBus_0_prd == 7'd58);
    wire wakeBus_0_prd_is_p59 = (wakeBus_0_prd == 7'd59);
    wire wakeBus_0_prd_is_p60 = (wakeBus_0_prd == 7'd60);
    wire wakeBus_0_prd_is_p61 = (wakeBus_0_prd == 7'd61);
    wire wakeBus_0_prd_is_p62 = (wakeBus_0_prd == 7'd62);
    wire wakeBus_0_prd_is_p63 = (wakeBus_0_prd == 7'd63);
    wire wakeBus_0_prd_is_p64 = (wakeBus_0_prd == 7'd64);
    wire wakeBus_0_prd_is_p65 = (wakeBus_0_prd == 7'd65);
    wire wakeBus_0_prd_is_p66 = (wakeBus_0_prd == 7'd66);
    wire wakeBus_0_prd_is_p67 = (wakeBus_0_prd == 7'd67);

    wire wakeBus_1_prd_is_p1 = (wakeBus_1_prd == 7'd1);
    wire wakeBus_1_prd_is_p2 = (wakeBus_1_prd == 7'd2);
    wire wakeBus_1_prd_is_p3 = (wakeBus_1_prd == 7'd3);
    wire wakeBus_1_prd_is_p4 = (wakeBus_1_prd == 7'd4);
    wire wakeBus_1_prd_is_p5 = (wakeBus_1_prd == 7'd5);
    wire wakeBus_1_prd_is_p6 = (wakeBus_1_prd == 7'd6);
    wire wakeBus_1_prd_is_p7 = (wakeBus_1_prd == 7'd7);
    wire wakeBus_1_prd_is_p8 = (wakeBus_1_prd == 7'd8);
    wire wakeBus_1_prd_is_p9 = (wakeBus_1_prd == 7'd9);
    wire wakeBus_1_prd_is_p10 = (wakeBus_1_prd == 7'd10);
    wire wakeBus_1_prd_is_p11 = (wakeBus_1_prd == 7'd11);
    wire wakeBus_1_prd_is_p12 = (wakeBus_1_prd == 7'd12);
    wire wakeBus_1_prd_is_p13 = (wakeBus_1_prd == 7'd13);
    wire wakeBus_1_prd_is_p14 = (wakeBus_1_prd == 7'd14);
    wire wakeBus_1_prd_is_p15 = (wakeBus_1_prd == 7'd15);
    wire wakeBus_1_prd_is_p16 = (wakeBus_1_prd == 7'd16);
    wire wakeBus_1_prd_is_p17 = (wakeBus_1_prd == 7'd17);
    wire wakeBus_1_prd_is_p18 = (wakeBus_1_prd == 7'd18);
    wire wakeBus_1_prd_is_p19 = (wakeBus_1_prd == 7'd19);
    wire wakeBus_1_prd_is_p20 = (wakeBus_1_prd == 7'd20);
    wire wakeBus_1_prd_is_p21 = (wakeBus_1_prd == 7'd21);
    wire wakeBus_1_prd_is_p22 = (wakeBus_1_prd == 7'd22);
    wire wakeBus_1_prd_is_p23 = (wakeBus_1_prd == 7'd23);
    wire wakeBus_1_prd_is_p24 = (wakeBus_1_prd == 7'd24);
    wire wakeBus_1_prd_is_p25 = (wakeBus_1_prd == 7'd25);
    wire wakeBus_1_prd_is_p26 = (wakeBus_1_prd == 7'd26);
    wire wakeBus_1_prd_is_p27 = (wakeBus_1_prd == 7'd27);
    wire wakeBus_1_prd_is_p28 = (wakeBus_1_prd == 7'd28);
    wire wakeBus_1_prd_is_p29 = (wakeBus_1_prd == 7'd29);
    wire wakeBus_1_prd_is_p30 = (wakeBus_1_prd == 7'd30);
    wire wakeBus_1_prd_is_p31 = (wakeBus_1_prd == 7'd31);
    wire wakeBus_1_prd_is_p32 = (wakeBus_1_prd == 7'd32);
    wire wakeBus_1_prd_is_p33 = (wakeBus_1_prd == 7'd33);
    wire wakeBus_1_prd_is_p34 = (wakeBus_1_prd == 7'd34);
    wire wakeBus_1_prd_is_p35 = (wakeBus_1_prd == 7'd35);
    wire wakeBus_1_prd_is_p36 = (wakeBus_1_prd == 7'd36);
    wire wakeBus_1_prd_is_p37 = (wakeBus_1_prd == 7'd37);
    wire wakeBus_1_prd_is_p38 = (wakeBus_1_prd == 7'd38);
    wire wakeBus_1_prd_is_p39 = (wakeBus_1_prd == 7'd39);
    wire wakeBus_1_prd_is_p40 = (wakeBus_1_prd == 7'd40);
    wire wakeBus_1_prd_is_p41 = (wakeBus_1_prd == 7'd41);
    wire wakeBus_1_prd_is_p42 = (wakeBus_1_prd == 7'd42);
    wire wakeBus_1_prd_is_p43 = (wakeBus_1_prd == 7'd43);
    wire wakeBus_1_prd_is_p44 = (wakeBus_1_prd == 7'd44);
    wire wakeBus_1_prd_is_p45 = (wakeBus_1_prd == 7'd45);
    wire wakeBus_1_prd_is_p46 = (wakeBus_1_prd == 7'd46);
    wire wakeBus_1_prd_is_p47 = (wakeBus_1_prd == 7'd47);
    wire wakeBus_1_prd_is_p48 = (wakeBus_1_prd == 7'd48);
    wire wakeBus_1_prd_is_p49 = (wakeBus_1_prd == 7'd49);
    wire wakeBus_1_prd_is_p50 = (wakeBus_1_prd == 7'd50);
    wire wakeBus_1_prd_is_p51 = (wakeBus_1_prd == 7'd51);
    wire wakeBus_1_prd_is_p52 = (wakeBus_1_prd == 7'd52);
    wire wakeBus_1_prd_is_p53 = (wakeBus_1_prd == 7'd53);
    wire wakeBus_1_prd_is_p54 = (wakeBus_1_prd == 7'd54);
    wire wakeBus_1_prd_is_p55 = (wakeBus_1_prd == 7'd55);
    wire wakeBus_1_prd_is_p56 = (wakeBus_1_prd == 7'd56);
    wire wakeBus_1_prd_is_p57 = (wakeBus_1_prd == 7'd57);
    wire wakeBus_1_prd_is_p58 = (wakeBus_1_prd == 7'd58);
    wire wakeBus_1_prd_is_p59 = (wakeBus_1_prd == 7'd59);
    wire wakeBus_1_prd_is_p60 = (wakeBus_1_prd == 7'd60);
    wire wakeBus_1_prd_is_p61 = (wakeBus_1_prd == 7'd61);
    wire wakeBus_1_prd_is_p62 = (wakeBus_1_prd == 7'd62);
    wire wakeBus_1_prd_is_p63 = (wakeBus_1_prd == 7'd63);
    wire wakeBus_1_prd_is_p64 = (wakeBus_1_prd == 7'd64);
    wire wakeBus_1_prd_is_p65 = (wakeBus_1_prd == 7'd65);
    wire wakeBus_1_prd_is_p66 = (wakeBus_1_prd == 7'd66);
    wire wakeBus_1_prd_is_p67 = (wakeBus_1_prd == 7'd67);

    wire wakeBus_2_prd_is_p1 = (wakeBus_2_prd == 7'd1);
    wire wakeBus_2_prd_is_p2 = (wakeBus_2_prd == 7'd2);
    wire wakeBus_2_prd_is_p3 = (wakeBus_2_prd == 7'd3);
    wire wakeBus_2_prd_is_p4 = (wakeBus_2_prd == 7'd4);
    wire wakeBus_2_prd_is_p5 = (wakeBus_2_prd == 7'd5);
    wire wakeBus_2_prd_is_p6 = (wakeBus_2_prd == 7'd6);
    wire wakeBus_2_prd_is_p7 = (wakeBus_2_prd == 7'd7);
    wire wakeBus_2_prd_is_p8 = (wakeBus_2_prd == 7'd8);
    wire wakeBus_2_prd_is_p9 = (wakeBus_2_prd == 7'd9);
    wire wakeBus_2_prd_is_p10 = (wakeBus_2_prd == 7'd10);
    wire wakeBus_2_prd_is_p11 = (wakeBus_2_prd == 7'd11);
    wire wakeBus_2_prd_is_p12 = (wakeBus_2_prd == 7'd12);
    wire wakeBus_2_prd_is_p13 = (wakeBus_2_prd == 7'd13);
    wire wakeBus_2_prd_is_p14 = (wakeBus_2_prd == 7'd14);
    wire wakeBus_2_prd_is_p15 = (wakeBus_2_prd == 7'd15);
    wire wakeBus_2_prd_is_p16 = (wakeBus_2_prd == 7'd16);
    wire wakeBus_2_prd_is_p17 = (wakeBus_2_prd == 7'd17);
    wire wakeBus_2_prd_is_p18 = (wakeBus_2_prd == 7'd18);
    wire wakeBus_2_prd_is_p19 = (wakeBus_2_prd == 7'd19);
    wire wakeBus_2_prd_is_p20 = (wakeBus_2_prd == 7'd20);
    wire wakeBus_2_prd_is_p21 = (wakeBus_2_prd == 7'd21);
    wire wakeBus_2_prd_is_p22 = (wakeBus_2_prd == 7'd22);
    wire wakeBus_2_prd_is_p23 = (wakeBus_2_prd == 7'd23);
    wire wakeBus_2_prd_is_p24 = (wakeBus_2_prd == 7'd24);
    wire wakeBus_2_prd_is_p25 = (wakeBus_2_prd == 7'd25);
    wire wakeBus_2_prd_is_p26 = (wakeBus_2_prd == 7'd26);
    wire wakeBus_2_prd_is_p27 = (wakeBus_2_prd == 7'd27);
    wire wakeBus_2_prd_is_p28 = (wakeBus_2_prd == 7'd28);
    wire wakeBus_2_prd_is_p29 = (wakeBus_2_prd == 7'd29);
    wire wakeBus_2_prd_is_p30 = (wakeBus_2_prd == 7'd30);
    wire wakeBus_2_prd_is_p31 = (wakeBus_2_prd == 7'd31);
    wire wakeBus_2_prd_is_p32 = (wakeBus_2_prd == 7'd32);
    wire wakeBus_2_prd_is_p33 = (wakeBus_2_prd == 7'd33);
    wire wakeBus_2_prd_is_p34 = (wakeBus_2_prd == 7'd34);
    wire wakeBus_2_prd_is_p35 = (wakeBus_2_prd == 7'd35);
    wire wakeBus_2_prd_is_p36 = (wakeBus_2_prd == 7'd36);
    wire wakeBus_2_prd_is_p37 = (wakeBus_2_prd == 7'd37);
    wire wakeBus_2_prd_is_p38 = (wakeBus_2_prd == 7'd38);
    wire wakeBus_2_prd_is_p39 = (wakeBus_2_prd == 7'd39);
    wire wakeBus_2_prd_is_p40 = (wakeBus_2_prd == 7'd40);
    wire wakeBus_2_prd_is_p41 = (wakeBus_2_prd == 7'd41);
    wire wakeBus_2_prd_is_p42 = (wakeBus_2_prd == 7'd42);
    wire wakeBus_2_prd_is_p43 = (wakeBus_2_prd == 7'd43);
    wire wakeBus_2_prd_is_p44 = (wakeBus_2_prd == 7'd44);
    wire wakeBus_2_prd_is_p45 = (wakeBus_2_prd == 7'd45);
    wire wakeBus_2_prd_is_p46 = (wakeBus_2_prd == 7'd46);
    wire wakeBus_2_prd_is_p47 = (wakeBus_2_prd == 7'd47);
    wire wakeBus_2_prd_is_p48 = (wakeBus_2_prd == 7'd48);
    wire wakeBus_2_prd_is_p49 = (wakeBus_2_prd == 7'd49);
    wire wakeBus_2_prd_is_p50 = (wakeBus_2_prd == 7'd50);
    wire wakeBus_2_prd_is_p51 = (wakeBus_2_prd == 7'd51);
    wire wakeBus_2_prd_is_p52 = (wakeBus_2_prd == 7'd52);
    wire wakeBus_2_prd_is_p53 = (wakeBus_2_prd == 7'd53);
    wire wakeBus_2_prd_is_p54 = (wakeBus_2_prd == 7'd54);
    wire wakeBus_2_prd_is_p55 = (wakeBus_2_prd == 7'd55);
    wire wakeBus_2_prd_is_p56 = (wakeBus_2_prd == 7'd56);
    wire wakeBus_2_prd_is_p57 = (wakeBus_2_prd == 7'd57);
    wire wakeBus_2_prd_is_p58 = (wakeBus_2_prd == 7'd58);
    wire wakeBus_2_prd_is_p59 = (wakeBus_2_prd == 7'd59);
    wire wakeBus_2_prd_is_p60 = (wakeBus_2_prd == 7'd60);
    wire wakeBus_2_prd_is_p61 = (wakeBus_2_prd == 7'd61);
    wire wakeBus_2_prd_is_p62 = (wakeBus_2_prd == 7'd62);
    wire wakeBus_2_prd_is_p63 = (wakeBus_2_prd == 7'd63);
    wire wakeBus_2_prd_is_p64 = (wakeBus_2_prd == 7'd64);
    wire wakeBus_2_prd_is_p65 = (wakeBus_2_prd == 7'd65);
    wire wakeBus_2_prd_is_p66 = (wakeBus_2_prd == 7'd66);
    wire wakeBus_2_prd_is_p67 = (wakeBus_2_prd == 7'd67);

    wire wakeBus_3_prd_is_p1 = (wakeBus_3_prd == 7'd1);
    wire wakeBus_3_prd_is_p2 = (wakeBus_3_prd == 7'd2);
    wire wakeBus_3_prd_is_p3 = (wakeBus_3_prd == 7'd3);
    wire wakeBus_3_prd_is_p4 = (wakeBus_3_prd == 7'd4);
    wire wakeBus_3_prd_is_p5 = (wakeBus_3_prd == 7'd5);
    wire wakeBus_3_prd_is_p6 = (wakeBus_3_prd == 7'd6);
    wire wakeBus_3_prd_is_p7 = (wakeBus_3_prd == 7'd7);
    wire wakeBus_3_prd_is_p8 = (wakeBus_3_prd == 7'd8);
    wire wakeBus_3_prd_is_p9 = (wakeBus_3_prd == 7'd9);
    wire wakeBus_3_prd_is_p10 = (wakeBus_3_prd == 7'd10);
    wire wakeBus_3_prd_is_p11 = (wakeBus_3_prd == 7'd11);
    wire wakeBus_3_prd_is_p12 = (wakeBus_3_prd == 7'd12);
    wire wakeBus_3_prd_is_p13 = (wakeBus_3_prd == 7'd13);
    wire wakeBus_3_prd_is_p14 = (wakeBus_3_prd == 7'd14);
    wire wakeBus_3_prd_is_p15 = (wakeBus_3_prd == 7'd15);
    wire wakeBus_3_prd_is_p16 = (wakeBus_3_prd == 7'd16);
    wire wakeBus_3_prd_is_p17 = (wakeBus_3_prd == 7'd17);
    wire wakeBus_3_prd_is_p18 = (wakeBus_3_prd == 7'd18);
    wire wakeBus_3_prd_is_p19 = (wakeBus_3_prd == 7'd19);
    wire wakeBus_3_prd_is_p20 = (wakeBus_3_prd == 7'd20);
    wire wakeBus_3_prd_is_p21 = (wakeBus_3_prd == 7'd21);
    wire wakeBus_3_prd_is_p22 = (wakeBus_3_prd == 7'd22);
    wire wakeBus_3_prd_is_p23 = (wakeBus_3_prd == 7'd23);
    wire wakeBus_3_prd_is_p24 = (wakeBus_3_prd == 7'd24);
    wire wakeBus_3_prd_is_p25 = (wakeBus_3_prd == 7'd25);
    wire wakeBus_3_prd_is_p26 = (wakeBus_3_prd == 7'd26);
    wire wakeBus_3_prd_is_p27 = (wakeBus_3_prd == 7'd27);
    wire wakeBus_3_prd_is_p28 = (wakeBus_3_prd == 7'd28);
    wire wakeBus_3_prd_is_p29 = (wakeBus_3_prd == 7'd29);
    wire wakeBus_3_prd_is_p30 = (wakeBus_3_prd == 7'd30);
    wire wakeBus_3_prd_is_p31 = (wakeBus_3_prd == 7'd31);
    wire wakeBus_3_prd_is_p32 = (wakeBus_3_prd == 7'd32);
    wire wakeBus_3_prd_is_p33 = (wakeBus_3_prd == 7'd33);
    wire wakeBus_3_prd_is_p34 = (wakeBus_3_prd == 7'd34);
    wire wakeBus_3_prd_is_p35 = (wakeBus_3_prd == 7'd35);
    wire wakeBus_3_prd_is_p36 = (wakeBus_3_prd == 7'd36);
    wire wakeBus_3_prd_is_p37 = (wakeBus_3_prd == 7'd37);
    wire wakeBus_3_prd_is_p38 = (wakeBus_3_prd == 7'd38);
    wire wakeBus_3_prd_is_p39 = (wakeBus_3_prd == 7'd39);
    wire wakeBus_3_prd_is_p40 = (wakeBus_3_prd == 7'd40);
    wire wakeBus_3_prd_is_p41 = (wakeBus_3_prd == 7'd41);
    wire wakeBus_3_prd_is_p42 = (wakeBus_3_prd == 7'd42);
    wire wakeBus_3_prd_is_p43 = (wakeBus_3_prd == 7'd43);
    wire wakeBus_3_prd_is_p44 = (wakeBus_3_prd == 7'd44);
    wire wakeBus_3_prd_is_p45 = (wakeBus_3_prd == 7'd45);
    wire wakeBus_3_prd_is_p46 = (wakeBus_3_prd == 7'd46);
    wire wakeBus_3_prd_is_p47 = (wakeBus_3_prd == 7'd47);
    wire wakeBus_3_prd_is_p48 = (wakeBus_3_prd == 7'd48);
    wire wakeBus_3_prd_is_p49 = (wakeBus_3_prd == 7'd49);
    wire wakeBus_3_prd_is_p50 = (wakeBus_3_prd == 7'd50);
    wire wakeBus_3_prd_is_p51 = (wakeBus_3_prd == 7'd51);
    wire wakeBus_3_prd_is_p52 = (wakeBus_3_prd == 7'd52);
    wire wakeBus_3_prd_is_p53 = (wakeBus_3_prd == 7'd53);
    wire wakeBus_3_prd_is_p54 = (wakeBus_3_prd == 7'd54);
    wire wakeBus_3_prd_is_p55 = (wakeBus_3_prd == 7'd55);
    wire wakeBus_3_prd_is_p56 = (wakeBus_3_prd == 7'd56);
    wire wakeBus_3_prd_is_p57 = (wakeBus_3_prd == 7'd57);
    wire wakeBus_3_prd_is_p58 = (wakeBus_3_prd == 7'd58);
    wire wakeBus_3_prd_is_p59 = (wakeBus_3_prd == 7'd59);
    wire wakeBus_3_prd_is_p60 = (wakeBus_3_prd == 7'd60);
    wire wakeBus_3_prd_is_p61 = (wakeBus_3_prd == 7'd61);
    wire wakeBus_3_prd_is_p62 = (wakeBus_3_prd == 7'd62);
    wire wakeBus_3_prd_is_p63 = (wakeBus_3_prd == 7'd63);
    wire wakeBus_3_prd_is_p64 = (wakeBus_3_prd == 7'd64);
    wire wakeBus_3_prd_is_p65 = (wakeBus_3_prd == 7'd65);
    wire wakeBus_3_prd_is_p66 = (wakeBus_3_prd == 7'd66);
    wire wakeBus_3_prd_is_p67 = (wakeBus_3_prd == 7'd67);

    wire wakeBus_4_prd_is_p1 = (wakeBus_4_prd == 7'd1);
    wire wakeBus_4_prd_is_p2 = (wakeBus_4_prd == 7'd2);
    wire wakeBus_4_prd_is_p3 = (wakeBus_4_prd == 7'd3);
    wire wakeBus_4_prd_is_p4 = (wakeBus_4_prd == 7'd4);
    wire wakeBus_4_prd_is_p5 = (wakeBus_4_prd == 7'd5);
    wire wakeBus_4_prd_is_p6 = (wakeBus_4_prd == 7'd6);
    wire wakeBus_4_prd_is_p7 = (wakeBus_4_prd == 7'd7);
    wire wakeBus_4_prd_is_p8 = (wakeBus_4_prd == 7'd8);
    wire wakeBus_4_prd_is_p9 = (wakeBus_4_prd == 7'd9);
    wire wakeBus_4_prd_is_p10 = (wakeBus_4_prd == 7'd10);
    wire wakeBus_4_prd_is_p11 = (wakeBus_4_prd == 7'd11);
    wire wakeBus_4_prd_is_p12 = (wakeBus_4_prd == 7'd12);
    wire wakeBus_4_prd_is_p13 = (wakeBus_4_prd == 7'd13);
    wire wakeBus_4_prd_is_p14 = (wakeBus_4_prd == 7'd14);
    wire wakeBus_4_prd_is_p15 = (wakeBus_4_prd == 7'd15);
    wire wakeBus_4_prd_is_p16 = (wakeBus_4_prd == 7'd16);
    wire wakeBus_4_prd_is_p17 = (wakeBus_4_prd == 7'd17);
    wire wakeBus_4_prd_is_p18 = (wakeBus_4_prd == 7'd18);
    wire wakeBus_4_prd_is_p19 = (wakeBus_4_prd == 7'd19);
    wire wakeBus_4_prd_is_p20 = (wakeBus_4_prd == 7'd20);
    wire wakeBus_4_prd_is_p21 = (wakeBus_4_prd == 7'd21);
    wire wakeBus_4_prd_is_p22 = (wakeBus_4_prd == 7'd22);
    wire wakeBus_4_prd_is_p23 = (wakeBus_4_prd == 7'd23);
    wire wakeBus_4_prd_is_p24 = (wakeBus_4_prd == 7'd24);
    wire wakeBus_4_prd_is_p25 = (wakeBus_4_prd == 7'd25);
    wire wakeBus_4_prd_is_p26 = (wakeBus_4_prd == 7'd26);
    wire wakeBus_4_prd_is_p27 = (wakeBus_4_prd == 7'd27);
    wire wakeBus_4_prd_is_p28 = (wakeBus_4_prd == 7'd28);
    wire wakeBus_4_prd_is_p29 = (wakeBus_4_prd == 7'd29);
    wire wakeBus_4_prd_is_p30 = (wakeBus_4_prd == 7'd30);
    wire wakeBus_4_prd_is_p31 = (wakeBus_4_prd == 7'd31);
    wire wakeBus_4_prd_is_p32 = (wakeBus_4_prd == 7'd32);
    wire wakeBus_4_prd_is_p33 = (wakeBus_4_prd == 7'd33);
    wire wakeBus_4_prd_is_p34 = (wakeBus_4_prd == 7'd34);
    wire wakeBus_4_prd_is_p35 = (wakeBus_4_prd == 7'd35);
    wire wakeBus_4_prd_is_p36 = (wakeBus_4_prd == 7'd36);
    wire wakeBus_4_prd_is_p37 = (wakeBus_4_prd == 7'd37);
    wire wakeBus_4_prd_is_p38 = (wakeBus_4_prd == 7'd38);
    wire wakeBus_4_prd_is_p39 = (wakeBus_4_prd == 7'd39);
    wire wakeBus_4_prd_is_p40 = (wakeBus_4_prd == 7'd40);
    wire wakeBus_4_prd_is_p41 = (wakeBus_4_prd == 7'd41);
    wire wakeBus_4_prd_is_p42 = (wakeBus_4_prd == 7'd42);
    wire wakeBus_4_prd_is_p43 = (wakeBus_4_prd == 7'd43);
    wire wakeBus_4_prd_is_p44 = (wakeBus_4_prd == 7'd44);
    wire wakeBus_4_prd_is_p45 = (wakeBus_4_prd == 7'd45);
    wire wakeBus_4_prd_is_p46 = (wakeBus_4_prd == 7'd46);
    wire wakeBus_4_prd_is_p47 = (wakeBus_4_prd == 7'd47);
    wire wakeBus_4_prd_is_p48 = (wakeBus_4_prd == 7'd48);
    wire wakeBus_4_prd_is_p49 = (wakeBus_4_prd == 7'd49);
    wire wakeBus_4_prd_is_p50 = (wakeBus_4_prd == 7'd50);
    wire wakeBus_4_prd_is_p51 = (wakeBus_4_prd == 7'd51);
    wire wakeBus_4_prd_is_p52 = (wakeBus_4_prd == 7'd52);
    wire wakeBus_4_prd_is_p53 = (wakeBus_4_prd == 7'd53);
    wire wakeBus_4_prd_is_p54 = (wakeBus_4_prd == 7'd54);
    wire wakeBus_4_prd_is_p55 = (wakeBus_4_prd == 7'd55);
    wire wakeBus_4_prd_is_p56 = (wakeBus_4_prd == 7'd56);
    wire wakeBus_4_prd_is_p57 = (wakeBus_4_prd == 7'd57);
    wire wakeBus_4_prd_is_p58 = (wakeBus_4_prd == 7'd58);
    wire wakeBus_4_prd_is_p59 = (wakeBus_4_prd == 7'd59);
    wire wakeBus_4_prd_is_p60 = (wakeBus_4_prd == 7'd60);
    wire wakeBus_4_prd_is_p61 = (wakeBus_4_prd == 7'd61);
    wire wakeBus_4_prd_is_p62 = (wakeBus_4_prd == 7'd62);
    wire wakeBus_4_prd_is_p63 = (wakeBus_4_prd == 7'd63);
    wire wakeBus_4_prd_is_p64 = (wakeBus_4_prd == 7'd64);
    wire wakeBus_4_prd_is_p65 = (wakeBus_4_prd == 7'd65);
    wire wakeBus_4_prd_is_p66 = (wakeBus_4_prd == 7'd66);
    wire wakeBus_4_prd_is_p67 = (wakeBus_4_prd == 7'd67);

    wire wakeBus_5_prd_is_p1 = (wakeBus_5_prd == 7'd1);
    wire wakeBus_5_prd_is_p2 = (wakeBus_5_prd == 7'd2);
    wire wakeBus_5_prd_is_p3 = (wakeBus_5_prd == 7'd3);
    wire wakeBus_5_prd_is_p4 = (wakeBus_5_prd == 7'd4);
    wire wakeBus_5_prd_is_p5 = (wakeBus_5_prd == 7'd5);
    wire wakeBus_5_prd_is_p6 = (wakeBus_5_prd == 7'd6);
    wire wakeBus_5_prd_is_p7 = (wakeBus_5_prd == 7'd7);
    wire wakeBus_5_prd_is_p8 = (wakeBus_5_prd == 7'd8);
    wire wakeBus_5_prd_is_p9 = (wakeBus_5_prd == 7'd9);
    wire wakeBus_5_prd_is_p10 = (wakeBus_5_prd == 7'd10);
    wire wakeBus_5_prd_is_p11 = (wakeBus_5_prd == 7'd11);
    wire wakeBus_5_prd_is_p12 = (wakeBus_5_prd == 7'd12);
    wire wakeBus_5_prd_is_p13 = (wakeBus_5_prd == 7'd13);
    wire wakeBus_5_prd_is_p14 = (wakeBus_5_prd == 7'd14);
    wire wakeBus_5_prd_is_p15 = (wakeBus_5_prd == 7'd15);
    wire wakeBus_5_prd_is_p16 = (wakeBus_5_prd == 7'd16);
    wire wakeBus_5_prd_is_p17 = (wakeBus_5_prd == 7'd17);
    wire wakeBus_5_prd_is_p18 = (wakeBus_5_prd == 7'd18);
    wire wakeBus_5_prd_is_p19 = (wakeBus_5_prd == 7'd19);
    wire wakeBus_5_prd_is_p20 = (wakeBus_5_prd == 7'd20);
    wire wakeBus_5_prd_is_p21 = (wakeBus_5_prd == 7'd21);
    wire wakeBus_5_prd_is_p22 = (wakeBus_5_prd == 7'd22);
    wire wakeBus_5_prd_is_p23 = (wakeBus_5_prd == 7'd23);
    wire wakeBus_5_prd_is_p24 = (wakeBus_5_prd == 7'd24);
    wire wakeBus_5_prd_is_p25 = (wakeBus_5_prd == 7'd25);
    wire wakeBus_5_prd_is_p26 = (wakeBus_5_prd == 7'd26);
    wire wakeBus_5_prd_is_p27 = (wakeBus_5_prd == 7'd27);
    wire wakeBus_5_prd_is_p28 = (wakeBus_5_prd == 7'd28);
    wire wakeBus_5_prd_is_p29 = (wakeBus_5_prd == 7'd29);
    wire wakeBus_5_prd_is_p30 = (wakeBus_5_prd == 7'd30);
    wire wakeBus_5_prd_is_p31 = (wakeBus_5_prd == 7'd31);
    wire wakeBus_5_prd_is_p32 = (wakeBus_5_prd == 7'd32);
    wire wakeBus_5_prd_is_p33 = (wakeBus_5_prd == 7'd33);
    wire wakeBus_5_prd_is_p34 = (wakeBus_5_prd == 7'd34);
    wire wakeBus_5_prd_is_p35 = (wakeBus_5_prd == 7'd35);
    wire wakeBus_5_prd_is_p36 = (wakeBus_5_prd == 7'd36);
    wire wakeBus_5_prd_is_p37 = (wakeBus_5_prd == 7'd37);
    wire wakeBus_5_prd_is_p38 = (wakeBus_5_prd == 7'd38);
    wire wakeBus_5_prd_is_p39 = (wakeBus_5_prd == 7'd39);
    wire wakeBus_5_prd_is_p40 = (wakeBus_5_prd == 7'd40);
    wire wakeBus_5_prd_is_p41 = (wakeBus_5_prd == 7'd41);
    wire wakeBus_5_prd_is_p42 = (wakeBus_5_prd == 7'd42);
    wire wakeBus_5_prd_is_p43 = (wakeBus_5_prd == 7'd43);
    wire wakeBus_5_prd_is_p44 = (wakeBus_5_prd == 7'd44);
    wire wakeBus_5_prd_is_p45 = (wakeBus_5_prd == 7'd45);
    wire wakeBus_5_prd_is_p46 = (wakeBus_5_prd == 7'd46);
    wire wakeBus_5_prd_is_p47 = (wakeBus_5_prd == 7'd47);
    wire wakeBus_5_prd_is_p48 = (wakeBus_5_prd == 7'd48);
    wire wakeBus_5_prd_is_p49 = (wakeBus_5_prd == 7'd49);
    wire wakeBus_5_prd_is_p50 = (wakeBus_5_prd == 7'd50);
    wire wakeBus_5_prd_is_p51 = (wakeBus_5_prd == 7'd51);
    wire wakeBus_5_prd_is_p52 = (wakeBus_5_prd == 7'd52);
    wire wakeBus_5_prd_is_p53 = (wakeBus_5_prd == 7'd53);
    wire wakeBus_5_prd_is_p54 = (wakeBus_5_prd == 7'd54);
    wire wakeBus_5_prd_is_p55 = (wakeBus_5_prd == 7'd55);
    wire wakeBus_5_prd_is_p56 = (wakeBus_5_prd == 7'd56);
    wire wakeBus_5_prd_is_p57 = (wakeBus_5_prd == 7'd57);
    wire wakeBus_5_prd_is_p58 = (wakeBus_5_prd == 7'd58);
    wire wakeBus_5_prd_is_p59 = (wakeBus_5_prd == 7'd59);
    wire wakeBus_5_prd_is_p60 = (wakeBus_5_prd == 7'd60);
    wire wakeBus_5_prd_is_p61 = (wakeBus_5_prd == 7'd61);
    wire wakeBus_5_prd_is_p62 = (wakeBus_5_prd == 7'd62);
    wire wakeBus_5_prd_is_p63 = (wakeBus_5_prd == 7'd63);
    wire wakeBus_5_prd_is_p64 = (wakeBus_5_prd == 7'd64);
    wire wakeBus_5_prd_is_p65 = (wakeBus_5_prd == 7'd65);
    wire wakeBus_5_prd_is_p66 = (wakeBus_5_prd == 7'd66);
    wire wakeBus_5_prd_is_p67 = (wakeBus_5_prd == 7'd67);   

    // 记得修改这里
    // board ready next assignments
    wire board_1_ready_next = (wakeBus_0_prd_is_p1|                                                         
                                wakeBus_1_prd_is_p1|
                                wakeBus_2_prd_is_p1|
                                wakeBus_3_prd_is_p1|
                                wakeBus_4_prd_is_p1|
                                wakeBus_5_prd_is_p1)|
                            (~(info_2_prd == 7'd1 & info_2_prd_valid | info_1_prd == 7'd1 & info_1_prd_valid | info_0_prd == 7'd1 & info_0_prd_valid) & board_1_ready);  //condition 3: issue

    wire board_2_ready_next = (wakeBus_0_prd_is_p2|
                               wakeBus_1_prd_is_p2|
                               wakeBus_2_prd_is_p2|
                               wakeBus_3_prd_is_p2|
                               wakeBus_4_prd_is_p2|
                               wakeBus_5_prd_is_p2)|
                               (~(info_2_prd == 7'd2 & info_2_prd_valid | info_1_prd == 7'd2 & info_1_prd_valid | info_0_prd == 7'd2 & info_0_prd_valid) & board_2_ready);

    wire board_3_ready_next = (wakeBus_0_prd_is_p3|
                               wakeBus_1_prd_is_p3|
                               wakeBus_2_prd_is_p3|
                               wakeBus_3_prd_is_p3|
                               wakeBus_4_prd_is_p3|
                               wakeBus_5_prd_is_p3)|
                               (~(info_2_prd == 7'd3 & info_2_prd_valid | info_1_prd == 7'd3 & info_1_prd_valid | info_0_prd == 7'd3 & info_0_prd_valid) & board_3_ready);

    wire board_4_ready_next = (wakeBus_0_prd_is_p4|
                               wakeBus_1_prd_is_p4|
                               wakeBus_2_prd_is_p4|
                               wakeBus_3_prd_is_p4|
                               wakeBus_4_prd_is_p4|
                               wakeBus_5_prd_is_p4)|
                               (~(info_2_prd == 7'd4 & info_2_prd_valid | info_1_prd == 7'd4 & info_1_prd_valid | info_0_prd == 7'd4 & info_0_prd_valid) & board_4_ready);


    wire board_5_ready_next =(wakeBus_0_prd_is_p5|
                            wakeBus_1_prd_is_p5|
                            wakeBus_2_prd_is_p5|
                            wakeBus_3_prd_is_p5|
                            wakeBus_4_prd_is_p5|
                            wakeBus_5_prd_is_p5)|
                            (~(info_2_prd == 7'd5 & info_2_prd_valid | info_1_prd == 7'd5 & info_1_prd_valid | info_0_prd == 7'd5 & info_0_prd_valid) & board_5_ready);

    wire board_6_ready_next = (wakeBus_0_prd_is_p6|
                            wakeBus_1_prd_is_p6|
                            wakeBus_2_prd_is_p6|    
                            wakeBus_3_prd_is_p6|
                            wakeBus_4_prd_is_p6|
                            wakeBus_5_prd_is_p6)|
                            (~(info_2_prd == 7'd6 & info_2_prd_valid | info_1_prd == 7'd6 & info_1_prd_valid | info_0_prd == 7'd6 & info_0_prd_valid) & board_6_ready);

    wire board_7_ready_next =  (wakeBus_0_prd_is_p7|
                            wakeBus_1_prd_is_p7|
                            wakeBus_2_prd_is_p7|
                            wakeBus_3_prd_is_p7|
                            wakeBus_4_prd_is_p7|
                            wakeBus_5_prd_is_p7)|
                            (~(info_2_prd == 7'd7 & info_2_prd_valid | info_1_prd == 7'd7 & info_1_prd_valid | info_0_prd == 7'd7 & info_0_prd_valid) & board_7_ready);

    wire board_8_ready_next = (wakeBus_0_prd_is_p8|
                            wakeBus_1_prd_is_p8|
                            wakeBus_2_prd_is_p8|
                            wakeBus_3_prd_is_p8|
                            wakeBus_4_prd_is_p8|
                            wakeBus_5_prd_is_p8)|
                            (~(info_2_prd == 7'd8 & info_2_prd_valid | info_1_prd == 7'd8 & info_1_prd_valid | info_0_prd == 7'd8 & info_0_prd_valid) & board_8_ready);

    wire board_9_ready_next = (wakeBus_0_prd_is_p9|
                            wakeBus_1_prd_is_p9|
                            wakeBus_2_prd_is_p9|
                            wakeBus_3_prd_is_p9|
                            wakeBus_4_prd_is_p9|
                            wakeBus_5_prd_is_p9)|
                            (~(info_2_prd == 7'd9 & info_2_prd_valid | info_1_prd == 7'd9 & info_1_prd_valid | info_0_prd == 7'd9 & info_0_prd_valid) & board_9_ready);

    wire board_10_ready_next = (wakeBus_0_prd_is_p10|
                            wakeBus_1_prd_is_p10|
                            wakeBus_2_prd_is_p10|
                            wakeBus_3_prd_is_p10|
                            wakeBus_4_prd_is_p10|
                            wakeBus_5_prd_is_p10)|
                            (~(info_2_prd == 7'd10 & info_2_prd_valid | info_1_prd == 7'd10 & info_1_prd_valid | info_0_prd == 7'd10 & info_0_prd_valid) & board_10_ready);

    wire board_11_ready_next =  (wakeBus_0_prd_is_p11|
                            wakeBus_1_prd_is_p11|
                            wakeBus_2_prd_is_p11|
                            wakeBus_3_prd_is_p11|
                            wakeBus_4_prd_is_p11|
                            wakeBus_5_prd_is_p11)|
                            (~(info_2_prd == 7'd11 & info_2_prd_valid | info_1_prd == 7'd11 & info_1_prd_valid | info_0_prd == 7'd11 & info_0_prd_valid) & board_11_ready);

    wire board_12_ready_next = (wakeBus_0_prd_is_p12|
                            wakeBus_1_prd_is_p12|
                            wakeBus_2_prd_is_p12|
                            wakeBus_3_prd_is_p12|
                            wakeBus_4_prd_is_p12|
                            wakeBus_5_prd_is_p12)|
                            (~(info_2_prd == 7'd12 & info_2_prd_valid | info_1_prd == 7'd12 & info_1_prd_valid | info_0_prd == 7'd12 & info_0_prd_valid) & board_12_ready);

    wire board_13_ready_next = (wakeBus_0_prd_is_p13|
                            wakeBus_1_prd_is_p13|
                            wakeBus_2_prd_is_p13|
                            wakeBus_3_prd_is_p13|
                            wakeBus_4_prd_is_p13|
                            wakeBus_5_prd_is_p13)|
                            (~(info_2_prd == 7'd13 & info_2_prd_valid | info_1_prd == 7'd13 & info_1_prd_valid | info_0_prd == 7'd13 & info_0_prd_valid) & board_13_ready);

    wire board_14_ready_next = (wakeBus_0_prd_is_p14|
                            wakeBus_1_prd_is_p14|
                            wakeBus_2_prd_is_p14|
                            wakeBus_3_prd_is_p14|
                            wakeBus_4_prd_is_p14|
                            wakeBus_5_prd_is_p14)|
                            (~(info_2_prd == 7'd14 & info_2_prd_valid | info_1_prd == 7'd14 & info_1_prd_valid | info_0_prd == 7'd14 & info_0_prd_valid) & board_14_ready);

    wire board_15_ready_next = (wakeBus_0_prd_is_p15|
                            wakeBus_1_prd_is_p15|
                            wakeBus_2_prd_is_p15|
                            wakeBus_3_prd_is_p15|
                            wakeBus_4_prd_is_p15|
                            wakeBus_5_prd_is_p15)|
                            (~(info_2_prd == 7'd15 & info_2_prd_valid | info_1_prd == 7'd15 & info_1_prd_valid | info_0_prd == 7'd15 & info_0_prd_valid) & board_15_ready);

    wire board_16_ready_next = (wakeBus_0_prd_is_p16|
                            wakeBus_1_prd_is_p16|
                            wakeBus_2_prd_is_p16|
                            wakeBus_3_prd_is_p16|
                            wakeBus_4_prd_is_p16|
                            wakeBus_5_prd_is_p16)|
                            (~(info_2_prd == 7'd16 & info_2_prd_valid | info_1_prd == 7'd16 & info_1_prd_valid | info_0_prd == 7'd16 & info_0_prd_valid) & board_16_ready);

    wire board_17_ready_next = (wakeBus_0_prd_is_p17|
                            wakeBus_1_prd_is_p17|
                            wakeBus_2_prd_is_p17|
                            wakeBus_3_prd_is_p17|
                            wakeBus_4_prd_is_p17|
                            wakeBus_5_prd_is_p17)|
                            (~(info_2_prd == 7'd17 & info_2_prd_valid | info_1_prd == 7'd17 & info_1_prd_valid | info_0_prd == 7'd17 & info_0_prd_valid) & board_17_ready);

    wire board_18_ready_next = (wakeBus_0_prd_is_p18|
                            wakeBus_1_prd_is_p18|
                            wakeBus_2_prd_is_p18|
                            wakeBus_3_prd_is_p18|
                            wakeBus_4_prd_is_p18|
                            wakeBus_5_prd_is_p18)|
                            (~(info_2_prd == 7'd18 & info_2_prd_valid | info_1_prd == 7'd18 & info_1_prd_valid | info_0_prd == 7'd18 & info_0_prd_valid) & board_18_ready);

    wire board_19_ready_next = (wakeBus_0_prd_is_p19|  
                            wakeBus_1_prd_is_p19|
                            wakeBus_2_prd_is_p19|
                            wakeBus_3_prd_is_p19|
                            wakeBus_4_prd_is_p19|
                            wakeBus_5_prd_is_p19)|
                            (~(info_2_prd == 7'd19 & info_2_prd_valid | info_1_prd == 7'd19 & info_1_prd_valid | info_0_prd == 7'd19 & info_0_prd_valid) & board_19_ready);

    wire board_20_ready_next = (wakeBus_0_prd_is_p20|
                            wakeBus_1_prd_is_p20|
                            wakeBus_2_prd_is_p20|
                            wakeBus_3_prd_is_p20|
                            wakeBus_4_prd_is_p20|
                            wakeBus_5_prd_is_p20)|
                            (~(info_2_prd == 7'd20 & info_2_prd_valid | info_1_prd == 7'd20 & info_1_prd_valid | info_0_prd == 7'd20 & info_0_prd_valid) & board_20_ready);
    wire board_21_ready_next = (wakeBus_0_prd_is_p21|
                            wakeBus_1_prd_is_p21|
                            wakeBus_2_prd_is_p21|
                            wakeBus_3_prd_is_p21|
                            wakeBus_4_prd_is_p21|
                            wakeBus_5_prd_is_p21)|
                            (~(info_2_prd == 7'd21 & info_2_prd_valid | info_1_prd == 7'd21 & info_1_prd_valid | info_0_prd == 7'd21 & info_0_prd_valid) & board_21_ready);

    wire board_22_ready_next = (wakeBus_0_prd_is_p22|
                            wakeBus_1_prd_is_p22|
                            wakeBus_2_prd_is_p22|
                            wakeBus_3_prd_is_p22|
                            wakeBus_4_prd_is_p22|
                            wakeBus_5_prd_is_p22)|
                            (~(info_2_prd == 7'd22 & info_2_prd_valid | info_1_prd == 7'd22 & info_1_prd_valid | info_0_prd == 7'd22 & info_0_prd_valid) & board_22_ready);
    wire board_23_ready_next = (wakeBus_0_prd_is_p23|
                            wakeBus_1_prd_is_p23|
                            wakeBus_2_prd_is_p23|
                            wakeBus_3_prd_is_p23|
                            wakeBus_4_prd_is_p23|
                            wakeBus_5_prd_is_p23)|
                            (~(info_2_prd == 7'd23 & info_2_prd_valid | info_1_prd == 7'd23 & info_1_prd_valid | info_0_prd == 7'd23 & info_0_prd_valid) & board_23_ready);

    wire board_24_ready_next = (wakeBus_0_prd_is_p24|
                            wakeBus_1_prd_is_p24|
                            wakeBus_2_prd_is_p24|
                            wakeBus_3_prd_is_p24|
                            wakeBus_4_prd_is_p24|
                            wakeBus_5_prd_is_p24)|
                            (~(info_2_prd == 7'd24 & info_2_prd_valid | info_1_prd == 7'd24 & info_1_prd_valid | info_0_prd == 7'd24 & info_0_prd_valid) & board_24_ready);

    wire board_25_ready_next =  (wakeBus_0_prd_is_p25|
                            wakeBus_1_prd_is_p25|
                            wakeBus_2_prd_is_p25|
                            wakeBus_3_prd_is_p25|
                            wakeBus_4_prd_is_p25|
                            wakeBus_5_prd_is_p25)|
                            (~(info_2_prd == 7'd25 & info_2_prd_valid | info_1_prd == 7'd25 & info_1_prd_valid | info_0_prd == 7'd25 & info_0_prd_valid) & board_25_ready);

    wire board_26_ready_next = (wakeBus_0_prd_is_p26|
                            wakeBus_1_prd_is_p26|
                            wakeBus_2_prd_is_p26|
                            wakeBus_3_prd_is_p26|
                            wakeBus_4_prd_is_p26|
                            wakeBus_5_prd_is_p26)|
                            (~(info_2_prd == 7'd26 & info_2_prd_valid | info_1_prd == 7'd26 & info_1_prd_valid | info_0_prd == 7'd26 & info_0_prd_valid) & board_26_ready);

    wire board_27_ready_next = (wakeBus_0_prd_is_p27|
                            wakeBus_1_prd_is_p27|
                            wakeBus_2_prd_is_p27|
                            wakeBus_3_prd_is_p27|
                            wakeBus_4_prd_is_p27|
                            wakeBus_5_prd_is_p27)|
                            (~(info_2_prd == 7'd27 & info_2_prd_valid | info_1_prd == 7'd27 & info_1_prd_valid | info_0_prd == 7'd27 & info_0_prd_valid) & board_27_ready);

    wire board_28_ready_next = (wakeBus_0_prd_is_p28|
                            wakeBus_1_prd_is_p28|
                            wakeBus_2_prd_is_p28|
                            wakeBus_3_prd_is_p28|
                            wakeBus_4_prd_is_p28|
                            wakeBus_5_prd_is_p28)|
                            (~(info_2_prd == 7'd28 & info_2_prd_valid | info_1_prd == 7'd28 & info_1_prd_valid | info_0_prd == 7'd28 & info_0_prd_valid) & board_28_ready);

    wire board_29_ready_next = (wakeBus_0_prd_is_p29|
                            wakeBus_1_prd_is_p29|
                            wakeBus_2_prd_is_p29|
                            wakeBus_3_prd_is_p29|
                            wakeBus_4_prd_is_p29|
                            wakeBus_5_prd_is_p29)|
                            (~(info_2_prd == 7'd29 & info_2_prd_valid | info_1_prd == 7'd29 & info_1_prd_valid | info_0_prd == 7'd29 & info_0_prd_valid) & board_29_ready);

    wire board_30_ready_next =(wakeBus_0_prd_is_p30|
                            wakeBus_1_prd_is_p30|
                            wakeBus_2_prd_is_p30|
                            wakeBus_3_prd_is_p30|
                            wakeBus_4_prd_is_p30|
                            wakeBus_5_prd_is_p30)|
                            (~(info_2_prd == 7'd30 & info_2_prd_valid | info_1_prd == 7'd30 & info_1_prd_valid | info_0_prd == 7'd30 & info_0_prd_valid) & board_30_ready);

    wire board_31_ready_next = (wakeBus_0_prd_is_p31|
                            wakeBus_1_prd_is_p31|
                            wakeBus_2_prd_is_p31|
                            wakeBus_3_prd_is_p31|
                            wakeBus_4_prd_is_p31|
                            wakeBus_5_prd_is_p31)|
                            (~(info_2_prd == 7'd31 & info_2_prd_valid | info_1_prd == 7'd31 & info_1_prd_valid | info_0_prd == 7'd31 & info_0_prd_valid) & board_31_ready);
    wire board_32_ready_next =(wakeBus_0_prd_is_p32|
                            wakeBus_1_prd_is_p32|
                            wakeBus_2_prd_is_p32|
                            wakeBus_3_prd_is_p32|
                            wakeBus_4_prd_is_p32|
                            wakeBus_5_prd_is_p32)|
                            (~(info_2_prd == 7'd32 & info_2_prd_valid | info_1_prd == 7'd32 & info_1_prd_valid | info_0_prd == 7'd32 & info_0_prd_valid) & board_32_ready);
    wire board_33_ready_next = (wakeBus_0_prd_is_p33|
                            wakeBus_1_prd_is_p33|
                            wakeBus_2_prd_is_p33|
                            wakeBus_3_prd_is_p33|
                            wakeBus_4_prd_is_p33|
                            wakeBus_5_prd_is_p33)|
                            (~(info_2_prd == 7'd33 & info_2_prd_valid | info_1_prd == 7'd33 & info_1_prd_valid | info_0_prd == 7'd33 & info_0_prd_valid) & board_33_ready);
    wire board_34_ready_next = (wakeBus_0_prd_is_p34|
                            wakeBus_1_prd_is_p34|
                            wakeBus_2_prd_is_p34|
                            wakeBus_3_prd_is_p34|
                            wakeBus_4_prd_is_p34|
                            wakeBus_5_prd_is_p34)|
                            (~(info_2_prd == 7'd34 & info_2_prd_valid | info_1_prd == 7'd34 & info_1_prd_valid | info_0_prd == 7'd34 & info_0_prd_valid) & board_34_ready);
    wire board_35_ready_next = (wakeBus_0_prd_is_p35|
                            wakeBus_1_prd_is_p35|
                            wakeBus_2_prd_is_p35|
                            wakeBus_3_prd_is_p35|
                            wakeBus_4_prd_is_p35|
                            wakeBus_5_prd_is_p35)|
                            (~(info_2_prd == 7'd35 & info_2_prd_valid | info_1_prd == 7'd35 & info_1_prd_valid | info_0_prd == 7'd35 & info_0_prd_valid) & board_35_ready);

    wire board_36_ready_next =(wakeBus_0_prd_is_p36|
                            wakeBus_1_prd_is_p36|
                            wakeBus_2_prd_is_p36|
                            wakeBus_3_prd_is_p36|
                            wakeBus_4_prd_is_p36|
                            wakeBus_5_prd_is_p36)|
                            (~(info_2_prd == 7'd36 & info_2_prd_valid | info_1_prd == 7'd36 & info_1_prd_valid | info_0_prd == 7'd36 & info_0_prd_valid) & board_36_ready);

    wire board_37_ready_next = (wakeBus_0_prd_is_p37|
                            wakeBus_1_prd_is_p37|
                            wakeBus_2_prd_is_p37|
                            wakeBus_3_prd_is_p37|
                            wakeBus_4_prd_is_p37|
                            wakeBus_5_prd_is_p37)|
                            (~(info_2_prd == 7'd37 & info_2_prd_valid | info_1_prd == 7'd37 & info_1_prd_valid | info_0_prd == 7'd37 & info_0_prd_valid) & board_37_ready);

    wire board_38_ready_next = (wakeBus_0_prd_is_p38|
                            wakeBus_1_prd_is_p38|
                            wakeBus_2_prd_is_p38|
                            wakeBus_3_prd_is_p38|
                            wakeBus_4_prd_is_p38|
                            wakeBus_5_prd_is_p38)|
                            (~(info_2_prd == 7'd38 & info_2_prd_valid | info_1_prd == 7'd38 & info_1_prd_valid | info_0_prd == 7'd38 & info_0_prd_valid) & board_38_ready);

    wire board_39_ready_next =(wakeBus_0_prd_is_p39|
                            wakeBus_1_prd_is_p39|
                            wakeBus_2_prd_is_p39|
                            wakeBus_3_prd_is_p39|
                            wakeBus_4_prd_is_p39|
                            wakeBus_5_prd_is_p39)|
                            (~(info_2_prd == 7'd39 & info_2_prd_valid | info_1_prd == 7'd39 & info_1_prd_valid | info_0_prd == 7'd39 & info_0_prd_valid) & board_39_ready);

    wire board_40_ready_next = (wakeBus_0_prd_is_p40|
                            wakeBus_1_prd_is_p40|
                            wakeBus_2_prd_is_p40|
                            wakeBus_3_prd_is_p40|
                            wakeBus_4_prd_is_p40|
                            wakeBus_5_prd_is_p40)|
                            (~(info_2_prd == 7'd40 & info_2_prd_valid | info_1_prd == 7'd40 & info_1_prd_valid | info_0_prd == 7'd40 & info_0_prd_valid) & board_40_ready);

    wire board_41_ready_next =(wakeBus_0_prd_is_p41|
                            wakeBus_1_prd_is_p41|   
                            wakeBus_2_prd_is_p41|
                            wakeBus_3_prd_is_p41|
                            wakeBus_4_prd_is_p41|
                            wakeBus_5_prd_is_p41)|
                            (~(info_2_prd == 7'd41 & info_2_prd_valid | info_1_prd == 7'd41 & info_1_prd_valid | info_0_prd == 7'd41 & info_0_prd_valid) & board_41_ready);

    wire board_42_ready_next =  (wakeBus_0_prd_is_p42|
                            wakeBus_1_prd_is_p42|
                            wakeBus_2_prd_is_p42|
                            wakeBus_3_prd_is_p42|
                            wakeBus_4_prd_is_p42|
                            wakeBus_5_prd_is_p42)|
                            (~(info_2_prd == 7'd42 & info_2_prd_valid | info_1_prd == 7'd42 & info_1_prd_valid | info_0_prd == 7'd42 & info_0_prd_valid) & board_42_ready);

    wire board_43_ready_next = (wakeBus_0_prd_is_p43|
                            wakeBus_1_prd_is_p43|
                            wakeBus_2_prd_is_p43|
                            wakeBus_3_prd_is_p43|
                            wakeBus_4_prd_is_p43|
                            wakeBus_5_prd_is_p43)|
                            (~(info_2_prd == 7'd43 & info_2_prd_valid | info_1_prd == 7'd43 & info_1_prd_valid | info_0_prd == 7'd43 & info_0_prd_valid) & board_43_ready);
    wire board_44_ready_next =(wakeBus_0_prd_is_p44|
                            wakeBus_1_prd_is_p44|
                            wakeBus_2_prd_is_p44|
                            wakeBus_3_prd_is_p44|
                            wakeBus_4_prd_is_p44|
                            wakeBus_5_prd_is_p44)|
                            (~(info_2_prd == 7'd44 & info_2_prd_valid | info_1_prd == 7'd44 & info_1_prd_valid | info_0_prd == 7'd44 & info_0_prd_valid) & board_44_ready);
    wire board_45_ready_next = (wakeBus_0_prd_is_p45|
                            wakeBus_1_prd_is_p45|
                            wakeBus_2_prd_is_p45|   
                            wakeBus_3_prd_is_p45|
                            wakeBus_4_prd_is_p45|
                            wakeBus_5_prd_is_p45)|
                            (~(info_2_prd == 7'd45 & info_2_prd_valid | info_1_prd == 7'd45 & info_1_prd_valid | info_0_prd == 7'd45 & info_0_prd_valid) & board_45_ready);
    wire board_46_ready_next = (wakeBus_0_prd_is_p46|
                            wakeBus_1_prd_is_p46|
                            wakeBus_2_prd_is_p46|
                            wakeBus_3_prd_is_p46|
                            wakeBus_4_prd_is_p46|
                            wakeBus_5_prd_is_p46)|
                            (~(info_2_prd == 7'd46 & info_2_prd_valid | info_1_prd == 7'd46 & info_1_prd_valid | info_0_prd == 7'd46 & info_0_prd_valid) & board_46_ready);
    wire board_47_ready_next = (wakeBus_0_prd_is_p47|
                            wakeBus_1_prd_is_p47|
                            wakeBus_2_prd_is_p47|
                            wakeBus_3_prd_is_p47|
                            wakeBus_4_prd_is_p47|
                            wakeBus_5_prd_is_p47)|
                            (~(info_2_prd == 7'd47 & info_2_prd_valid | info_1_prd == 7'd47 & info_1_prd_valid | info_0_prd == 7'd47 & info_0_prd_valid) & board_47_ready);
    wire board_48_ready_next = (wakeBus_0_prd_is_p48|
                            wakeBus_1_prd_is_p48|
                            wakeBus_2_prd_is_p48|
                            wakeBus_3_prd_is_p48|
                            wakeBus_4_prd_is_p48|
                            wakeBus_5_prd_is_p48)|
                            (~(info_2_prd == 7'd48 & info_2_prd_valid | info_1_prd == 7'd48 & info_1_prd_valid | info_0_prd == 7'd48 & info_0_prd_valid) & board_48_ready);

    wire board_49_ready_next = (wakeBus_0_prd_is_p49|
                            wakeBus_1_prd_is_p49|
                            wakeBus_2_prd_is_p49|
                            wakeBus_3_prd_is_p49|
                            wakeBus_4_prd_is_p49|
                            wakeBus_5_prd_is_p49)|
                            (~(info_2_prd == 7'd49 & info_2_prd_valid | info_1_prd == 7'd49 & info_1_prd_valid | info_0_prd == 7'd49 & info_0_prd_valid) & board_49_ready);

    wire board_50_ready_next = (wakeBus_0_prd_is_p50|
                            wakeBus_1_prd_is_p50|
                            wakeBus_2_prd_is_p50|
                            wakeBus_3_prd_is_p50|
                            wakeBus_4_prd_is_p50|
                            wakeBus_5_prd_is_p50)|
                            (~(info_2_prd == 7'd50 & info_2_prd_valid | info_1_prd == 7'd50 & info_1_prd_valid | info_0_prd == 7'd50 & info_0_prd_valid) & board_50_ready);

    wire board_51_ready_next =  (wakeBus_0_prd_is_p51|
                            wakeBus_1_prd_is_p51|
                            wakeBus_2_prd_is_p51|
                            wakeBus_3_prd_is_p51|
                            wakeBus_4_prd_is_p51|
                            wakeBus_5_prd_is_p51)|
                            (~(info_2_prd == 7'd51 & info_2_prd_valid | info_1_prd == 7'd51 & info_1_prd_valid | info_0_prd == 7'd51 & info_0_prd_valid) & board_51_ready);

    wire board_52_ready_next = (wakeBus_0_prd_is_p52|
                            wakeBus_1_prd_is_p52|
                            wakeBus_2_prd_is_p52|
                            wakeBus_3_prd_is_p52|
                            wakeBus_4_prd_is_p52|
                            wakeBus_5_prd_is_p52)|
                            (~(info_2_prd == 7'd52 & info_2_prd_valid | info_1_prd == 7'd52 & info_1_prd_valid | info_0_prd == 7'd52 & info_0_prd_valid) & board_52_ready);
    wire board_53_ready_next = (wakeBus_0_prd_is_p53|
                            wakeBus_1_prd_is_p53|
                            wakeBus_2_prd_is_p53|
                            wakeBus_3_prd_is_p53|
                            wakeBus_4_prd_is_p53|
                            wakeBus_5_prd_is_p53)|
                            (~(info_2_prd == 7'd53 & info_2_prd_valid | info_1_prd == 7'd53 & info_1_prd_valid | info_0_prd == 7'd53 & info_0_prd_valid) & board_53_ready);
    wire board_54_ready_next =(wakeBus_0_prd_is_p54|
                            wakeBus_1_prd_is_p54|
                            wakeBus_2_prd_is_p54|
                            wakeBus_3_prd_is_p54|
                            wakeBus_4_prd_is_p54|
                            wakeBus_5_prd_is_p54)|
                            (~(info_2_prd == 7'd54 & info_2_prd_valid | info_1_prd == 7'd54 & info_1_prd_valid | info_0_prd == 7'd54 & info_0_prd_valid) & board_54_ready);
    wire board_55_ready_next = (wakeBus_0_prd_is_p55|
                            wakeBus_1_prd_is_p55|
                            wakeBus_2_prd_is_p55|
                            wakeBus_3_prd_is_p55|
                            wakeBus_4_prd_is_p55|
                            wakeBus_5_prd_is_p55)|
                            (~(info_2_prd == 7'd55 & info_2_prd_valid | info_1_prd == 7'd55 & info_1_prd_valid | info_0_prd == 7'd55 & info_0_prd_valid) & board_55_ready);
    wire board_56_ready_next = (wakeBus_0_prd_is_p56|
                            wakeBus_1_prd_is_p56|
                            wakeBus_2_prd_is_p56|
                            wakeBus_3_prd_is_p56|
                            wakeBus_4_prd_is_p56|
                            wakeBus_5_prd_is_p56)|
                            (~(info_2_prd == 7'd56 & info_2_prd_valid | info_1_prd == 7'd56 & info_1_prd_valid | info_0_prd == 7'd56 & info_0_prd_valid) & board_56_ready);
    wire board_57_ready_next = (wakeBus_0_prd_is_p57|
                            wakeBus_1_prd_is_p57|
                            wakeBus_2_prd_is_p57|
                            wakeBus_3_prd_is_p57|
                            wakeBus_4_prd_is_p57|
                            wakeBus_5_prd_is_p57)|
                            (~(info_2_prd == 7'd57 & info_2_prd_valid | info_1_prd == 7'd57 & info_1_prd_valid | info_0_prd == 7'd57 & info_0_prd_valid) & board_57_ready);
    wire board_58_ready_next = (wakeBus_0_prd_is_p58|
                            wakeBus_1_prd_is_p58|
                            wakeBus_2_prd_is_p58|
                            wakeBus_3_prd_is_p58|
                            wakeBus_4_prd_is_p58|
                            wakeBus_5_prd_is_p58)|
                            (~(info_2_prd == 7'd58 & info_2_prd_valid | info_1_prd == 7'd58 & info_1_prd_valid | info_0_prd == 7'd58 & info_0_prd_valid) & board_58_ready);
    wire board_59_ready_next =(wakeBus_0_prd_is_p59|
                            wakeBus_1_prd_is_p59|
                            wakeBus_2_prd_is_p59|
                            wakeBus_3_prd_is_p59|
                            wakeBus_4_prd_is_p59|
                            wakeBus_5_prd_is_p59)|
                            (~(info_2_prd == 7'd59 & info_2_prd_valid | info_1_prd == 7'd59 & info_1_prd_valid | info_0_prd == 7'd59 & info_0_prd_valid) & board_59_ready);
    wire board_60_ready_next =  (wakeBus_0_prd_is_p60|
                            wakeBus_1_prd_is_p60|
                            wakeBus_2_prd_is_p60|
                            wakeBus_3_prd_is_p60|
                            wakeBus_4_prd_is_p60|
                            wakeBus_5_prd_is_p60)|
                            (~(info_2_prd == 7'd60 & info_2_prd_valid | info_1_prd == 7'd60 & info_1_prd_valid | info_0_prd == 7'd60 & info_0_prd_valid) & board_60_ready);
    wire board_61_ready_next = (wakeBus_0_prd_is_p61|
                            wakeBus_1_prd_is_p61|
                            wakeBus_2_prd_is_p61|
                            wakeBus_3_prd_is_p61|
                            wakeBus_4_prd_is_p61|
                            wakeBus_5_prd_is_p61)|
                            (~(info_2_prd == 7'd61 & info_2_prd_valid | info_1_prd == 7'd61 & info_1_prd_valid | info_0_prd == 7'd61 & info_0_prd_valid) & board_61_ready);
    wire board_62_ready_next = (wakeBus_0_prd_is_p62|
                            wakeBus_1_prd_is_p62|
                            wakeBus_2_prd_is_p62|
                            wakeBus_3_prd_is_p62|
                            wakeBus_4_prd_is_p62|
                            wakeBus_5_prd_is_p62)|
                            (~(info_2_prd == 7'd62 & info_2_prd_valid | info_1_prd == 7'd62 & info_1_prd_valid | info_0_prd == 7'd62 & info_0_prd_valid) & board_62_ready);
    wire board_63_ready_next =  (wakeBus_0_prd_is_p63|
                            wakeBus_1_prd_is_p63|       
                            wakeBus_2_prd_is_p63|
                            wakeBus_3_prd_is_p63|
                            wakeBus_4_prd_is_p63|
                            wakeBus_5_prd_is_p63)| 
                            (~(info_2_prd == 7'd63 & info_2_prd_valid | info_1_prd == 7'd63 & info_1_prd_valid | info_0_prd == 7'd63 & info_0_prd_valid) & board_63_ready);
    wire board_64_ready_next = (wakeBus_0_prd_is_p64|
                            wakeBus_1_prd_is_p64|
                            wakeBus_2_prd_is_p64|
                            wakeBus_3_prd_is_p64|
                            wakeBus_4_prd_is_p64|
                            wakeBus_5_prd_is_p64)|
                            (~(info_2_prd == 7'd64 & info_2_prd_valid | info_1_prd == 7'd64 & info_1_prd_valid | info_0_prd == 7'd64 & info_0_prd_valid) & board_64_ready);
    wire board_65_ready_next = (wakeBus_0_prd_is_p65|
                            wakeBus_1_prd_is_p65|
                            wakeBus_2_prd_is_p65|
                            wakeBus_3_prd_is_p65|
                            wakeBus_4_prd_is_p65|
                            wakeBus_5_prd_is_p65)|
                            (~(info_2_prd == 7'd65 & info_2_prd_valid | info_1_prd == 7'd65 & info_1_prd_valid | info_0_prd == 7'd65 & info_0_prd_valid) & board_65_ready);
    wire board_66_ready_next = (wakeBus_0_prd_is_p66|
                            wakeBus_1_prd_is_p66|
                            wakeBus_2_prd_is_p66|
                            wakeBus_3_prd_is_p66|
                            wakeBus_4_prd_is_p66|
                            wakeBus_5_prd_is_p66)|
                            (~(info_2_prd == 7'd66 & info_2_prd_valid | info_1_prd == 7'd66 & info_1_prd_valid | info_0_prd == 7'd66 & info_0_prd_valid) & board_66_ready);
    wire board_67_ready_next =  (wakeBus_0_prd_is_p67|
                            wakeBus_1_prd_is_p67|
                            wakeBus_2_prd_is_p67|
                            wakeBus_3_prd_is_p67|
                            wakeBus_4_prd_is_p67|
                            wakeBus_5_prd_is_p67)|
                            (~(info_2_prd == 7'd67 & info_2_prd_valid | info_1_prd == 7'd67 & info_1_prd_valid | info_0_prd == 7'd67 & info_0_prd_valid) & board_67_ready);
    

    // Update the ready signals for each board
    always @(posedge clk ) begin
        if(rst)begin
            board_1_ready <= 1'b1;
            board_1_lpv <= 3'h0;
            board_2_ready <= 1'b1;
            board_2_lpv <= 3'h0;
            board_3_ready <= 1'b1;
            board_3_lpv <= 3'h0;
            board_4_ready <= 1'b1;
            board_4_lpv <= 3'h0;
            board_5_ready <= 1'b1;
            board_5_lpv <= 3'h0;
            board_6_ready <= 1'b1;
            board_6_lpv <= 3'h0;
            board_7_ready <= 1'b1;
            board_7_lpv <= 3'h0;    
            board_8_ready <= 1'b1;
            board_8_lpv <= 3'h0;
            board_9_ready <= 1'b1;
            board_9_lpv <= 3'h0;
            board_10_ready <= 1'b1;
            board_10_lpv <= 3'h0;
            board_11_ready <= 1'b1;
            board_11_lpv <= 3'h0;
            board_12_ready <= 1'b1;
            board_12_lpv <= 3'h0;
            board_13_ready <= 1'b1;
            board_13_lpv <= 3'h0;
            board_14_ready <= 1'b1;
            board_14_lpv <= 3'h0;
            board_15_ready <= 1'b1;
            board_15_lpv <= 3'h0;
            board_16_ready <= 1'b1;
            board_16_lpv <= 3'h0;
            board_17_ready <= 1'b1;
            board_17_lpv <= 3'h0;
            board_18_ready <= 1'b1;
            board_18_lpv <= 3'h0;
            board_19_ready <= 1'b1;
            board_19_lpv <= 3'h0;
            board_20_ready <= 1'b1;
            board_20_lpv <= 3'h0;
            board_21_ready <= 1'b1;
            board_21_lpv <= 3'h0;
            board_22_ready <= 1'b1;
            board_22_lpv <= 3'h0;
            board_23_ready <= 1'b1;
            board_23_lpv <= 3'h0;
            board_24_ready <= 1'b1;
            board_24_lpv <= 3'h0;
            board_25_ready <= 1'b1;
            board_25_lpv <= 3'h0;
            board_26_ready <= 1'b1;
            board_26_lpv <= 3'h0;
            board_27_ready <= 1'b1;
            board_27_lpv <= 3'h0;
            board_28_ready <= 1'b1;
            board_28_lpv <= 3'h0;
            board_29_ready <= 1'b1;
            board_29_lpv <= 3'h0;
            board_30_ready <= 1'b1;
            board_30_lpv <= 3'h0;
            board_31_ready <= 1'b1;
            board_31_lpv <= 3'h0;
            board_32_ready <= 1'b1;
            board_32_lpv <= 3'h0;
            board_33_ready <= 1'b1;
            board_33_lpv <= 3'h0;
            board_34_ready <= 1'b1;
            board_34_lpv <= 3'h0;
            board_35_ready <= 1'b1;
            board_35_lpv <= 3'h0;
            board_36_ready <= 1'b1;
            board_36_lpv <= 3'h0;
            board_37_ready <= 1'b1;
            board_37_lpv <= 3'h0;
            board_38_ready <= 1'b1;
            board_38_lpv <= 3'h0;
            board_39_ready <= 1'b1;
            board_39_lpv <= 3'h0;
            board_40_ready <= 1'b1;
            board_40_lpv <= 3'h0;
            board_41_ready <= 1'b1;
            board_41_lpv <= 3'h0;
            board_42_ready <= 1'b1;
            board_42_lpv <= 3'h0;
            board_43_ready <= 1'b1;
            board_43_lpv <= 3'h0;
            board_44_ready <= 1'b1;
            board_44_lpv <= 3'h0;
            board_45_ready <= 1'b1;
            board_45_lpv <= 3'h0;
            board_46_ready <= 1'b1;
            board_46_lpv <= 3'h0;
            board_47_ready <= 1'b1;
            board_47_lpv <= 3'h0;
            board_48_ready <= 1'b1;
            board_48_lpv <= 3'h0;
            board_49_ready <= 1'b1;
            board_49_lpv <= 3'h0;
            board_50_ready <= 1'b1;
            board_50_lpv <= 3'h0;
            board_51_ready <= 1'b1;
            board_51_lpv <= 3'h0;
            board_52_ready <= 1'b1;
            board_52_lpv <= 3'h0;
            board_53_ready <= 1'b1;
            board_53_lpv <= 3'h0;
            board_54_ready <= 1'b1;
            board_54_lpv <= 3'h0;
            board_55_ready <= 1'b1;
            board_55_lpv <= 3'h0;
            board_56_ready <= 1'b1;
            board_56_lpv <= 3'h0;
            board_57_ready <= 1'b1;
            board_57_lpv <= 3'h0;
            board_58_ready <= 1'b1;
            board_58_lpv <= 3'h0;
            board_59_ready <= 1'b1;
            board_59_lpv <= 3'h0;
            board_60_ready <= 1'b1;
            board_60_lpv <= 3'h0;
            board_61_ready <= 1'b1;
            board_61_lpv <= 3'h0;
            board_62_ready <= 1'b1;
            board_62_lpv <= 3'h0;
            board_63_ready <= 1'b1;
            board_63_lpv <= 3'h0;
            board_64_ready <= 1'b1;
            board_64_lpv <= 3'h0;
            board_65_ready <= 1'b1;
            board_65_lpv <= 3'h0;
            board_66_ready <= 1'b1;
            board_66_lpv <= 3'h0;
            board_67_ready <= 1'b1;
            board_67_lpv <= 3'h0;
        end
        else begin
            board_1_ready <= flush | board_1_ready_next;
            if(flush) begin
                board_1_lpv <= 3'h0;
                board_2_lpv <= 3'h0;
                board_3_lpv <= 3'h0;
                board_4_lpv <= 3'h0;
                board_5_lpv <= 3'h0;
                board_6_lpv <= 3'h0;
                board_7_lpv <= 3'h0;
                board_8_lpv <= 3'h0;
                board_9_lpv <= 3'h0;
                board_10_lpv <= 3'h0;
                board_11_lpv <= 3'h0;
                board_12_lpv <= 3'h0;
                board_13_lpv <= 3'h0;
                board_14_lpv <= 3'h0;
                board_15_lpv <= 3'h0;
                board_16_lpv <= 3'h0;
                board_17_lpv <= 3'h0;   
                board_18_lpv <= 3'h0;
                board_19_lpv <= 3'h0;
                board_20_lpv <= 3'h0;
                board_21_lpv <= 3'h0;
                board_22_lpv <= 3'h0;
                board_23_lpv <= 3'h0;
                board_24_lpv <= 3'h0;
                board_25_lpv <= 3'h0;
                board_26_lpv <= 3'h0;   
                board_27_lpv <= 3'h0;
                board_28_lpv <= 3'h0;
                board_29_lpv <= 3'h0;
                board_30_lpv <= 3'h0;
                board_31_lpv <= 3'h0;
                board_32_lpv <= 3'h0;
                board_33_lpv <= 3'h0;
                board_34_lpv <= 3'h0;
                board_35_lpv <= 3'h0;
                board_36_lpv <= 3'h0;
                board_37_lpv <= 3'h0;
                board_38_lpv <= 3'h0;
                board_39_lpv <= 3'h0;
                board_40_lpv <= 3'h0;
                board_41_lpv <= 3'h0;
                board_42_lpv <= 3'h0;
                board_43_lpv <= 3'h0;
                board_44_lpv <= 3'h0;
                board_45_lpv <= 3'h0;
                board_46_lpv <= 3'h0;
                board_47_lpv <= 3'h0;
                board_48_lpv <= 3'h0;
                board_49_lpv <= 3'h0;
                board_50_lpv <= 3'h0;
                board_51_lpv <= 3'h0;
                board_52_lpv <= 3'h0;
                board_53_lpv <= 3'h0;
                board_54_lpv <= 3'h0;
                board_55_lpv <= 3'h0;
                board_56_lpv <= 3'h0;
                board_57_lpv <= 3'h0;
                board_58_lpv <= 3'h0;
                board_59_lpv <= 3'h0;
                board_60_lpv <= 3'h0;
                board_61_lpv <= 3'h0;
                board_62_lpv <= 3'h0;
                board_63_lpv <= 3'h0;
                board_64_lpv <= 3'h0;
                board_65_lpv <= 3'h0;
                board_66_lpv <= 3'h0;
                board_67_lpv <= 3'h0;
            end
            else begin
                if(|board_1_lpv)begin
                    board_1_lpv <= board_1_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p1)
                    board_1_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p1)
                    board_1_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p1)
                    board_1_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p1)
                    board_1_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p1)
                    board_1_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p1)
                    board_1_lpv <= wakeBus_0_lpv;

                if(|board_2_lpv)begin
                    board_2_lpv <= board_2_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p2)
                    board_2_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p2)
                    board_2_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p2)
                    board_2_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p2)
                    board_2_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p2)
                    board_2_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p2)
                    board_2_lpv <= wakeBus_0_lpv;

                if(|board_3_lpv)begin
                    board_3_lpv <= board_3_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p3)
                    board_3_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p3)
                    board_3_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p3)
                    board_3_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p3)
                    board_3_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p3)
                    board_3_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p3)
                    board_3_lpv <= wakeBus_0_lpv;
                if(|board_4_lpv)begin
                    board_4_lpv <= board_4_lpv_sll[2:0];
                end

                else if(wakeBus_5_prd_is_p4)
                    board_4_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p4)
                    board_4_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p4)
                    board_4_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p4)
                    board_4_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p4)
                    board_4_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p4)
                    board_4_lpv <= wakeBus_0_lpv;
                if(|board_5_lpv)begin
                    board_5_lpv <= board_5_lpv_sll[2:0];
                end

                else if(wakeBus_5_prd_is_p5)
                    board_5_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p5)
                    board_5_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p5)
                    board_5_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p5)
                    board_5_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p5)
                    board_5_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p5)
                    board_5_lpv <= wakeBus_0_lpv;
                if(|board_6_lpv)begin
                    board_6_lpv <= board_6_lpv_sll[2:0];
                end

                else if(wakeBus_5_prd_is_p6)
                    board_6_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p6)
                    board_6_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p6)
                    board_6_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p6)
                    board_6_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p6)
                    board_6_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p6)
                    board_6_lpv <= wakeBus_0_lpv;
                    
                if(|board_7_lpv)begin
                    board_7_lpv <= board_7_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p7)
                    board_7_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p7)
                    board_7_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p7)
                    board_7_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p7)
                    board_7_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p7)
                    board_7_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p7)
                    board_7_lpv <= wakeBus_0_lpv;
                if(|board_8_lpv)begin
                    board_8_lpv <= board_8_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p8)
                    board_8_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p8)
                    board_8_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p8)
                    board_8_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p8)
                    board_8_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p8)
                    board_8_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p8)
                    board_8_lpv <= wakeBus_0_lpv;
                if(|board_9_lpv)begin
                    board_9_lpv <= board_9_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p9)
                    board_9_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p9)
                    board_9_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p9)
                    board_9_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p9)
                    board_9_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p9)
                    board_9_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p9)
                    board_9_lpv <= wakeBus_0_lpv;
                if(|board_10_lpv)begin
                    board_10_lpv <= board_10_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p10)
                    board_10_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p10)
                    board_10_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p10)
                    board_10_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p10)
                    board_10_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p10)
                    board_10_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p10)
                    board_10_lpv <= wakeBus_0_lpv;
                if(|board_11_lpv)begin
                    board_11_lpv <= board_11_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p11)
                    board_11_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p11)
                    board_11_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p11)
                    board_11_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p11)
                    board_11_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p11)
                    board_11_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p11)
                    board_11_lpv <= wakeBus_0_lpv;
                if(|board_12_lpv)begin
                    board_12_lpv <= board_12_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p12)
                    board_12_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p12)
                    board_12_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p12)
                    board_12_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p12)
                    board_12_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p12)
                    board_12_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p12)
                    board_12_lpv <= wakeBus_0_lpv;
                if(|board_13_lpv)begin
                    board_13_lpv <= board_13_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p13)
                    board_13_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p13)
                    board_13_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p13)
                    board_13_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p13)
                    board_13_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p13)
                    board_13_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p13)
                    board_13_lpv <= wakeBus_0_lpv;
                if(|board_14_lpv)begin
                    board_14_lpv <= board_14_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p14)
                    board_14_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p14)
                    board_14_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p14)
                    board_14_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p14)
                    board_14_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p14)
                    board_14_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p14)
                    board_14_lpv <= wakeBus_0_lpv;
                if(|board_15_lpv)begin
                    board_15_lpv <= board_15_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p15)
                    board_15_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p15)
                    board_15_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p15)
                    board_15_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p15)
                    board_15_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p15)
                    board_15_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p15)
                    board_15_lpv <= wakeBus_0_lpv;  
                if(|board_16_lpv)begin
                    board_16_lpv <= board_16_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p16)
                    board_16_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p16)
                    board_16_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p16)
                    board_16_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p16)
                    board_16_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p16)
                    board_16_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p16)
                    board_16_lpv <= wakeBus_0_lpv;
                if(|board_17_lpv)begin
                    board_17_lpv <= board_17_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p17)
                    board_17_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p17)
                    board_17_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p17)
                    board_17_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p17)
                    board_17_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p17)
                    board_17_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p17)
                    board_17_lpv <= wakeBus_0_lpv;
                if(|board_18_lpv)begin
                    board_18_lpv <= board_18_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p18)
                    board_18_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p18)
                    board_18_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p18)
                    board_18_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p18)
                    board_18_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p18)
                    board_18_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p18)
                    board_18_lpv <= wakeBus_0_lpv;
                if(|board_19_lpv)begin
                    board_19_lpv <= board_19_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p19)
                    board_19_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p19)
                    board_19_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p19)
                    board_19_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p19)
                    board_19_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p19)
                    board_19_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p19)
                    board_19_lpv <= wakeBus_0_lpv;
                if(|board_20_lpv)begin
                    board_20_lpv <= board_20_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p20)
                    board_20_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p20)
                    board_20_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p20)
                    board_20_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p20)
                    board_20_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p20)
                    board_20_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p20)
                    board_20_lpv <= wakeBus_0_lpv;
                if(|board_21_lpv)begin
                    board_21_lpv <= board_21_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p21)
                    board_21_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p21)
                    board_21_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p21)
                    board_21_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p21)
                    board_21_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p21)
                    board_21_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p21)
                    board_21_lpv <= wakeBus_0_lpv;
                if(|board_22_lpv)begin
                    board_22_lpv <= board_22_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p22)
                    board_22_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p22)
                    board_22_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p22)
                    board_22_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p22)
                    board_22_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p22)
                    board_22_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p22)
                    board_22_lpv <= wakeBus_0_lpv;
                if(|board_23_lpv)begin
                    board_23_lpv <= board_23_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p23)
                    board_23_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p23)
                    board_23_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p23)
                    board_23_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p23)
                    board_23_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p23)
                    board_23_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p23)
                    board_23_lpv <= wakeBus_0_lpv;
                if(|board_24_lpv)begin
                    board_24_lpv <= board_24_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p24)
                    board_24_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p24)
                    board_24_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p24)
                    board_24_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p24)
                    board_24_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p24)
                    board_24_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p24)
                    board_24_lpv <= wakeBus_0_lpv;
                if(|board_25_lpv)begin
                    board_25_lpv <= board_25_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p25)
                    board_25_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p25)
                    board_25_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p25)
                    board_25_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p25)
                    board_25_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p25)
                    board_25_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p25)
                    board_25_lpv <= wakeBus_0_lpv;
                if(|board_26_lpv)begin
                    board_26_lpv <= board_26_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p26)
                    board_26_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p26)
                    board_26_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p26)
                    board_26_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p26)
                    board_26_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p26)
                    board_26_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p26)
                    board_26_lpv <= wakeBus_0_lpv;
                if(|board_27_lpv)begin
                    board_27_lpv <= board_27_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p27)
                    board_27_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p27)
                    board_27_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p27)
                    board_27_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p27)
                    board_27_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p27)
                    board_27_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p27)
                    board_27_lpv <= wakeBus_0_lpv;
                if(|board_28_lpv)begin
                    board_28_lpv <= board_28_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p28)
                    board_28_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p28)
                    board_28_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p28)
                    board_28_lpv <= wakeBus_3_lpv; 
                else if(wakeBus_2_prd_is_p28)
                    board_28_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p28)
                    board_28_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p28)
                    board_28_lpv <= wakeBus_0_lpv;
                if(|board_29_lpv)begin
                    board_29_lpv <= board_29_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p29)
                    board_29_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p29)
                    board_29_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p29)
                    board_29_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p29)
                    board_29_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p29)
                    board_29_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p29)
                    board_29_lpv <= wakeBus_0_lpv;
                if(|board_30_lpv)begin
                    board_30_lpv <= board_30_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p30)
                    board_30_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p30)
                    board_30_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p30)
                    board_30_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p30)
                    board_30_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p30)
                    board_30_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p30)
                    board_30_lpv <= wakeBus_0_lpv;
                if(|board_31_lpv)begin
                    board_31_lpv <= board_31_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p31)
                    board_31_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p31)
                    board_31_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p31)
                    board_31_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p31)
                    board_31_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p31)
                    board_31_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p31)
                    board_31_lpv <= wakeBus_0_lpv;
                if(|board_32_lpv)begin
                    board_32_lpv <= board_32_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p32)
                    board_32_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p32)
                    board_32_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p32)
                    board_32_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p32)
                    board_32_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p32)
                    board_32_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p32)
                    board_32_lpv <= wakeBus_0_lpv;
                if(|board_33_lpv)begin
                    board_33_lpv <= board_33_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p33)
                    board_33_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p33)
                    board_33_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p33)
                    board_33_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p33)
                    board_33_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p33)
                    board_33_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p33)
                    board_33_lpv <= wakeBus_0_lpv;
                if(|board_34_lpv)begin
                    board_34_lpv <= board_34_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p34)
                    board_34_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p34)
                    board_34_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p34)
                    board_34_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p34)
                    board_34_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p34)
                    board_34_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p34)
                    board_34_lpv <= wakeBus_0_lpv;
                if(|board_35_lpv)begin
                    board_35_lpv <= board_35_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p35)
                    board_35_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p35)
                    board_35_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p35)
                    board_35_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p35)
                    board_35_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p35)
                    board_35_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p35)
                    board_35_lpv <= wakeBus_0_lpv;
                if(|board_36_lpv)begin
                    board_36_lpv <= board_36_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p36)
                    board_36_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p36)
                    board_36_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p36)
                    board_36_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p36)
                    board_36_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p36)
                    board_36_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p36)
                    board_36_lpv <= wakeBus_0_lpv;
                if(|board_37_lpv)begin
                    board_37_lpv <= board_37_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p37)
                    board_37_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p37)
                    board_37_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p37)
                    board_37_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p37)
                    board_37_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p37)
                    board_37_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p37)
                    board_37_lpv <= wakeBus_0_lpv;
                if(|board_38_lpv)begin
                    board_38_lpv <= board_38_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p38)
                    board_38_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p38)
                    board_38_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p38)
                    board_38_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p38)
                    board_38_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p38)
                    board_38_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p38)
                    board_38_lpv <= wakeBus_0_lpv;
                if(|board_39_lpv)begin
                    board_39_lpv <= board_39_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p39)
                    board_39_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p39)
                    board_39_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p39)
                    board_39_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p39)
                    board_39_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p39)
                    board_39_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p39)
                    board_39_lpv <= wakeBus_0_lpv;
                if(|board_40_lpv)begin
                        board_40_lpv <= board_40_lpv_sll[2:0];
                    end
                else if(wakeBus_5_prd_is_p40)
                        board_40_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p40)
                        board_40_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p40)
                        board_40_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p40)
                        board_40_lpv <= wakeBus_2_lpv;
                 else if(wakeBus_1_prd_is_p40)
                        board_40_lpv <= wakeBus_1_lpv;
                    else if(wakeBus_0_prd_is_p40)
                        board_40_lpv <= wakeBus_0_lpv;
                if (|board_41_lpv) begin
                    board_41_lpv <= board_41_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p41)
                    board_41_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p41)
                    board_41_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p41)
                    board_41_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p41)
                    board_41_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p41)
                    board_41_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p41)
                    board_41_lpv <= wakeBus_0_lpv;
                if (|board_42_lpv) begin
                    board_42_lpv <= board_42_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p42)
                    board_42_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p42)
                    board_42_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p42)
                    board_42_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p42)
                    board_42_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p42)
                    board_42_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p42)
                    board_42_lpv <= wakeBus_0_lpv;
                if (|board_43_lpv) begin
                    board_43_lpv <= board_43_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p43)
                    board_43_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p43)
                    board_43_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p43)
                    board_43_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p43)
                    board_43_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p43)
                    board_43_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p43)
                    board_43_lpv <= wakeBus_0_lpv;
                if (|board_44_lpv) begin
                    board_44_lpv <= board_44_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p44)
                    board_44_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p44)
                    board_44_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p44)
                    board_44_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p44)
                    board_44_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p44)
                    board_44_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p44)
                    board_44_lpv <= wakeBus_0_lpv;
                if (|board_45_lpv) begin
                    board_45_lpv <= board_45_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p45)
                    board_45_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p45)
                    board_45_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p45)
                    board_45_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p45)
                    board_45_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p45)
                    board_45_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p45)
                    board_45_lpv <= wakeBus_0_lpv;
                if (|board_46_lpv) begin
                    board_46_lpv <= board_46_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p46)
                    board_46_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p46)
                    board_46_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p46)
                    board_46_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p46)
                    board_46_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p46)
                    board_46_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p46)
                    board_46_lpv <= wakeBus_0_lpv;
                if (|board_47_lpv) begin
                    board_47_lpv <= board_47_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p47)
                    board_47_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p47)
                    board_47_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p47)
                    board_47_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p47)
                    board_47_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p47)
                    board_47_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p47)
                    board_47_lpv <= wakeBus_0_lpv;
                if (|board_48_lpv) begin
                    board_48_lpv <= board_48_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p48)
                    board_48_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p48)
                    board_48_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p48)
                    board_48_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p48)
                    board_48_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p48)
                    board_48_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p48)
                    board_48_lpv <= wakeBus_0_lpv;
                if (|board_49_lpv) begin
                    board_49_lpv <= board_49_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p49)
                    board_49_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p49)
                    board_49_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p49)
                    board_49_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p49)
                    board_49_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p49)
                    board_49_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p49)
                    board_49_lpv <= wakeBus_0_lpv;
                if (|board_50_lpv) begin
                    board_50_lpv <= board_50_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p50)
                    board_50_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p50)
                    board_50_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p50)
                    board_50_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p50)
                    board_50_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p50)
                    board_50_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p50)
                    board_50_lpv <= wakeBus_0_lpv;
                if (|board_51_lpv) begin
                    board_51_lpv <= board_51_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p51)
                    board_51_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p51)
                    board_51_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p51)
                    board_51_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p51)
                    board_51_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p51)
                    board_51_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p51)
                    board_51_lpv <= wakeBus_0_lpv;
                if(|board_52_lpv)begin
                    board_52_lpv <= board_52_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p52)
                    board_52_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p52)
                    board_52_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p52)
                    board_52_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p52)
                    board_52_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p52)
                    board_52_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p52)
                    board_52_lpv <= wakeBus_0_lpv;
                if(|board_53_lpv)begin
                    board_53_lpv <= board_53_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p53)
                    board_53_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p53)
                    board_53_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p53)
                    board_53_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p53)
                    board_53_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p53)
                    board_53_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p53)
                    board_53_lpv <= wakeBus_0_lpv;
                if(|board_54_lpv)begin
                    board_54_lpv <= board_54_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p54)
                    board_54_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p54)
                    board_54_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p54)
                    board_54_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p54)
                    board_54_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p54)
                    board_54_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p54)
                    board_54_lpv <= wakeBus_0_lpv;
                if(|board_55_lpv)begin
                    board_55_lpv <= board_55_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p55)
                    board_55_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p55)
                    board_55_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p55)
                    board_55_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p55)
                    board_55_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p55)
                    board_55_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p55)
                    board_55_lpv <= wakeBus_0_lpv;
                if(|board_56_lpv)begin
                    board_56_lpv <= board_56_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p56)
                    board_56_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p56)
                    board_56_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p56)
                    board_56_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p56)
                    board_56_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p56)
                    board_56_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p56)
                    board_56_lpv <= wakeBus_0_lpv;
                if(|board_57_lpv)begin
                    board_57_lpv <= board_57_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p57)
                    board_57_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p57)
                    board_57_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p57)
                    board_57_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p57)
                    board_57_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p57)
                    board_57_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p57)
                    board_57_lpv <= wakeBus_0_lpv;
                if(|board_58_lpv)begin
                    board_58_lpv <= board_58_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p58)
                    board_58_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p58)
                    board_58_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p58)
                    board_58_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p58)
                    board_58_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p58)
                    board_58_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p58)
                    board_58_lpv <= wakeBus_0_lpv;
                if(|board_59_lpv)begin
                    board_59_lpv <= board_59_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p59)
                    board_59_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p59)
                    board_59_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p59)
                    board_59_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p59)
                    board_59_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p59)
                    board_59_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p59)
                    board_59_lpv <= wakeBus_0_lpv;
                if(|board_60_lpv)begin
                    board_60_lpv <= board_60_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p60)
                    board_60_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p60)
                    board_60_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p60)
                    board_60_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p60)
                    board_60_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p60)
                    board_60_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p60)
                    board_60_lpv <= wakeBus_0_lpv;
                if(|board_61_lpv)begin
                    board_61_lpv <= board_61_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p61)
                    board_61_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p61)
                    board_61_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p61)
                    board_61_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p61)
                    board_61_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p61)
                    board_61_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p61)
                    board_61_lpv <= wakeBus_0_lpv;
                if(|board_62_lpv)begin
                    board_62_lpv <= board_62_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p62)
                    board_62_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p62)
                    board_62_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p62)
                    board_62_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p62)
                    board_62_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p62)
                    board_62_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p62)
                    board_62_lpv <= wakeBus_0_lpv;
                if(|board_63_lpv)begin
                    board_63_lpv <= board_63_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p63)
                    board_63_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p63)
                    board_63_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p63)
                    board_63_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p63)
                    board_63_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p63)
                    board_63_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p63)
                    board_63_lpv <= wakeBus_0_lpv;
                if(|board_64_lpv)begin
                    board_64_lpv <= board_64_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p64)
                    board_64_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p64)
                    board_64_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p64)
                    board_64_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p64)
                    board_64_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p64)
                    board_64_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p64)
                    board_64_lpv <= wakeBus_0_lpv;
                if(|board_65_lpv)begin
                    board_65_lpv <= board_65_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p65)
                    board_65_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p65)
                    board_65_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p65)
                    board_65_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p65)
                    board_65_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p65)
                    board_65_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p65)
                    board_65_lpv <= wakeBus_0_lpv;
                if(|board_66_lpv)begin
                    board_66_lpv <= board_66_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p66)
                    board_66_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p66)
                    board_66_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p66)
                    board_66_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p66)
                    board_66_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p66)
                    board_66_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p66)
                    board_66_lpv <= wakeBus_0_lpv;
                if(|board_67_lpv)begin
                    board_67_lpv <= board_67_lpv_sll[2:0];
                end
                else if(wakeBus_5_prd_is_p67)
                    board_67_lpv <= wakeBus_5_lpv;
                else if(wakeBus_4_prd_is_p67)
                    board_67_lpv <= wakeBus_4_lpv;
                else if(wakeBus_3_prd_is_p67)
                    board_67_lpv <= wakeBus_3_lpv;
                else if(wakeBus_2_prd_is_p67)
                    board_67_lpv <= wakeBus_2_lpv;
                else if(wakeBus_1_prd_is_p67)
                    board_67_lpv <= wakeBus_1_lpv;
                else if(wakeBus_0_prd_is_p67)
                    board_67_lpv <= wakeBus_0_lpv;
            end
            board_2_ready <= flush | board_2_ready_next;
            board_3_ready <= flush | board_3_ready_next;
            board_4_ready <= flush | board_4_ready_next;
            board_5_ready <= flush | board_5_ready_next;
            board_6_ready <= flush | board_6_ready_next;
            board_7_ready <= flush | board_7_ready_next;
            board_8_ready <= flush | board_8_ready_next;
            board_9_ready <= flush | board_9_ready_next;
            board_10_ready <= flush | board_10_ready_next;
            board_11_ready <= flush | board_11_ready_next;
            board_12_ready <= flush | board_12_ready_next;
            board_13_ready <= flush | board_13_ready_next;
            board_14_ready <= flush | board_14_ready_next;
            board_15_ready <= flush | board_15_ready_next;
            board_16_ready <= flush | board_16_ready_next;
            board_17_ready <= flush | board_17_ready_next;
            board_18_ready <= flush | board_18_ready_next;
            board_19_ready <= flush | board_19_ready_next;
            board_20_ready <= flush | board_20_ready_next;
            board_21_ready <= flush | board_21_ready_next;
            board_22_ready <= flush | board_22_ready_next;
            board_23_ready <= flush | board_23_ready_next;
            board_24_ready <= flush | board_24_ready_next;
            board_25_ready <= flush | board_25_ready_next;
            board_26_ready <= flush | board_26_ready_next;
            board_27_ready <= flush | board_27_ready_next;
            board_28_ready <= flush | board_28_ready_next;
            board_29_ready <= flush | board_29_ready_next;
            board_30_ready <= flush | board_30_ready_next;
            board_31_ready <= flush | board_31_ready_next;
            board_32_ready <= flush | board_32_ready_next;
            board_33_ready <= flush | board_33_ready_next;
            board_34_ready <= flush | board_34_ready_next;
            board_35_ready <= flush | board_35_ready_next;
            board_36_ready <= flush | board_36_ready_next;
            board_37_ready <= flush | board_37_ready_next;
            board_38_ready <= flush | board_38_ready_next;
            board_39_ready <= flush | board_39_ready_next;
            board_40_ready <= flush | board_40_ready_next;
            board_41_ready <= flush | board_41_ready_next;
            board_42_ready <= flush | board_42_ready_next;
            board_43_ready <= flush | board_43_ready_next;
            board_44_ready <= flush | board_44_ready_next;
            board_45_ready <= flush | board_45_ready_next;
            board_46_ready <= flush | board_46_ready_next;
            board_47_ready <= flush | board_47_ready_next;
            board_48_ready <= flush | board_48_ready_next;
            board_49_ready <= flush | board_49_ready_next;
            board_50_ready <= flush | board_50_ready_next;
            board_51_ready <= flush | board_51_ready_next;
            board_52_ready <= flush | board_52_ready_next;
            board_53_ready <= flush | board_53_ready_next;
            board_54_ready <= flush | board_54_ready_next;
            board_55_ready <= flush | board_55_ready_next;
            board_56_ready <= flush | board_56_ready_next;
            board_57_ready <= flush | board_57_ready_next;
            board_58_ready <= flush | board_58_ready_next;
            board_59_ready <= flush | board_59_ready_next;
            board_60_ready <= flush | board_60_ready_next;
            board_61_ready <= flush | board_61_ready_next;
            board_62_ready <= flush | board_62_ready_next;
            board_63_ready <= flush | board_63_ready_next;
            board_64_ready <= flush | board_64_ready_next;
            board_65_ready <= flush | board_65_ready_next;
            board_66_ready <= flush | board_66_ready_next;
            board_67_ready <= flush | board_67_ready_next;
        end
    end 

logic prj_1_eq_prd_0;
logic prj_2_eq_prd_0;
logic prk_1_eq_prd_0;
logic prk_2_eq_prd_0;
logic prj_2_eq_prd_1;
logic prk_2_eq_prd_1;

assign prj_1_eq_prd_0 = (info_0_prd == info_1_prj) & info_0_prd_valid;
assign prj_2_eq_prd_0 = (info_0_prd == info_2_prj) & info_0_prd_valid;
assign prk_1_eq_prd_0 = (info_0_prd == info_1_prk) & info_0_prd_valid;
assign prk_2_eq_prd_0 = (info_0_prd == info_2_prk) & info_0_prd_valid;
assign prj_2_eq_prd_1 = (info_1_prd == info_2_prj) & info_1_prd_valid;
assign prk_2_eq_prd_1 = (info_1_prd == info_2_prk) & info_1_prd_valid;

// read ready signals
assign prj_0_ready = info_0_prj_ready_T;
assign prj_0_lpv = info_0_prj_lpv_T;

assign prj_1_ready = info_1_prj_ready_T & ~prj_1_eq_prd_0;
assign prj_1_lpv = info_1_prj_lpv_T;

assign prj_2_ready = info_2_prj_ready_T & ~prj_2_eq_prd_0 & ~prj_2_eq_prd_1;
assign prj_2_lpv = info_2_prj_lpv_T;

assign prk_0_ready = info_0_prk_ready_T ;
assign prk_0_lpv = info_0_prk_lpv_T;

assign prk_1_ready = info_1_prk_ready_T & ~prk_1_eq_prd_0;
assign prk_1_lpv = info_1_prk_lpv_T;

assign prk_2_ready = info_2_prk_ready_T & ~prk_2_eq_prd_0 & ~prk_2_eq_prd_1;
assign prk_2_lpv = info_2_prk_lpv_T;


endmodule
