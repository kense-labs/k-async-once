# k-async-once

K0148 · 单次初始化 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

通过 K 异步通道串行化延迟启动的初始化任务，缓存第一个成功 i64 值，取消未用的任务，失败或执行中取消后归还状态供重试。由调用方在任务排空后显式关闭。不处理初始化器的外部副作用、递归自等待或关闭与发布并发。

## 使用与验证

在消费项目运行 `k add kense-labs/k-async-once` 和 `k lock`，然后在源码中使用 `import async_once;`。

[实现](async_once.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两个不同成功值、失败、关闭四种操作的全部四步序列，对照首个成功值检查初始化标记、缓存、失败和关闭。端到端另测初始化中途取消、失败重试、三项并发请求的实际执行次数及重复关闭。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
