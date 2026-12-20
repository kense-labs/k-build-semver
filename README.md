# k-build-semver

K0881 · 语义化版本约束 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解析 SemVer 三段版本、预发布与构建标识，比较任意长度数字及检查单个比较约束；宽松版本规范化、uint64 限制与严格最低版本比较；新增 golang.org/x/mod 的强制 v 前缀 semver 校验/规范化/MajorMinor/比较及 Go 模块路径大小写转义往返。不负责完整 go.mod MVS 依赖图求解。

## 架构与安装

公开接口与实现位于 [`build_semver.k`](build_semver.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import build_semver;`：

```sh
k add kense-labs/k-build-semver --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](build_semver.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：保留原 137 项 SemVer 与宽松比较判据，新增 32 项 mod_semver 校验与规范化、16 项 mod_semver_compare 比较及 32 项 module 路径转义/反转义往返判据，共 217 项。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
