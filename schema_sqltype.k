namespace schema_sqltype;

import std;
import .internal.schema_sqltype_core;

struct ColumnType {
    k_type:   u8[..23] = "",
    max_len:  i64      = 0,
    nullable: bool     = true,
}

inline fn sqltype_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_varchar_length"; }
    return "unsupported_sql_type";
}

inline fn map_column(sql_type: const u8[:], not_null: bool, out: ColumnType&) -> i64 {
    out = ColumnType { .. };
    if sql_type == "BIGINT" || sql_type == "INT" || sql_type == "INTEGER" {
        out = ColumnType { k_type: "i64", max_len: 8, nullable: !not_null };
        return 0;
    }
    if sql_type == "BOOLEAN" || sql_type == "BOOL" {
        out = ColumnType { k_type: "bool", max_len: 1, nullable: !not_null };
        return 0;
    }
    if sql_type == "TEXT" {
        out = ColumnType { k_type: "const u8[:]", max_len: 0, nullable: !not_null };
        return 0;
    }
    if sql_type == "BYTEA" || sql_type == "BLOB" {
        out = ColumnType { k_type: "u8[>..]", max_len: 0, nullable: !not_null };
        return 0;
    }
    if starts_with(sql_type, "VARCHAR(") {
        let n, ok = schema_sqltype_core::parse_paren_len(sql_type);
        if !ok {
            return 1;
        }
        if n <= 0 || n > 65535 {
            return 1;
        }
        out = ColumnType { k_type: "const u8[:]", max_len: n, nullable: !not_null };
        return 0;
    }
    return 2;
}
