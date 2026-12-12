# k-build-semver

K0881 · 语义化版本约束 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解析 SemVer 三段版本、预发布与构建标识，比较任意长度数字及检查单个比较约束。 宽松版本规范化、uint64 限制、与严格最低版本比较及错误时输出保持。

## 使用与验证

在消费项目运行 `k add kense-labs/k-build-semver` 和 `k lock`，然后在源码中使用 `import build_semver;`。

[实现](build_semver.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

原有 100 对优先级比较，另加 37 个宽松输入与 1.28.0 的固定判据，覆盖上游样例、Unicode 空白、预发布、元数据和溢出。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
