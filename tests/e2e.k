import std;
import build_semver from "..";

fn main() {
    assert(build_semver::compare("1.0.0-rc.1", "1.0.0") == -1 && build_semver::compare("1.0.0", "1.0.0+build") == 0 && build_semver::compare("1.0.0-rc.1", "1.0.0-rc.2") == -1); assert(!build_semver::valid("01.0.0") && !build_semver::valid("1.0.0-a..b")); assert(build_semver::matches(">=1.2.0", "1.3.0"));
    var out = str("saved");
    let versions = ["v1.28.0+k3s1", "1.28", " v001.028.00 ", "v1.29.0-rc.1"];
    for i in versions.len { let x = versions[i];
        assert(build_semver::parse_tolerant(x, out));
        assert(build_semver::matches(">=1.28.0", out));
        assert(build_semver::compare_tolerant(x, "1.28.0") >= 0);
    }
    assert(!build_semver::parse_tolerant("v1.28.0-01", out) && out == "1.29.0-rc.1");
    assert(build_semver::compare_tolerant("v1.28.0", "v1.28.0") == -2);
    assert(build_semver::compare_tolerant("v1.28.0-rc.2", "1.28.0") == -1);
    assert(build_semver::compare_tolerant("v1.28.0+k3s2", "1.28.0") == 0);
    assert(build_semver::valid("18446744073709551616.0.0"));
    // golang.org/x/mod semver & module path escaping checks.
    assert(build_semver::mod_semver_valid("v1.37.4+k3s1") && !build_semver::mod_semver_valid("1.37.4"));
    var canon = str(""); var mm = str("");
    assert(build_semver::mod_semver_canonical("v1.37+k3s1", canon) && canon[..] == "v1.37.0");
    assert(build_semver::mod_semver_major_minor("v1.37.4-rc.1+k3s1", mm) && mm[..] == "v1.37");
    assert(build_semver::mod_semver_compare("bad", "v0.0.1") == -1 && build_semver::mod_semver_compare("v1.2+a", "v1.2.0+b") == 0);
    var esc = str(""); var unesc = str("");
    assert(build_semver::mod_escape_path("github.com/Microsoft/hcsshim", esc) && esc[..] == "github.com/!microsoft/hcsshim");
    assert(build_semver::mod_unescape_path(esc, unesc) && unesc[..] == "github.com/Microsoft/hcsshim");
    assert(!build_semver::mod_unescape_path("github.com/!Microsoft/x", unesc) && !build_semver::mod_unescape_path("a!", unesc));
    assert(build_semver::matches("1.28.0", "1.28.0") && build_semver::parse_tolerant("\xe2\x81\x9f1.2.3\xe2\x80\x80", out) && out[..] == "1.2.3");
    print("E2E OK");
}
