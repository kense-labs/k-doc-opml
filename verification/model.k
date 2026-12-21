import std;
import doc_opml from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for has_opml in 2 {
        for has_body in 2 {
            for text_mode in 3 {
                for has_url in 2 {
                    var s = str("");
                    if has_opml == 1 { s.append("<opml>"); }
                    if has_body == 1 { s.append("<body>"); }
                    s.append("<outline");
                    if text_mode == 1 {
                        s.append(" text=\"Feed\"");
                    } else if text_mode == 2 {
                        s.append(" text=\"\"");
                    }
                    if has_url == 1 { s.append(" xmlUrl=\"https://x\""); }
                    s.append("/>");
                    if has_body == 1 { s.append("</body>"); }
                    if has_opml == 1 { s.append("</opml>"); }
                    let expected = has_opml == 1 && has_body == 1 && text_mode == 1;
                    var out = doc_opml::OpmlFeed { .. };
                    let rc = doc_opml::read_outline(s[..], out);
                    let actual = rc == 0;
                    let post = if expected { out.count == 1 && out.items[0].text[..] == "Feed" } else { out.count == 0 && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
    var built = doc_opml::OpmlFeed { .. };
    var rendered = str("");
    let ok_add = doc_opml::add_outline(built, "Feed", "https://x") && doc_opml::add_outline(built, "NoUrl", "");
    doc_opml::format_opml(built, rendered);
    var rt = doc_opml::OpmlFeed { .. };
    let rc_rt = doc_opml::read_outline(rendered[..], rt);
    let post_api = ok_add && rc_rt == 0
        && doc_opml::find_outline(rt, "Feed") == 0
        && doc_opml::count_with_url(rt) == 1;
    law(idx, true, rc_rt == 0, post_api);
}
