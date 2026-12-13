namespace build_semver;

import std;

fn numeric(s: const u8[:]) -> bool { if s.len == 0 { return false; } for c in s { if !ascii::is_digit(c) { return false; } } return true; }
fn labels(s: const u8[:], pre: bool) -> bool {
    if s.len == 0 { return false; }
    for x in split(s, '.') { if x.len == 0 || (pre && x.len > 1 && x[0] == '0' && numeric(x)) { return false; }
        for c in x { if !ascii::is_alnum(c) && c != '-' { return false; } } } return true;
}
fn valid(s: const u8[:]) -> bool {
    let body, build, b = split_once(s, '+'); if b && !labels(build, false) { return false; }
    let core, pre, p = split_once(body, '-'); if p && !labels(pre, true) { return false; }
    let parts = split(core, '.'); if parts.len != 3 { return false; }
    for x in parts { if !numeric(x) || (x.len > 1 && x[0] == '0') { return false; } }
    return true;
}
fn compare_part(a: const u8[:], b: const u8[:]) -> i64 {
    let x = numeric(a); let y = numeric(b); if x != y { return if x { -1 } else { 1 }; }
    if x { if a.len < b.len { return -1; } if a.len > b.len { return 1; } }
    for i in min(a.len, b.len) { if a[i] != b[i] { return if a[i] < b[i] { -1 } else { 1 }; } }
    return sign(a.len - b.len);
}
fn compare(a: const u8[:], b: const u8[:]) -> i64 {
    if !valid(a) || !valid(b) { return -2; }
    let u, ba, ha = split_once(a, '+'); let v, bb, hb = split_once(b, '+');
    let ca, pa, x = split_once(u, '-'); let cb, pb, y = split_once(v, '-');
    let f = split(ca, '.'); let g = split(cb, '.');
    for i in 3 { let c = compare_part(f[i], g[i]); if c != 0 { return c; } }
    if x != y { return if x { -1 } else { 1 }; }
    let p = split(pa, '.'); let q = split(pb, '.'); for i in min(p.len, q.len) { let c = compare_part(p[i], q[i]); if c != 0 { return c; } }
    return sign(p.len - q.len);
}
fn matches(rule: const u8[:], v: const u8[:]) -> bool {
    for op in [">=", "<=", ">", "<", "="] { if starts_with(rule, op) {
        let c = compare(v, rule[op.len..]); if c == -2 { return false; }
        return (c == 0 && contains(op, '=')) || (c > 0 && op[0] == '>') || (c < 0 && op[0] == '<');
    } }
    return compare(v, rule) == 0;
}

// Unicode White_Space at the start of a UTF-8 byte slice.
fn space_width(s: const u8[:]) -> i64 {
    if s.len == 0 { return 0; }
    if s[0] == 32 || (s[0] >= 9 && s[0] <= 13) { return 1; }
    if s.len < 2 { return 0; }
    if s[0] == 194 && (s[1] == 133 || s[1] == 160) { return 2; }
    if s.len < 3 { return 0; }
    if s[0] == 225 && s[1] == 154 && s[2] == 128 { return 3; }
    if s[0] == 227 && s[1] == 128 && s[2] == 128 { return 3; }
    if s[0] == 226 {
        if s[1] == 129 && s[2] == 159 { return 3; }
        if s[1] == 128 && ((s[2] >= 128 && s[2] <= 138) || s[2] == 168 || s[2] == 169 || s[2] == 175) { return 3; }
    }
    return 0;
}
fn fits_component(x: const u8[:]) -> bool {
    return compare_part(x, "18446744073709551615") <= 0;
}
fn bounded_version(s: const u8[:]) -> bool {
    if !valid(s) { return false; }
    let body, metadata, has_metadata = split_once(s, '+');
    let core, pre, has_pre = split_once(body, '-');
    for part in split(core, '.') { if !fits_component(part) { return false; } }
    if has_pre { for part in split(pre, '.') { if numeric(part) && !fits_component(part) { return false; } } }
    return true;
}
fn parse_tolerant(s: const u8[:], out: u8[>..]&) -> bool {
    var start = 0;
    var end = 0;
    var i = 0;
    while i < s.len {
        let width = space_width(s[i..]);
        if width == 0 { i += 1; end = i; }
        else { i += width; if end == 0 { start = i; } }
    }
    if start >= end { return false; }
    if s[start] == 'v' { start += 1; }
    var result = str("");
    for j in 3 {
        if j > 0 { result.push('.'); }
        if start == end { return false; }
        var next = start;
        while next < end && ascii::is_digit(s[next]) { next += 1; }
        if next == start && (j < 2 || end - start < 2) { return false; }
        while start < next && s[start] == '0' { start += 1; }
        if start == next { result.push('0'); }
        else { result.append(s[start..next]); }
        if j == 2 { result.append(s[next..end]); break; }
        if next == end {
            result.append(".0");
            if j == 0 { result.append(".0"); }
            break;
        }
        if s[next] != '.' { return false; }
        start = next + 1;
    }
    if !bounded_version(result) { return false; }
    out.clear(); out.append(result); return true;
}
fn compare_tolerant(version: const u8[:], minimum: const u8[:]) -> i64 {
    var normalized = str("");
    if !bounded_version(minimum) || !parse_tolerant(version, normalized) { return -2; }
    return compare(normalized, minimum);
}

