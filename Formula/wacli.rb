class Wacli < Formula
  desc "WhatsApp CLI built on whatsmeow"
  homepage "https://github.com/openclaw/wacli"
  url "https://github.com/openclaw/wacli/archive/refs/tags/v0.28.0.tar.gz"
  sha256 "5eae610a6f9b5200af4ee0186953ca6a4e26baf09e10371699a1074bbbbfb835"
  license "MIT"
  head "https://github.com/openclaw/wacli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "7769295541e959fdcda5e2a389f3e715b35ded02899190548ff446bd2940bb5b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf28af1584cf93e795f566e8f7ea4551345fea0a6d6dda20fa3f3b9e9161159d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2bb4aaef53575ef44d54cc0678b86714bf0a995a646386a08b15b9a2af8fcdcc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd106e294ff9bdd329410bb81ac783de553edb7b575156b1243de46aeef468d9"
    sha256 cellar: :any,                 arm64_linux:       "31ed6f17640081ea70ebccec7c45d5efdba31d23de00ee1c2c4b1139e1152fb3"
    sha256 cellar: :any,                 x86_64_linux:      "062ba421fa09c210f7baa38b72ffd416f4107238a27b6fd65adf3c11436915b1"
  end

  depends_on "go" => :build

  def install
    # go-sqlite3 needs cgo, and GCC 15+ with glibc 2.42+ treats missing-braces
    # in Go's runtime/cgo as an error.
    ENV["CGO_ENABLED"] = "1"
    ENV.append "CGO_CFLAGS", "-Wno-error=missing-braces"

    # Setting main.version alone is the source-build path upstream supports;
    # main.releaseLinkerSetting is only for official release artifacts and makes
    # the binary report "invalid-release-linker-version" if it disagrees.
    system "go", "build",
           *std_go_args(ldflags: "-X main.version=#{version}", tags: "sqlite_fts5"),
           "./cmd/wacli"

    generate_completions_from_executable(bin/"wacli", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wacli --version")

    # Confirms the sqlite_fts5 build tag took effect; without it search silently
    # degrades to LIKE.
    assert_match(/FTS5\s+true/, shell_output("#{bin}/wacli doctor"))
  end
end
