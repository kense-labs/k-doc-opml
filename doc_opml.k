namespace doc_opml;

import std;
import .internal.doc_opml_core;

struct OutlineItem {
    text: u8[..47] = "",
    url:  u8[..63] = "",
}

struct OpmlFeed {
    items: OutlineItem[16] = [OutlineItem { .. }; 16],
    count: i64             = 0,
}

fn opml_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_opml_body"; }
    if rc == 2 { return "missing_outline_text"; }
    return "unclosed_tag";
}

fn read_outline(src: const u8[:], out: OpmlFeed&) -> i64 {
    var next = OpmlFeed { .. };
    let b_start = find(src, "<body>");
    let b_end = find(src, "</body>");
    if find(src, "<opml") < 0 || b_start < 0 || b_end < b_start + 6 {
        return 1;
    }
    let body = doc_opml_core::_k_sub(src[..], b_start + 6, b_end);
    var p: i64 = 0;
    while p < body.len {
        let rel = doc_opml_core::_k_find(doc_opml_core::_k_sub(body, p, body.len), "<outline");
        if rel < 0 {
            break;
        }
        let st = p + rel;
        let close = doc_opml_core::_k_find1(doc_opml_core::_k_sub(body, st, body.len), 62);
        if close < 0 {
            return 3;
        }
        let tag = doc_opml_core::_k_sub(body, st, st + close + 1);
        let ts, te, ok_t = doc_opml_core::extract_attr(tag, "text=\"");
        if !ok_t || te <= ts {
            return 2;
        }
        if te - ts > 47 {
            return 2;
        }
        var url: u8[..63] = "";
        let us, ue, ok_u = doc_opml_core::extract_attr(tag, "xmlUrl=\"");
        if ok_u && ue - us <= 63 {
            url = doc_opml_core::_k_sub(tag[..], us, ue);
        }
        if next.count < 16 {
            next.items[(next.count) & 15] = OutlineItem { text: doc_opml_core::_k_sub(tag[..], ts, te), url: url[..] };
            next.count += 1;
        }
        p = st + close + 1;
    }
    out = next;
    return 0;
}
