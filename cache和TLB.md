TLB：virtually-indexed, physically-tagged，并且保证cache的容量小于等于一个页的大小，此时看似使用了虚拟cache，但实际上使用物理地址来寻址，不会出现重名现象

1. TLB：virtually-indexed, physically-tagged，并且保证cache的容量小于等于一个页的大小，此时看似使用了虚拟cache，但实际上使用物理地址来寻址，不会出现重名现象

> [! TIP] **马哥提高TLB命中速率秘诀**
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
>
