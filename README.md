# k-build-semver

K0881 · 语义化版本约束 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解析 SemVer 三段版本、预发布与构建标识，比较任意长度数字及检查单个比较约束；宽松版本规范化、uint64 限制与严格最低版本比较；新增 `golang.org/x/mod` 的强制 `v` 前缀 semver 校验/规范化/`MajorMinor`/比较及 Go 模块路径大小写转义往返。不负责完整 `go.mod` MVS 依赖图求解。

## 使用与验证

在消费项目运行 `k add kense-labs/k-build-semver` 和 `k lock`，然后在源码中使用 `import build_semver;`。

[实现](build_semver.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

保留原 137 项 SemVer 与宽松比较判据，新增 32 项 `mod_semver` 校验与规范化、16 项 `mod_semver_compare` 比较及 32 项 `module` 路径转义/反转义往返判据，共 217 项。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
