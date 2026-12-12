import std;
import build_semver from "..";

fn main() {
    assert(build_semver::compare("1.0.0-rc.1", "1.0.0") == -1 && build_semver::compare("1.0.0", "1.0.0+build") == 0); assert(!build_semver::valid("01.0.0") && !build_semver::valid("1.0.0-a..b")); assert(build_semver::matches(">=1.2.0", "1.3.0"));
    print("E2E OK");
}
