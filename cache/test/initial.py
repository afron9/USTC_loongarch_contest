file_path = "memory_4096_init.coe"
depth = 4096

with open(file_path, 'w') as f:
    f.write("; Vivado Memory Initialization File\n")
    f.write(f"; Depth: {depth}\n")
    f.write("; Radix: 10 (Decimal)\n")
    f.write("; Data at each address equals the address value.\n")
    f.write("memory_initialization_radix=10;\n")
    f.write("memory_initialization_vector=\n")
    
    for i in range(depth):
        f.write(str(i))
        if i == depth - 1:
            f.write(";")
        else:
            f.write(",\n")

print(f"COE 文件 '{file_path}' 已成功生成。")