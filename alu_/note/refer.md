![alt text](image1.png)
- 第一个箭头（第一个周期，这里稍微让它没有对其）给乘法器数据，结果在第二个箭头处给出（第三个周期）
- input [31:0] src1,     //乘数1
    input [31:0] src2,     //乘数2
    input sign,//选择1有符号，0无符号
    input h_l,//使能选择1高32位，0低32位
    output [31:0] res//结果    



# 乘除法opcode
MUL.W    0000000000001
MULH.W   0000000000010
MULH.WU  0000000000100
DIV.W    0000000001000
MOD.W    0000000010000
DIV.WU   0000000100000
MOD.WU   0000001000000
CSRRD    0000010000000
CSRWR    0000100000000
CSRXCHG  0001000000000
ERTN     0010000000000
SYSCALL/BREAK 0100000000000

