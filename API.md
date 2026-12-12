# 语义化版本约束接口草案

建议导入名为 `build_semver`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse(version)
compare(a, b)
matches(range, version)
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 版本输入和依赖元数据，首个夹具使用「比较 1.0.0-rc.1、1.0.0 与 1.0.0+build」 |
| 成功 | 返回可复现计划或报告，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。冲突输入指出具体依赖链 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 已提供的接口

- valid 和 compare 保留严格 SemVer 规则，允许任意长度数字。matches 支持单个比较式。
- parse_tolerant(input, out) 成功替换输出，失败返回 false 并保留原值。按 blang/semver v4.0.0 的 ParseTolerant 规则去除两端 Unicode 空白和一个小写 v，处理核心数字前导零和短版本，保留预发布与构建标识。核心数字及纯数字预发布段限定为 uint64。
- compare_tolerant(version, minimum) 要求下限为严格三段形式且数字符合上述限制。返回 -2（任一参数错误）、-1、0 或 1。构建标识不参与排序。调用方可按节点记录原始错误输入。

不负责依赖链解析、缓存或组合范围求解。
