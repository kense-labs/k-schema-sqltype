namespace schema_sqltype_core;

import std;

inline fn parse_paren_len_at(s: const u8[:], prefix_len: i64) -> i64, bool {
    if s.len <= prefix_len + 1 || s[s.len - 1] != 41 {
        return 0, false;
    }
    let digits = s.len - 1 - prefix_len;
    if digits <= 0 || digits > 6 {
        return 0, false;
    }
    var acc: i64 = 0;
    var i = prefix_len;
    let end = s.len - 1;
    while i < end {
        let ch = s[i];
        if ch < 48 || ch > 57 { return 0, false; }
        acc = acc * 10 + (ch as i64 - 48);
        i += 1;
    }
    return acc, true;
}

inline fn parse_paren_len(s: const u8[:]) -> i64, bool {
    if !starts_with(s, "VARCHAR(") {
        return 0, false;
    }
    return parse_paren_len_at(s, 8);
}
