import std;
import build_semver from "..";

fn main() {
    assert(build_semver::compare("1.0.0-rc.1", "1.0.0") == -1 && build_semver::compare("1.0.0", "1.0.0+build") == 0); assert(!build_semver::valid("01.0.0") && !build_semver::valid("1.0.0-a..b")); assert(build_semver::matches(">=1.2.0", "1.3.0"));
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
    print("E2E OK");
}
