# k-build-semver

K 语言的语义化版本约束库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

解析 SemVer 三段版本、预发布与构建标识，比较任意长度数字及检查单个比较约束。

## 使用

```k
import build_semver from "kense-labs/k-build-semver@main";
```

[实际接口](build_semver.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为对 SemVer 示例序列两两比较，另测前导零和非法标识。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
