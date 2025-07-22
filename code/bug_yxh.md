# 1c03388 分配的preg是0

原因: ClusterFL分配时映射io_map到fl_deq出错

# 1c0338cc 没有提交
![alt text](image.png)

原因：Cluster会错误地空
没法分配到寄存器

# 1c03397c 没有写入rob

原因：跳转指令出队逻辑有误，导致BDB满了

# 1c0339c0 出队时写成了1c0339b8
原因：错误跳转；因为enq_Idx_bdb没有正确分配

# 停在了1c034784，1c034788没有执行
原因: 没有进入发射流水线，enqPtr_0赋值错误

# 1c0338e8 rkRdy没有变成1
原因：rk写成rj，字母写错

# 1c0347a0 jirl指令
1c033850分配的物理寄存器是 h32