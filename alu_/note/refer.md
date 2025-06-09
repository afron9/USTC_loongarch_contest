![alt text](image1.png)
- 第一个箭头（第一个周期，这里稍微让它没有对其）给乘法器数据，结果在第二个箭头处给出（第三个周期）
- input [31:0] src1,     //乘数1
    input [31:0] src2,     //乘数2
    input sign,//选择1有符号，0无符号
    input h_l,//使能选择1高32位，0低32位
    output [31:0] res//结果    