// golang.org/x/mod/semver (mandatory 'v' prefix, short vM / vM.m expansion, +build stripped in Canonical)
// and golang.org/x/mod/module path case-escaping ('A'..'Z' <-> '!a'..'z').
fn mod_semver_parse(v: const u8[:], major: u8[>..]&, minor: u8[>..]&, patch: u8[>..]&, pre: u8[>..]&) -> bool {
    if v.len < 2 || v[0] != 'v' { return false; }
    let body, build, hb = split_once(v[1..], '+');
    if hb && !labels(build, false) { return false; }
    let core, pr, hp = split_once(body, '-');
    if hp && !labels(pr, true) { return false; }
    let parts = split(core, '.');
    if parts.len < 1 || parts.len > 3 { return false; }
    if hp && parts.len != 3 { return false; }
    for x in parts { if !numeric(x) || (x.len > 1 && x[0] == '0') { return false; } }
    major.clear(); major.append(parts[0]);
    minor.clear(); minor.append(if parts.len >= 2 { parts[1] } else { "0" });
    patch.clear(); patch.append(if parts.len >= 3 { parts[2] } else { "0" });
    pre.clear(); if hp { pre.append(pr); }
    return true;
}
fn mod_semver_valid(v: const u8[:]) -> bool {
    var a = str(""); var b = str(""); var c = str(""); var p = str("");
    return mod_semver_parse(v, a, b, c, p);
}
fn mod_semver_canonical(v: const u8[:], out: u8[>..]&) -> bool {
    var maj = str(""); var min_s = str(""); var pat = str(""); var pre = str("");
    if !mod_semver_parse(v, maj, min_s, pat, pre) { return false; }
    var res = str("v", maj, ".", min_s, ".", pat);
    if pre.len > 0 { res.push('-'); res.append(pre); }
    out.clear(); out.append(res);
    return true;
}
fn mod_semver_major_minor(v: const u8[:], out: u8[>..]&) -> bool {
    var maj = str(""); var min_s = str(""); var pat = str(""); var pre = str("");
    if !mod_semver_parse(v, maj, min_s, pat, pre) { return false; }
    var res = str("v", maj, ".", min_s);
    out.clear(); out.append(res);
    return true;
}
fn mod_semver_compare(a: const u8[:], b: const u8[:]) -> i64 {
    var ca = str(""); var cb = str("");
    let va = mod_semver_canonical(a, ca);
    let vb = mod_semver_canonical(b, cb);
    if !va && !vb { return 0; }
    if !va { return -1; }
    if !vb { return 1; }
    return compare(ca[1..], cb[1..]);
}
fn mod_escape_path(path: const u8[:], out: u8[>..]&) -> bool {
    if path.len == 0 || path.len > 512 { return false; }
    var res = str("");
    for c in path {
        if c < 33 || c >= 127 || c == '!' { return false; }
        if c >= 'A' && c <= 'Z' { res.push('!'); res.push(c + 32); }
        else { res.push(c); }
    }
    out.clear(); out.append(res);
    return true;
}
fn mod_unescape_path(escaped: const u8[:], out: u8[>..]&) -> bool {
    if escaped.len == 0 || escaped.len > 1024 { return false; }
    var res = str("");
    var i = 0;
    while i < escaped.len {
        let c = escaped[i];
        if c < 33 || c >= 127 || (c >= 'A' && c <= 'Z') { return false; }
        if c == '!' {
            if i + 1 >= escaped.len { return false; }
            let nxt = escaped[i + 1];
            if nxt < 'a' || nxt > 'z' { return false; }
            res.push(nxt - 32);
            i += 2;
        } else {
            res.push(c);
            i += 1;
        }
    }
    out.clear(); out.append(res);
    return true;
}
