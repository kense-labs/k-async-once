# 有限域契约验证

- 实现提交 `27ca4f94ac84877f3568e529e5c71cc3de94d33c`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为通过 K 异步通道串行化延迟启动的初始化任务，缓存第一个成功 i64 值，取消未用的任务，失败或执行中取消后归还状态供重试。由调用方在任务排空后显式关闭。不处理初始化器的外部副作用、递归自等待或关闭与发布并发。
- [独立判据及枚举](model.k) 生成 258 个观察值，期望为真的有 81 个，为假的有 177 个。
- 输入边界为两个不同成功值、失败、关闭四种操作的全部四步序列，对照首个成功值检查初始化标记、缓存、失败和关闭。端到端另测初始化中途取消、失败重试、三项并发请求的实际执行次数及重复关闭。
- 契约文件 SHA-256 为 `d3c61b4aa83e07335eb5c1ef8a2df8b03f2dbc2f08cfb36a05a85b053452a540`。

## 结果

```text
states: 515 generated, 258 distinct, 0 left on queue, depth 2
actions (times enabled): Done=257 Evaluate=257
VERDICT: PASS
states: 517 generated, 259 distinct, 0 left on queue, depth 2
actions (times enabled): Done=258 Evaluate=258
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `state.ready = true` 改为 `state.ready = false` 后，第 256 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
