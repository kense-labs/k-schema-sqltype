import std;
import schema_sqltype from "..";

fn main() {
    var ct = schema_sqltype::ColumnType { .. };
    assert(schema_sqltype::map_column("BIGINT", true, ct) == 0 && ct.k_type[..] == "i64" && !ct.nullable);
    assert(schema_sqltype::map_column("VARCHAR(255)", false, ct) == 0 && ct.max_len == 255 && ct.nullable);

    let rc_v = schema_sqltype::map_column("VARCHAR(0)", true, ct);
    assert(rc_v == 1 && schema_sqltype::sqltype_diagnostic(rc_v) == "invalid_varchar_length");

    assert(schema_sqltype::map_column("XML", false, ct) == 2);
    assert(schema_sqltype::map_column("BOOLEAN", true, ct) == 0 && ct.k_type[..] == "bool");
    assert(schema_sqltype::map_column("TEXT", false, ct) == 0 && ct.k_type[..] == "const u8[:]");
    assert(schema_sqltype::map_column("BYTEA", true, ct) == 0 && ct.k_type[..] == "u8[>..]");
    assert(schema_sqltype::map_column("VARCHAR(12", true, ct) == 1);
    assert(schema_sqltype::map_column("VARCHAR()", true, ct) == 1);
    assert(schema_sqltype::sqltype_diagnostic(0) == "ok");
    assert(schema_sqltype::sqltype_diagnostic(2) == "unsupported_sql_type");

    assert(schema_sqltype::map_column("SMALLINT", true, ct) == 0 && ct.k_type[..] == "i16" && ct.max_len == 2);
    assert(schema_sqltype::map_column("INT4", true, ct) == 0 && ct.k_type[..] == "i32" && ct.max_len == 4);
    assert(schema_sqltype::map_column("REAL", false, ct) == 0 && ct.k_type[..] == "f32");
    assert(schema_sqltype::map_column("DOUBLE PRECISION", true, ct) == 0 && ct.k_type[..] == "f64");
    assert(schema_sqltype::map_column("UUID", true, ct) == 0 && ct.k_type[..] == "u8[16]" && ct.max_len == 16);
    assert(schema_sqltype::map_column("TIMESTAMP", false, ct) == 0 && ct.k_type[..] == "i64");
    assert(schema_sqltype::map_column("JSONB", false, ct) == 0 && ct.k_type[..] == "const u8[:]");
    assert(schema_sqltype::map_column("CHAR(16)", true, ct) == 0 && ct.max_len == 16);
    assert(schema_sqltype::map_column("CHAR(0)", true, ct) == 1);

    assert(schema_sqltype::is_supported_sql_type("UUID"));
    assert(!schema_sqltype::is_supported_sql_type("MONEY"));
    assert(schema_sqltype::is_numeric_type("i64"));
    assert(schema_sqltype::is_numeric_type("f64"));
    assert(!schema_sqltype::is_numeric_type("bool"));
    assert(schema_sqltype::k_to_sql_type("i64", 8) == "BIGINT");
    assert(schema_sqltype::k_to_sql_type("const u8[:]", 0) == "TEXT");
    assert(schema_sqltype::k_to_sql_type("const u8[:]", 64) == "VARCHAR");
    assert(schema_sqltype::k_to_sql_type("unknown", 0) == "");
    assert(schema_sqltype::map_column("TEXT", false, ct) == 0 && schema_sqltype::column_is_variable_length(ct));
    assert(schema_sqltype::map_column("BIGINT", true, ct) == 0 && !schema_sqltype::column_is_variable_length(ct));
    print("E2E OK");
}
