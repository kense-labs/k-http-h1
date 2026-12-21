import std;
import http_h1 from "..";

fn main() {
    let s = "POST / HTTP/1.1\r\nContent-Length: 2\r\n\r\nhiGET / HTTP/1.1\r\n\r\n"; var m = http_h1::Message { .. };
    assert(http_h1::parse_message(s, 2, m) && s[m.offset..m.end] == "hi");
    assert(http_h1::parse_message(s[m.end..], 0, m) && m.line[..] == "GET / HTTP/1.1");
    assert(!http_h1::parse_message("POST / HTTP/1.1\r\nContent-Length: 2\r\nContent-Length: 0\r\n\r\nhi", 4, m));
    assert(http_h1::set_header(m.headers, "X-Test", "1") && http_h1::lookup(m.headers, "x-test") >= 0 && http_h1::lower('A') == 'a');
    print("E2E OK");
}
