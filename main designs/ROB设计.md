# ROB设计

## 配置
1. 3个ROB表项
2. 每个表项有14个地址
3. 总共有42个表项

## 内容
1. 7位exception
2. 32位PC
3. 22位op
4. 5位func
5. 1位rdVld
6. 5位rd
7. `Preg_FL_Width位Preg
8. `Preg_FL_Width位OPreg
9. 1位complete
10. 1位NxtCmtEn


## ROB 出队逻辑
FIFO文件
fifo_0_deq_valid ： 0号rob非空
fifo_1_deq_valid :  1号rob非空
fifo_2_deq_valid :  2号rob非空

deq_0_valid_select：本次出队轮到的逻辑"rob 0"非空（对外输出）
deq_1_valid_select: 本次出队轮到的逻辑"rob 1"非空（对外输出）

fifo_0_deq_ready: 0号物理rob接收到的ready信号
fifo_1_deq_ready: 1号物理rob接收到的ready信号
fifo_2_deq_ready: 2号物理rob接收到的ready信号

rob_deq_0_valid：本次出队轮到的逻辑"rob 0"非空（对外输出）
rob_deq_1_valid: 本次出队轮到的逻辑"rob 1"非空（对外输出）

deq_0_valid: 第一条指令已完成，且队列非空，作为进入队列的ready信号
deq_1_valid：rob_deq_1_valid & deq_1_bits_complete & deq_0_bits_complete & deq_0_bits_nxtCmtEn
             第一条指令已完成，第二条指令已完成，队列2非空，并且第一条指令允许第二条指令提交，**作为进入队列的ready信号**

只有ready信号置1时，才会进行移动

## ROB入队逻辑
ReorderBuffer文件
1. enq_valid_0：0号fetch queue请求
2. enq_valid_1：1号fetch queue请求
3. enq_valid_2：2号fetch queue请求
4. enq_ready：能够入队（3个队列全都非空）