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

inline fn opml_diagnostic(rc: i64) -> const u8[:] {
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
    for i in next.count {
        out.items[i & 15] = next.items[i & 15];
    }
    out.count = next.count;
    return 0;
}

inline fn find_outline(feed: OpmlFeed&, text: const u8[:]) -> i64 {
    for i in feed.count {
        if feed.items[i & 15].text[..] == text {
            return i;
        }
    }
    return -1;
}

inline fn count_with_url(feed: OpmlFeed&) -> i64 {
    var n: i64 = 0;
    for i in feed.count {
        if feed.items[i & 15].url.len > 0 {
            n += 1;
        }
    }
    return n;
}

inline fn add_outline(feed: OpmlFeed&, text: const u8[:], url: const u8[:]) -> bool {
    if feed.count >= 16 || text.len == 0 || text.len > 47 || url.len > 63 {
        return false;
    }
    feed.items[feed.count & 15] = OutlineItem { text: text, url: url };
    feed.count += 1;
    return true;
}

fn format_opml(feed: OpmlFeed&, out: u8[>..]&) {
    out.clear();
    out.append("<opml version=\"2.0\"><body>");
    for i in feed.count {
        let it = feed.items[i & 15];
        out.append("<outline text=\"");
        out.append(it.text[..]);
        out.push(34);
        if it.url.len > 0 {
            out.append(" xmlUrl=\"");
            out.append(it.url[..]);
            out.push(34);
        }
        out.append("/>");
    }
    out.append("</body></opml>");
}
