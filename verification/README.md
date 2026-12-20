# 有限域契约验证

- 实现提交 `a0ec9feb156a7c33237d94d7afc0aec6f00cdfcf`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Connect/gRPC/gRPC-Web 多协议过程调用分发：校验 /pkg.Service/Method 路径、Content-Type 协商、超时预算与已取消调用拦截。
- [独立判据及枚举](model.k) 生成 48 个观察值，期望为真的有 4 个，为假的有 44 个。
- 输入边界为三种协议 Content-Type、合法与非法过程路径、超时边界与取消标记组合。
- 契约文件 SHA-256 为 `01c3bb0cd12ffec2021ff62aad4761e1568516c1e0fa8926439b63401b7eb121`。

## 结果

```text
states: 95 generated, 48 distinct, 0 left on queue, depth 2
actions (times enabled): Done=47 Evaluate=47
VERDICT: PASS
states: 97 generated, 49 distinct, 0 left on queue, depth 2
actions (times enabled): Done=48 Evaluate=48
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `timeout_ms <= 0 || timeout_ms > 60000` 改为 `timeout_ms < 0 || timeout_ms > 60000` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
