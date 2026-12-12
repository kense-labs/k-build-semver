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
