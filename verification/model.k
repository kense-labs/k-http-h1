import std;
import http_h1 from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 216 { let n = i % 6; let actual = i / 6 % 6; let cap = i / 36; let s = str("POST / HTTP/1.1\r\nContent-Length: ", n, "\r\n\r\n", "abcde"[..actual]);
        var m = http_h1::Message { .. }; let ok = http_h1::parse_message(s, cap, m);
        law(i, n <= actual && n <= cap, ok, if ok { m.end - m.offset == n && s.len - m.end == actual - n } else { m.offset == 0 && m.end == 0 }); }
}
