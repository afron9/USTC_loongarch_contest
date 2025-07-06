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
fifo_0_deq_valid ： 0号rob非空
fifo_1_deq_valid :  1号rob非空
fifo_2_deq_valid :  2号rob非空

deq_0_valid_select：本次出队轮到的逻辑"rob 0"非空（对外输出）
deq_1_valid_select: 本次出队轮到的逻辑"rob 1"非空（对外输出）

fifo_0_deq_ready: 0号物理rob接收到的ready信号
fifo_1_deq_ready: 1号物理rob接收到的ready信号
fifo_2_deq_ready: 2号物理rob接收到的ready信号