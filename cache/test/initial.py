file_path = "memory_256_init.coe" # 文件名更改以反映 8 位寻址
depth = 65536 # 8 位寻址意味着深度为 2^8 = 256

with open(file_path, 'w') as f:
    f.write("; Vivado Memory Initialization File\n")
    f.write(f"; Depth: {depth}\n")
    f.write("; Radix: 16 (Hexadecimal)\n") # 8 位值通常用十六进制表示
    f.write("; Data at each address equals the address value.\n")
    f.write("memory_initialization_radix=16;\n") # 相应地修改基数
    f.write("memory_initialization_vector=\n")
    
    for i in range(depth):
        # 格式化为 8 位十六进制数（例如，00, 01, ..., FF）
        f.write(f"{i:02X}") 
        if i == depth - 1:
            f.write(";")
        else:
            f.write(",\n")

print(f"COE 文件 '{file_path}' 已成功生成。")