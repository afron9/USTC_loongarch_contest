## 状态机规划

IDLE：空闲状态

CACOP：用于处理CACOP而独立划分的状态

REPLACE：将一个cache行通过AXI写入主存

REFILL：通过AXI从主存读一个cache行出来

CLEAR_MISS：将MISS信号清除，并把INDEX_S2传入cache流水

HANDLE_INDEX_S2：处理INDEX_S2，cache流水将在下个周期给出INDEX_S2的MISS信号或者数据

## 模块组成


|       | LOOK_UP        | Hit Write            | Replace          | Refill                 |
| ----- | -------------- | -------------------- | ---------------- | ---------------------- |
| tagV  | 读所有路       | ——                 | 读待替换路       | 更新待替换路           |
| Data  | 读所有路的局部 | 更新命中路的局部     | 读待替换路       | 更新待替换路           |
| Dirty | ——           | 更新命中路           | 读待替换路的全部 | 更新待替换路的全部     |
| Use   | ——           | 命中路置1，另一个置0 | 读全部           | 待替换路置1，另一个置0 |
|       |                |                      |                  |                        |

! [[input_resourse.png]]

## 操作dcache的cacop

当cacop到达dcache时，将其视为一条普通的store指令送给storebuffer，在storebuffer中打上cacop的标记，每当storebuffer接受commit信号时，检测当前指令是否被打上了cacop标记，如果被打上了标记，则拉高handling_cacop，此时不再接收commit和enq_valid，等待cacop前面的store指令以及自身完全写入内存时，由dcache发送cacop_finish给storebuffer，storebuffer将handling_cacop拉低，重新开始接收commit和enq_valid

在dcache内部，由一个专门的状态CACOP处理cacop指令

## 异常抛出时机

地址非对齐异常均在给出地址当周期抛出，异常的store指令无需进入storebuffer


## 潜在的优化

在发生load-hit-store时，如果在storebuffer中找到了所需的全部字节但dcache却Miss了，其实这时就可以将这个cache行从主存中调出，此时可以隐藏一部分cachemiss时间
