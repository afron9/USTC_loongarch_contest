此文件主要用于说明各种类型的指令退休时做什么，什么条件允许退休？
注意：
1. deq_0_valid和deq_1_valid代表在本周期是否允许提交，**需要添加完成信号输出辅助特权指令完成**
2. 没有特权指令可以作为第二条指令提交
# 普通ALU指令/乘除指令

 包括
> 1. add.w,sub.w,addi.w,
> 2. lu12i.w,pcaddu12i
> 3. slt,sltu,slti,sltui,
> 4. and,or,nor,xor,andi,ori,xori
> 5. mul.w,mulh.w,mulh.wu,div.w,div.wu,mod.w,mod.wu
> 6. sll.w,srl.w,sra.w,slli.w,srli.w,srai.w
> 7. ibar，dbar
> 8. tlb类型的指令

1. 作为第一条指令，如果发生异常或者中断，则抑制之后的指令提交，本身可以正常提交。
2. 作为第二条指令，如果被第一条指令允许，则可以正常提交。
3. 提交时，需要更新ARAT和free List的寄存器信息
4. 如果发生异常，需要flush整个流水线，记录下PC+4，并把跳转地址传送到npc


# 转移指令

包括:
> 1. beq，bne，blt，bge，bltu，bgeu
> 2. b
> 3. bl
> 4. jirl


1. 如果发生例外或中断，**跳转到本身pc，会抑制下一条指令提交**，冲刷整个流水线。
2. 如果预测失败，跳转到正确的pc，抑制下一条指令提交；如果预测正确，什么也不发生。
3. 提交时，**如果rdVld有效**，需要更新ARAT和free List的寄存器信息
   
# 普通访存指令
包括：
>1. ld.b，ld.h，ld.w，ld.bu，ld.hu
>2. st.b，st.h，st.w
1. 如果发生例外或中断，**跳转到本身pc**，会抑制下一条指令提交，冲刷整个流水线。
2. 提交时需要更新ARAT和Free List的值

# 原子访存指令
包括:
>1. LL.W指令
>2. SC.W指令

1. 如果是LL.W指令，首先需要完成执行，然后**冲刷流水线，抑制下一条指令提交**
2. SC.W相当于一条普通的store指令

# 其他杂项指令
包括：
>1. syscall
>2. break
>3. rdcntvl.w,rdcntvl,rdcntid

1. 如果发生中断则执行中断
2. 否则执行syscall和break指令，**syscall和break指令会抑制下一条指令提交**
3. 读时钟指令需要先执行完

# csr访问指令
包括：
> 1. csrrd，csrwr，csrxchg

1. 如果发生中断则执行中断
2. 需要先执行完指令
3. **会抑制下一条指令提交**

# cache 维护指令
包括cacop指令

1. 如果发生中断则执行中断
2. 给访存单元发store commit
3. 接收handling cacop为0时，将complete置为1，同时**抑制下一条指令发射**

# 其他杂项指令
包括ertn和idle指令

1. 如果发生中断则执行中断
2. 如果是ertn指令，**默认下个周期即完成**
3. 如果是idle指令，先完成，再提交，然后默认stop

# 需要在commit阶段执行的指令综述
1. LLBit指令，需要写LLBit ：**一周期完成，会抑制下一条指令**
2. rdcntvl.w,rdcntvh.w,rdcntid指令：**一周期完成，不会抑制下一条指令**，需要源寄存器地址和读端口，以及写使能（csr和rd）
3. csr指令：**能够在一周期完成，会抑制下一条指令**
4. cacop指令：**不知道执行周期，会抑制下一条指令**
5. ertn指令：**能够在一周期完成，会抑制下一条指令**
6. idle指令:**能够在一周期完成，会抑制后续所有指令提交，直到发生中断**

需要添加写complete使能以及输出comlete，用以判断是否写complete

# 需要抑制其他指令执行的情况
1. 中断（传入）
2. 例外，根据excep（传入）和指令类型（syscall、break）检测（nxtCmtEn包含）
3. store、branch、cacop、csr、ertn（nxtCmtEn包含）
4. idle (传入 + nxtCmtEn)包含
**检测有没有组合环**

# 需要flush的指令
1. 中断、例外
2. 错误的branch指令
3. 特权指令
4. LL.W指令


