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
    let nlen = sql_type.len;
    if nlen == 0 {
        out = ColumnType { .. };
        return 2;
    }
    let b0 = sql_type[0];
    if b0 == 66 {
        if sql_type == "BIGINT" {
            out = ColumnType { k_type: "i64", max_len: 8, nullable: !not_null };
            return 0;
        }
        if sql_type == "BOOLEAN" || sql_type == "BOOL" {
            out = ColumnType { k_type: "bool", max_len: 1, nullable: !not_null };
            return 0;
        }
        if sql_type == "BYTEA" || sql_type == "BLOB" {
            out = ColumnType { k_type: "u8[>..]", max_len: 0, nullable: !not_null };
            return 0;
        }
    } else if b0 == 73 {
        if sql_type == "INT" || sql_type == "INTEGER" || sql_type == "INT8" {
            out = ColumnType { k_type: "i64", max_len: 8, nullable: !not_null };
            return 0;
        }
        if sql_type == "INT4" {
            out = ColumnType { k_type: "i32", max_len: 4, nullable: !not_null };
            return 0;
        }
        if sql_type == "INT2" {
            out = ColumnType { k_type: "i16", max_len: 2, nullable: !not_null };
            return 0;
        }
    } else if b0 == 84 {
        if sql_type == "TEXT" {
            out = ColumnType { k_type: "const u8[:]", max_len: 0, nullable: !not_null };
            return 0;
        }
        if sql_type == "TIMESTAMP" || sql_type == "TIMESTAMPTZ" {
            out = ColumnType { k_type: "i64", max_len: 8, nullable: !not_null };
            return 0;
        }
    } else if b0 == 86 {
        if starts_with(sql_type, "VARCHAR(") {
            let n, ok = schema_sqltype_core::parse_paren_len_at(sql_type, 8);
            if !ok || n <= 0 || n > 65535 {
                out = ColumnType { .. };
                return 1;
            }
            out = ColumnType { k_type: "const u8[:]", max_len: n, nullable: !not_null };
            return 0;
        }
    } else if b0 == 67 {
        if starts_with(sql_type, "CHAR(") {
            let n, ok = schema_sqltype_core::parse_paren_len_at(sql_type, 5);
            if !ok || n <= 0 || n > 65535 {
                out = ColumnType { .. };
                return 1;
            }
            out = ColumnType { k_type: "const u8[:]", max_len: n, nullable: !not_null };
            return 0;
        }
    } else if b0 == 83 {
        if sql_type == "SMALLINT" {
            out = ColumnType { k_type: "i16", max_len: 2, nullable: !not_null };
            return 0;
        }
    } else if b0 == 70 || b0 == 82 {
        if sql_type == "FLOAT" || sql_type == "REAL" {
            out = ColumnType { k_type: "f32", max_len: 4, nullable: !not_null };
            return 0;
        }
    } else if b0 == 68 {
        if sql_type == "DOUBLE" || sql_type == "DOUBLE PRECISION" {
            out = ColumnType { k_type: "f64", max_len: 8, nullable: !not_null };
            return 0;
        }
    } else if b0 == 85 {
        if sql_type == "UUID" {
            out = ColumnType { k_type: "u8[16]", max_len: 16, nullable: !not_null };
            return 0;
        }
    } else if b0 == 74 {
        if sql_type == "JSON" || sql_type == "JSONB" {
            out = ColumnType { k_type: "const u8[:]", max_len: 0, nullable: !not_null };
            return 0;
        }
    }
    out = ColumnType { .. };
    return 2;
}

inline fn is_supported_sql_type(sql_type: const u8[:]) -> bool {
    var tmp = ColumnType { .. };
    return map_column(sql_type, false, tmp) == 0;
}

inline fn is_numeric_type(k_type: const u8[:]) -> bool {
    return k_type == "i16" || k_type == "i32" || k_type == "i64" || k_type == "f32" || k_type == "f64";
}

inline fn k_to_sql_type(k_type: const u8[:], max_len: i64) -> const u8[:] {
    if k_type == "i64" { return "BIGINT"; }
    if k_type == "i32" { return "INT4"; }
    if k_type == "i16" { return "SMALLINT"; }
    if k_type == "bool" { return "BOOLEAN"; }
    if k_type == "f32" { return "REAL"; }
    if k_type == "f64" { return "DOUBLE PRECISION"; }
    if k_type == "u8[16]" { return "UUID"; }
    if k_type == "u8[>..]" { return "BYTEA"; }
    if k_type == "const u8[:]" {
        if max_len > 0 { return "VARCHAR"; }
        return "TEXT";
    }
    return "";
}

inline fn column_is_variable_length(ct: ColumnType) -> bool {
    return ct.k_type[..] == "const u8[:]" || ct.k_type[..] == "u8[>..]";
}
