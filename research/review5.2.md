本次调研主要收获如下：
1. 发现做Icache预取的工作基本上是基于Fetch-Directed Prefetch展开的，该工作产生时间较早，在后续产生了很多基于它的优化方法。比如PDIP: Priority Directed Instruction Prefetching以及2024年的BTIP: Branch Triggered Instruction Prefetcher。
2. Fetch-Directed Prefetch的主要思路是将分支预测器和预取器分开，分支预测器会产生一个预测的PC，该PC进入一个队列的队尾。一旦PC进入该队列，就会产生预取请求，Icache收到请求后如果发现不在Cache中，就要去Memory中进行块替换。与此同时在队头的PC可以直接到Cache中进行取指（保证命中）。
3. Fetch-Directed Prefetch现有的问题主要有以下两个：
   > 出现预测失败时，队列需要被冲刷，导致后续进入的指令会出现ICache Miss的延迟。
   > 某些出现的较长时间等待无法通过队列的形式完全进行弥补。
4. 针对这两个问题PDIP提出的方法可以解决预测失败的问题。
5. BTIP的优化办法对两个问题都有一定程度上的解决。
6. BTIP虽然理论上效果更佳，但是逻辑较为复杂，我们现在在考虑是使用简单优化版本的Fetch-Directed Prefetch（比如PDIP），还是复杂版本的BTIP。