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
}
