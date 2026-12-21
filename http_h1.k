namespace http_h1;

import std;

let LOWER_LUT: u8[256] = [
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31,
    32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63,
    64, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 91, 92, 93, 94, 95,
    96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127,
    128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159,
    160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191,
    192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223,
    224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255,
];
let TCHAR_LUT: u8[256] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 1, 0, 1, 1, 1, 1, 1, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0,
    0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
];

struct Header { name: u8[..63] = "", value: u8[..511] = "" }
struct Headers { items: Header[32] = [Header { .. }; 32], n: i64 = 0 }
inline fn lower(c: u8) -> u8 { return LOWER_LUT[c as i64]; }
inline fn eq_ci(a: const u8[:], b: const u8[:]) -> bool {
    if a.len != b.len { return false; }
    for j in a.len { if LOWER_LUT[a[j] as i64] != LOWER_LUT[b[j] as i64] { return false; } }
    return true;
}
inline fn lookup(h: Headers&, name: const u8[:]) -> i64 {
    for i in h.n { if eq_ci(h.items[i & 31].name[..], name) { return i; } } return -1;
}
inline fn valid_header(name: const u8[:], v: const u8[:]) -> bool {
    if name.len == 0 || name.len > 63 || v.len > 511 { return false; }
    for c in name { if TCHAR_LUT[c as i64] == 0 { return false; } }
    for c in v { if (c < 32 && c != 9) || c == 127 { return false; } }
    return true;
}
inline fn set_header(h: Headers&, name: const u8[:], v: const u8[:]) -> bool {
    if !valid_header(name, v) { return false; }
    var id = lookup(h, name); if id < 0 { if h.n >= 32 { return false; } id = h.n; h.n += 1; }
    h.items[id & 31] = Header { name, trim(v) }; return true;
}

struct Message { line: u8[..511] = "", headers: Headers = Headers { .. }, offset: i64 = 0, end: i64 = 0 }
inline fn parse_message(s: const u8[:], limit: i64, m: Message&) -> bool {
    let h = find(s, "\r\n\r\n"); if h < 0 || h > 16384 { return false; }
    var req_line = s[0..0];
    var h_names: const u8[:][32] = [s[0..0]; 32]; var h_vals: const u8[:][32] = [s[0..0]; 32];
    var hn = 0; var pos = 0; var size = 0; var cl_idx = -1;
    let head = s[0..h + 2];
    while pos < h {
        let line, rest, ok = split_once(head[pos..], "\r\n"); if !ok { return false; }
        if pos == 0 {
            if line.len > 511 || (!ends_with(line, " HTTP/1.1") && !starts_with(line, "HTTP/1.1 ")) { return false; }
            for c in line { if c < 32 || c > 126 { return false; } } req_line = line;
        } else {
            let name, v, found = split_once(line, ':');
            if !found || hn >= 32 || !valid_header(name, v) { return false; }
            for j in hn { if eq_ci(h_names[j & 31], name) { return false; } }
            if eq_ci(name, "Transfer-Encoding") { return false; }
            if eq_ci(name, "Content-Length") { cl_idx = hn; }
            let tv = trim(v);
            h_names[hn & 31] = name; h_vals[hn & 31] = tv; hn += 1;
        }
        pos += line.len + 2;
    }
    if cl_idx >= 0 {
        let value = h_vals[cl_idx & 31]; if value.len == 0 || value.len > 18 { return false; }
        for c in value { if c < '0' || c > '9' { return false; } size = size * 10 + (c as i64) - 48; }
    }
    if size > limit || size > s.len - h - 4 { return false; }
    m.line = req_line; m.headers.n = hn;
    for j in hn { let jj = j & 31; m.headers.items[jj] = Header { h_names[jj], h_vals[jj] }; }
    m.offset = h + 4; m.end = m.offset + size; return true;
}
