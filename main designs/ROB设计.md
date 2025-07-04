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