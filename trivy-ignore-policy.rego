# npm vendors tar ^7.5.22 inside its own node_modules and ships it unpatched. Even npm 12.2.3
# still requires tar ^7.5.22, while the fixes only land in tar 8.x, and new tar CVEs keep
# appearing, so an ignore list by CVE id broke the build again with every new advisory.
# The findings are reachable only when npm itself extracts a hostile tarball; the pipelines
# install lockfile-pinned packages.
#
# Scoped to HIGH, so a CRITICAL tar finding still fails the build. The expiry keeps it honest:
# after the date every finding comes back and fails the job. Check npm's tar dependency then:
# still ^7 means push the date out, ^8 means delete this policy.
package trivy

import rego.v1

default ignore := false

ignore if {
	input.PkgName == "tar"
	input.PkgPath == "usr/local/lib/node_modules/npm/node_modules/tar/package.json"
	input.Severity == "HIGH"
	time.now_ns() < time.parse_rfc3339_ns("2027-01-31T00:00:00Z")
}
