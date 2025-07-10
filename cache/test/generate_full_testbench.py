import random

# --- 配置 ---
NUM_TRANSACTIONS = 20
MAX_ADDR = 4096
TEMPLATE_FILE = "tb_template.sv"
OUTPUT_FILE = "dcache_tb_generated.sv"

# ... (OP_TO_SV_CODE 映射表部分保持不变) ...
OP_TO_SV_CODE = {
    "LD.B": "CODE_LD_B", "LD.H": "CODE_LD_H", "LD.W": "CODE_LD_W",
    "ST.B": "CODE_ST_B", "ST.H": "CODE_ST_H", "ST.W": "CODE_ST_W",
}


def generate_stimulus_code():
    """在内存中生成一系列随机操作, 并将它们翻译成SystemVerilog代码字符串。"""
    
    sv_code_lines = []
    sv_code_lines.append("    // --- 由Python自动生成的激励序列开始 ---\n")
    
    op_choices = list(OP_TO_SV_CODE.keys())
    
    for i in range(NUM_TRANSACTIONS):
        op = random.choice(op_choices)
        
        # --- 1. 生成地址和数据 ---
        if '.W' in op:
            addr = random.randrange(0, MAX_ADDR - 4, 4)
        elif '.H' in op:
            addr = random.randrange(0, MAX_ADDR - 2, 2)
        else: # .B
            addr = random.randrange(0, MAX_ADDR - 1)
        wdata = random.randint(0, 0xFFFFFFFF)
        
        # --- 2. 生成对应的SystemVerilog代码 ---
        sv_code_lines.append(f"    // Transaction {i+1}: {op}")
        sv_code_lines.append("    @(posedge clk);")
        sv_code_lines.append("    while (miss) begin")
        sv_code_lines.append("        @(posedge clk);")
        sv_code_lines.append("    end")
        
        if op.startswith("ST"):
            sv_code_lines.append(f"    $display(\"[%0t] 驱动 {op}: 地址=0x{addr:08x}, 数据=0x{wdata:08x}\", $time);")
            sv_code_lines.append(f"    code <= {OP_TO_SV_CODE[op]};")
            sv_code_lines.append(f"    addr <= 32'h{addr:08x};")
            sv_code_lines.append(f"    wdata <= 32'h{wdata:08x};")
            
            #
            # --- 核心修改点在这里 ---
            #
            # 在Python中提取字节，并生成8位的SV字面量
            byte0 = wdata & 0xFF
            byte1 = (wdata >> 8) & 0xFF
            
            if op == "ST.W":
                byte2 = (wdata >> 16) & 0xFF
                byte3 = (wdata >> 24) & 0xFF
                sv_code_lines.append(f"    expected_memory[32'h{addr:08x}]   = 8'h{byte0:02x};")
                sv_code_lines.append(f"    expected_memory[32'h{addr+1:08x}] = 8'h{byte1:02x};")
                sv_code_lines.append(f"    expected_memory[32'h{addr+2:08x}] = 8'h{byte2:02x};")
                sv_code_lines.append(f"    expected_memory[32'h{addr+3:08x}] = 8'h{byte3:02x};")
            elif op == "ST.H":
                sv_code_lines.append(f"    expected_memory[32'h{addr:08x}]   = 8'h{byte0:02x};")
                sv_code_lines.append(f"    expected_memory[32'h{addr+1:08x}] = 8'h{byte1:02x};")
            else: # ST.B
                sv_code_lines.append(f"    expected_memory[32'h{addr:08x}] = 8'h{byte0:02x};")

        elif op.startswith("LD"):
            # LD指令的生成逻辑保持不变
            sv_code_lines.append(f"    $display(\"[%0t] 驱动 {op}: 地址=0x{addr:08x}\", $time);")
            sv_code_lines.append(f"    code <= {OP_TO_SV_CODE[op]};")
            sv_code_lines.append(f"    addr <= 32'h{addr:08x};")
            sv_code_lines.append(f"    last_load_addr <= 32'h{addr:08x};")
            sv_code_lines.append(f'    last_load_type <= "{op}";')
        
        # ... (FLUSH 和 valid/commit 部分保持不变) ...
        if i > 0 and i % 100 == 0:
            sv_code_lines.append("\n    // 插入 FLUSH 操作")
            # ...
            sv_code_lines.append("    flush <= 1'b0;")


        sv_code_lines.append("    valid <= 1'b1;")
        sv_code_lines.append("    commit <= 1'b1;")
        sv_code_lines.append("    @(posedge clk);")
        sv_code_lines.append("    valid <= 1'b0;")
        sv_code_lines.append("    commit <= 1'b0;\n")

    sv_code_lines.append("    // --- 自动生成的激励序列结束 ---\n")
    return "\n".join(sv_code_lines)


# main 函数保持不变，这里为了完整性再次列出
def main():
    """主函数：读取模板，生成代码，写入新文件。"""
    print("1. 正在生成SystemVerilog激励代码...")
    stimulus_block = generate_stimulus_code()
    
    print(f"2. 正在读取模板文件: {TEMPLATE_FILE}...")
    try:
        with open(TEMPLATE_FILE, 'r', encoding='utf-8') as f:
            template_content = f.read()
    except FileNotFoundError:
        print(f"错误: 模板文件 '{TEMPLATE_FILE}' 未找到!")
        return

    print("3. 正在将激励代码插入模板...")
    final_sv_code = template_content.replace("// {{STIMULUS_INSERTION_POINT}}", stimulus_block)
    
    print(f"4. 正在写入最终的仿真文件: {OUTPUT_FILE}...")
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        f.write(final_sv_code)
        
    print("\n完成! 新的仿真文件 dcache_tb_generated.sv 已创建。")
    print("现在你可以直接使用仿真器运行这个新文件了。")

if __name__ == "__main__":
    main()