# 数据库类型映射接口草案

建议导入名为 `schema_sqltype`。以下为讨论用伪签名，未承诺 K ABI。

```text
map_column(sql_type, not_null, out) -> i64
sqltype_diagnostic(rc) -> const u8[:]
is_supported_sql_type(sql_type) -> bool
is_numeric_type(k_type) -> bool
k_to_sql_type(k_type, max_len) -> const u8[:]
column_is_variable_length(ct) -> bool
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 契约定义及目标配置，首个夹具使用「为数据库类型映射构造最小有效契约定义及目标配置，调用 map_column。对照组覆盖嵌套引用和可选字段」 |
| 成功 | 返回类型模型或生成文件，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。未解析引用需报告来源 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
