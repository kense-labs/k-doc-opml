namespace doc_opml_core;

import std;

inline fn _k_find1(s: const u8[:], c: u8) -> i64 {
    for i in s.len { if s[i] == c { return i; } }
    return -1;
}

inline fn _k_find(s: const u8[:], n: const u8[:]) -> i64 {
    if n.len == 0 { return 0; }
    let lim = s.len - n.len + 1;
    for i in 0..lim {
        let w = s[i..i + n.len];
        var ok = true;
        for j in w.len { if w[j] != n[j] { ok = false; break; } }
        if ok { return i; }
    }
    return -1;
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn extract_attr(tag: const u8[:], name_eq_quote: const u8[:]) -> i64, i64, bool {
    let pos = find(tag, name_eq_quote);
    if pos < 0 {
        return 0, 0, false;
    }
    let st = pos + name_eq_quote.len;
    let rel = find(_k_sub(tag[..], st, tag.len), "\"");
    if rel < 0 {
        return 0, 0, false;
    }
    return st, st + rel, true;
}
