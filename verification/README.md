# 有限域契约验证

- 实现提交 `9d4f00d7fb5cdf09b4f5ecdbb6ef739d055679c8`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为解析 SemVer 三段版本、预发布与构建标识，比较任意长度数字及检查单个比较约束。 宽松版本规范化、uint64 限制、与严格最低版本比较及错误时输出保持。
- [独立判据及枚举](model.k) 生成 137 个观察值，期望为真的有 50 个，为假的有 87 个。
- 输入边界为原有 100 对优先级比较，另加 37 个宽松输入与 1.28.0 的固定判据，覆盖上游样例、Unicode 空白、预发布、元数据和溢出。
- 契约文件 SHA-256 为 `945825d4c4bd857e19420313aae0f514d7574e3f691e33ec969b125fcc614eac`。

## 结果

```text
states: 273 generated, 137 distinct, 0 left on queue, depth 2
actions (times enabled): Done=136 Evaluate=136
VERDICT: PASS
states: 275 generated, 138 distinct, 0 left on queue, depth 2
actions (times enabled): Done=137 Evaluate=137
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `return compare(normalized, minimum);` 改为 `return compare(minimum, normalized);` 后，第 100 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
