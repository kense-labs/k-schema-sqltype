# 有限域契约验证

- 实现提交 `8ba26e89399fdc00e2d1535a73b82c7964704436`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为数据库 SQL 列类型映射器，将 BIGINT/INT/BOOLEAN/TEXT/VARCHAR(n)/BYTEA 映射为规范 K 类型并校验 VARCHAR 长度与空值约束。
- [独立判据及枚举](model.k) 生成 24 个观察值，期望为真的有 18 个，为假的有 6 个。
- 输入边界为覆盖 6 种 SQL 类型、合法/非法 VARCHAR(n) 长度边界与未知 SQL 类型共 32 组样本。
- 契约文件 SHA-256 为 `a9d94de44750b3eaeeff314b53fb1319b7a7a0bc41c4ff7662a59839325e021f`。

## 结果

```text
states: 47 generated, 24 distinct, 0 left on queue, depth 2
actions (times enabled): Done=23 Evaluate=23
VERDICT: PASS
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `            let n, ok = schema_sqltype_core::parse_paren_len_at(sql_type, 8);
            if !ok || n <= 0 || n > 65535 {` 改为 `            let n, ok = schema_sqltype_core::parse_paren_len_at(sql_type, 8);
            if !ok || n < 0 || n > 65535 {` 后，第 10 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
