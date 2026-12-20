# k-async-once

K0148 · 单次初始化 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

通过 K 异步通道串行化延迟启动的初始化任务，缓存第一个成功 i64 值，取消未用的任务，失败或执行中取消后归还状态供重试。由调用方在任务排空后显式关闭。不处理初始化器的外部副作用、递归自等待或关闭与发布并发。

## 架构与安装

公开接口与实现位于 [`async_once.k`](async_once.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_once;`：

```sh
k add kense-labs/k-async-once --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_once.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两个不同成功值、失败、关闭四种操作的全部四步序列，对照首个成功值检查初始化标记、缓存、失败和关闭。端到端另测初始化中途取消、失败重试、三项并发请求的实际执行次数及重复关闭。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
