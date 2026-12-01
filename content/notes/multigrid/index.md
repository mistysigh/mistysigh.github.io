这组笔记从一维差分矩阵出发，先解释为什么细网格只做几次 Jacobi，再证明两网格法可以用一个与网格宽度无关的因子压低误差。随后把同样的操作写成二维 MATLAB 程序，比较 V 循环、W 循环、全多重网格（FMG）和预条件共轭梯度（MG-PCG）。

## 阅读路线 {#route}

| 章节 | 推导与实验 |
|:---|:---|
| [平滑与粗网格校正](two-grid/) | 从残差方程、正弦模态、网格转移，推到 Galerkin 能量投影与一维两网格收敛证明。含可调频率示意和三点手算。 |
| [多层循环与二维代码](cycles/) | 把两网格写成递归，逐步解释二维求积尺度、V/W 循环、FMG、PCG 预条件和误差验证。 |
| [四阶、AMG 与非线性 FAS](extensions/) | 比较四阶简支问题的两种粗算子，解释强各向异性时点平滑的困难，再推导非线性粗网格方程。 |

## 运行三个算例 {#downloads}

下载三个函数到同一目录，在 MATLAB 或 GNU Octave 中运行。三点函数输出每一步可手算的向量，二维函数返回残差历史、误差与求解器迭代次数。

~~~matlab
hand = mg_hand_demo();
result = mg_poisson_demo(6);  % 63 × 63 个内部点
semilogy(0:result.vCycles, result.histV, 'o-');
xlabel('V 循环次数'); ylabel('真实相对残差'); grid on;
nonlinear = mg_fas_demo(7);   % 一维非线性 FAS
~~~

[下载 mg_hand_demo.m](code/mg_hand_demo.m) · [下载 mg_poisson_demo.m](code/mg_poisson_demo.m) · [下载 mg_fas_demo.m](code/mg_fas_demo.m)

## 前置与阅读依据 {#references}

- 五点格式与 Dirichlet 边界移项见本站 [LeVeque 二维椭圆方程笔记](/notes/leveque-finite-difference/ch03/)。稀疏直接求解与 Cholesky 分解见 [直接解法笔记](/notes/numerical-analysis-direct-solvers/)。
- 以 LeVeque 第 4 章 §4.6 和 Briggs、Henson、McCormick 的第 3、5 章为基础，结合项目聊天里关于细网格、三点校正、四阶简支与五点格式 PCG 的提问重做推导。 [LeVeque 第 4 章](https://epubs.siam.org/doi/10.1137/1.9780898717839.ch4) · [A Multigrid Tutorial 第 3 章](https://epubs.siam.org/doi/10.1137/1.9780898719505.ch3) · [第 5 章](https://epubs.siam.org/doi/10.1137/1.9780898719505.ch5)
