1. TLB：virtually-indexed, physically-tagged，并且保证cache的容量小于等于一个页的大小，此时看似使用了虚拟cache，但实际上使用物理地址来寻址，不会出现重名现象

> **马哥提高TLB命中速率秘诀**
>
> 只有在下面三种情况下会修改TLB状态：
>
> - tlbwr指令
> - tlbfill指令
> - csrwr指令
>
> 为TLB的每一项加一个一位的寄存器，这个寄存器记录下面这个式子的值
> TLB[i].E == 1 & (TLB[i].G == 1 | TLB[i].ASID == CSR.ASID.ASID)
>
> 在上面三条指令的处理逻辑中增加这个寄存器的更改，此后便只需查看该寄存器的值并比较地址是否匹配即可

2. 有关于uncache信号的产生：
   1. 处于直接地址翻译模式（CRMD.DA有效）时，此时icache找CRMD.DATF，dcache找CRMD.DATM，两位为0即为强序非缓存
   2. 处于映射地址翻译模式（CRMD.PG有效）时
      1. 如果虚地址落入直接映射配置窗口0/1（va[31:29 ]== DMW0.VSEG/DMW1.VSEG），且可以使用该窗口0/1（CRMD.PLV==0 & DMW0.PLV0/DMW1.PLV0或者CRMD.PLV == 3 & DMW0.PLV3/DMW1.PLV3），此时找DMW0.MAT/DMW1.MAT，两位为0即为强序非缓存
      2. 如果没有落入，则找到对应的TLB表项，找到MAT域，两位为0即为强序非缓存

> 马哥提示：一定要注意cache miss信号的时序，不要让它从状态机的组合逻辑出来！就要让它从一个寄存器出来

3. CACOP实现TIP：CACOP指令和取指有特权资源相关冲突，要解决这一问题，可以参考之前实现TLBWR指令所采用的清空流水线重取指的控制机制

ps: 写出优雅的verilog代码好困难啊，分模块技术亟待提高

4. 
