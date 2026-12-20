namespace doc_opml_core;

import std;

fn extract_attr(tag: const u8[:], name_eq_quote: const u8[:]) -> i64, i64, bool {
    let pos = find(tag, name_eq_quote);
    if pos < 0 {
        return 0, 0, false;
    }
    let st = pos + name_eq_quote.len;
    let rel = find(tag[st..], "\"");
    if rel < 0 {
        return 0, 0, false;
    }
    return st, st + rel, true;
}
