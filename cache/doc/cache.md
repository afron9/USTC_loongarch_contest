## 状态机规划

IDLE：空闲状态

CACOP：用于处理CACOP而独立划分的状态

REPLACE：将一个cache行通过AXI写入主存

REFILL：通过AXI从主存读一个cache行出来

CLEAR_MISS：将MISS信号清除，并把INDEX_S2传入cache流水

HANDLE_INDEX_S2：处理INDEX_S2，cache流水将在下个周期给出INDEX_S2的MISS信号或者数据

## 模块组成


|                         | LOOK_UP        | Hit Write            | Replace          | Refill                 |
| ----------------------- | -------------- | -------------------- | ---------------- | ---------------------- |
| tagV                    | 读所有路       | ——                 | 读待替换路       | 更新待替换路           |
| Data                    | 读所有路的局部 | 更新命中路的局部     | 读待替换路       | 更新待替换路           |
| Dirty                   | ——           | 更新命中路           | 读待替换路的全部 | 更新待替换路的全部     |
| Use                     | ——           | 命中路置1，另一个置0 | 读全部           | 待替换路置1，另一个置0 |
| ![[input_resourse.png]] |                |                      |                  |                        |
