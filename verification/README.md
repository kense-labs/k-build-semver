# 有限域契约验证

- 实现提交 `97fca414675e2249e8f5dbffa54b923113e76970`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为解析 SemVer 三段版本、预发布与构建标识，比较任意长度数字及检查单个比较约束；宽松版本规范化、uint64 限制与严格最低版本比较；新增 golang.org/x/mod 的强制 v 前缀 semver 校验/规范化/MajorMinor/比较及 Go 模块路径大小写转义往返。不负责完整 go.mod MVS 依赖图求解。
- [独立判据及枚举](model.k) 生成 217 个观察值，期望为真的有 88 个，为假的有 129 个。
- 输入边界为保留原 137 项 SemVer 与宽松比较判据，新增 32 项 mod_semver 校验与规范化、16 项 mod_semver_compare 比较及 32 项 module 路径转义/反转义往返判据，共 217 项。
- 契约文件 SHA-256 为 `7c93484ecbc9c8e310334c973e5d2d1e66d86e8856acf0cf868344350ecb0047`。

## 结果

```text
states: 433 generated, 217 distinct, 0 left on queue, depth 2
actions (times enabled): Done=216 Evaluate=216
VERDICT: PASS
states: 435 generated, 218 distinct, 0 left on queue, depth 2
actions (times enabled): Done=217 Evaluate=217
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if v.len < 2 || v[0] != 'v' { return false; }` 改为 `    if v.len < 2 { return false; }` 后，第 156 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
