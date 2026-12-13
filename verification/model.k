import std;
import build_semver from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let v = ["1.0.0-alpha", "1.0.0-alpha.1", "1.0.0-alpha.beta", "1.0.0-beta", "1.0.0-beta.2", "1.0.0-beta.11", "1.0.0-rc.1", "1.0.0", "2.0.0", "10.0.0"];
    for i in 100 { let x = i / 10; let y = i % 10; let c = build_semver::compare(v[x], v[y]); law(i, x < y, c < 0, c == sign(x - y)); }
    let inputs = ["v1.2.3", "1.2.0-alpha", "1.2.00", "\t1.2.3 ", "01.02.03", "00.0.03", "000.0.03", "1.2", "1", "v1.28.0+k3s1", "v1.28.0-rc.1+k3s1", "　v01.028 ", "1.29.0-alpha", "1.28.-rc", "18446744073709551615", "1.28.0-18446744073709551615", "1.28.0+18446744073709551616", "1.0+abc", "1.0-rc.1", "", "v", "V1", "vv1.28.0", "1.", "1..28", "1.28.", "1.28.0.0", "v 1.28", "1.28.0-01", "1.28.0+", "1.28.0+abc..b", "18446744073709551616", "0.18446744073709551616", "1.2.18446744073709551616", "1.28.0-18446744073709551616", "1.28.0-β", "  "];
    let canonical = ["1.2.3", "1.2.0-alpha", "1.2.0", "1.2.3", "1.2.3", "0.0.3", "0.0.3", "1.2.0", "1.0.0", "1.28.0+k3s1", "1.28.0-rc.1+k3s1", "1.28.0", "1.29.0-alpha", "1.28.0-rc", "18446744073709551615.0.0", "1.28.0-18446744073709551615", "1.28.0+18446744073709551616", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", ""];
    let order = [-1, -1, -1, -1, -1, -1, -1, -1, -1, 0, -1, 0, 1, -1, 1, -1, 0, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2, -2];
    for i in inputs.len {
        var out = str("unchanged");
        let ok = build_semver::parse_tolerant(inputs[i], out);
        let c = build_semver::compare_tolerant(inputs[i], "1.28.0");
        let stable = if ok { out == canonical[i] } else { out == "unchanged" };
        law(100 + i, order[i] >= 0, c >= 0, stable && ok == (order[i] != -2) && c == order[i]);
    }

    var idx = 137;
    // 137..168 (32): golang.org/x/mod semver valid/canonical/major_minor.
    let mv_in = [
        "v1", "v1.2", "v1.2.3", "v1.2.3-rc.1", "v1.2.3+k3s1", "v1.2.3-rc.1+k3s1", "v0", "v0.0.0",
        "v1+build", "v1.2+build", "v10.20.30-alpha.1", "v2.0.0-0", "v1.37.4+k3s1", "v0.9.1-0.20260710", "v3.7.0", "v22.7.0",
        "1.2.3", "", "v", "V1.2.3", "v01.2.3", "v1.02.3", "v1.2.03", "v1.",
        "v1..2", "v1.2.3.4", "v1.2-rc.1", "v1-alpha", "v1.2.3-", "v1.2.3+", "v1.2.3-01", "v1.2.3+a..b",
    ];
    let mv_canon = [
        "v1.0.0", "v1.2.0", "v1.2.3", "v1.2.3-rc.1", "v1.2.3", "v1.2.3-rc.1", "v0.0.0", "v0.0.0",
        "v1.0.0", "v1.2.0", "v10.20.30-alpha.1", "v2.0.0-0", "v1.37.4", "v0.9.1-0.20260710", "v3.7.0", "v22.7.0",
    ];
    let mv_mm = [
        "v1.0", "v1.2", "v1.2", "v1.2", "v1.2", "v1.2", "v0.0", "v0.0",
        "v1.0", "v1.2", "v10.20", "v2.0", "v1.37", "v0.9", "v3.7", "v22.7",
    ];
    for i in 32 {
        var c = str("keep"); var mm = str("keep");
        let ok = build_semver::mod_semver_valid(mv_in[i]);
        let cok = build_semver::mod_semver_canonical(mv_in[i], c);
        let mok = build_semver::mod_semver_major_minor(mv_in[i], mm);
        let want = i < 16;
        let post = if want { cok && mok && c[..] == mv_canon[i] && mm[..] == mv_mm[i] }
            else { !cok && !mok && c[..] == "keep" && mm[..] == "keep" };
        law(idx, want, ok, post); idx += 1;
    }

    // 169..184 (16): mod_semver_compare total order (invalid < valid, +build ignored).
    let cmp_v = ["invalid", "v0.9.0-rc.1", "v0.9.0+k3s1", "v1.37.4"];
    for a in 4 { for b in 4 {
        let got = build_semver::mod_semver_compare(cmp_v[a], cmp_v[b]);
        let want = sign(a - b);
        law(idx, want < 0, got < 0, got == want); idx += 1;
    } }

    // 185..216 (32): mod_escape_path & mod_unescape_path round-trip and rejection.
    let paths = [
        "github.com/k3s-io/k3s", "github.com/Microsoft/hcsshim", "github.com/Mirantis/cri-dockerd", "github.com/BurntSushi/toml",
        "ABC/XYZ", "a/b/c", "k8s.io/API", "v1/Z",
        "", "bad!bang", "bad space", "tab\tx", "ctrl\x01", "a!b", " ", "x\n",
    ];
    let esc_want = [
        "github.com/k3s-io/k3s", "github.com/!microsoft/hcsshim", "github.com/!mirantis/cri-dockerd", "github.com/!burnt!sushi/toml",
        "!a!b!c/!x!y!z", "a/b/c", "k8s.io/!a!p!i", "v1/!z",
    ];
    for i in 16 {
        var e = str("keep"); var u = str("keep");
        let ok = build_semver::mod_escape_path(paths[i], e);
        let want = i < 8;
        let post = if want { e[..] == esc_want[i] && build_semver::mod_unescape_path(e, u) && u[..] == paths[i] } else { e[..] == "keep" };
        law(idx, want, ok, post); idx += 1;
    }
    let bad_esc = [
        "github.com/!microsoft/hcsshim", "!a!b", "k8s.io/v1", "a/!z",
        "github.com/!a!p!i", "plain", "!x", "x/!y/z",
        "", "HasUpper", "trailing!", "!A", "!1", "!!", "bad space", "ctrl\x01",
    ];
    for i in 16 {
        var u = str("keep");
        let ok = build_semver::mod_unescape_path(bad_esc[i], u);
        let want = i < 8;
        var re = str("");
        let post = if want { build_semver::mod_escape_path(u, re) && re[..] == bad_esc[i] } else { u[..] == "keep" };
        law(idx, want, ok, post); idx += 1;
    }
}
