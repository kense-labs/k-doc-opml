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
    print("E2E OK");
}
