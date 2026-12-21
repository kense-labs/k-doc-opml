import std;
import doc_opml from "..";

fn main() {
    var feed = doc_opml::OpmlFeed { .. };
    let xml = "<opml version=\"2.0\"><body><outline text=\"News\" xmlUrl=\"https://a.test/rss\"/><outline text=\"Tech\"/></body></opml>";
    assert(doc_opml::read_outline(xml, feed) == 0 && feed.count == 2);
    assert(feed.items[0].text[..] == "News" && feed.items[0].url[..] == "https://a.test/rss");
    assert(feed.items[1].text[..] == "Tech" && feed.items[1].url[..] == "");

    let rc_no_t = doc_opml::read_outline("<opml><body><outline xmlUrl=\"x\"/></body></opml>", feed);
    assert(rc_no_t == 2 && doc_opml::opml_diagnostic(rc_no_t) == "missing_outline_text");
    assert(feed.count == 2);

    // Missing body, trailing text after outline, unclosed tag, long text, unclosed attr & diagnostic
    var f2 = doc_opml::OpmlFeed { .. };
    assert(doc_opml::read_outline("<bad/>", f2) == 1);
    assert(doc_opml::read_outline("<opml><body><outline text=\"A\"/> tail</body></opml>", f2) == 0 && f2.count == 1);
    assert(doc_opml::read_outline("<opml><body><outline text=\"A\"</body></opml>", f2) == 3);
    assert(doc_opml::read_outline("<opml><body><outline text=\"01234567890123456789012345678901234567890123456789\"/></body></opml>", f2) == 2);
    assert(doc_opml::read_outline("<opml><body><outline text=\"unclosed/></body></opml>", f2) == 2);
    assert(doc_opml::opml_diagnostic(3) == "unclosed_tag");
    assert(doc_opml::find_outline(feed, "News") == 0 && doc_opml::find_outline(feed, "Missing") == -1);
    assert(doc_opml::count_with_url(feed) == 1);
    var built = doc_opml::OpmlFeed { .. };
    assert(doc_opml::add_outline(built, "News", "https://a.test/rss"));
    assert(doc_opml::add_outline(built, "Tech", ""));
    assert(!doc_opml::add_outline(built, "", ""));
    var rendered = str("");
    doc_opml::format_opml(built, rendered);
    assert(rendered == xml);
    print("E2E OK");
}
