namespace schema_sqltype_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn parse_paren_len(s: const u8[:]) -> i64, bool {
    if !starts_with(s, "VARCHAR(") || !ends_with(s, ")") {
        return 0, false;
    }
    let inner = _k_sub(s[..], 8, s.len - 1);
    if inner.len == 0 || inner.len > 6 {
        return 0, false;
    }
    var acc: i64 = 0;
    for i in inner.len {
        if inner[i] < 48 || inner[i] > 57 { return 0, false; }
        acc = acc * 10 + (inner[i] as i64 - 48);
    }
    return acc, true;
}
