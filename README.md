# USTC_loongarch_contest

cache：写回写分配，2路组相联，大小待定，后续根据CPU设计调节

分支预测：先静态预测，在充分验证CPU正确性后，最后争取做到全局分支预测

整体架构：
采用乱序多发射（4取指，3译码，5发射，2提交）

---

![version1_2](1.1.jpg)

---

![version1_2](1.2.jpg)

---

![version1_3](1.3.jpg)

---

![version1_2](1.4.jpg)


