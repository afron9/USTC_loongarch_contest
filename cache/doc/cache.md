IDLE：空闲状态

CACOP：用于处理CACOP而独立划分的状态

LOOK_UP：查找cache，判断是否匹配

REPLACE：与axi写地址通道交互，传输脏数据地址

REPLACE_DATA：与axi写数据通道交互，传输脏数据

REFILL：与axi读地址通道交互，传输cache需要的数据的地址

REFILL_DATA：与axi读数据通道交互，传输cache需要的数据
