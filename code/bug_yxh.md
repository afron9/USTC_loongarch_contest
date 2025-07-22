# 1c03388 分配的preg是0

原因: ClusterFL分配时映射io_map到fl_deq出错

# 1c0338cc 没有提交
![alt text](image.png)

原因：Cluster会错误地空
没法分配到寄存器

# 1c03397c 没有写入rob

原因：跳转指令出队逻辑有误，导致BDB满了

# 1c0339c0 出队时写成了1c0339b8