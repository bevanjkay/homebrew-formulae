class Wacli < Formula
  desc "WhatsApp CLI built on whatsmeow"
  homepage "https://github.com/openclaw/wacli"
  url "https://github.com/openclaw/wacli/archive/refs/tags/v0.30.2.tar.gz"
  sha256 "3a1a7b7082d3c5bec8f5f41a08aeeccd681f7add9e6d0ecb715d4c6cc5f40b26"
  license "MIT"
  head "https://github.com/openclaw/wacli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "b6878b229a2569c61a38756bd2d481ba624f23fef53f0702b2f2a52ddd280478"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "29f079090d458eb2ef5a85c55a2a682048e65bfdb901a4c2a6bc4913abcd5408"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "554e3933ef3cead9ce4645cb90220cb644be0c9315b48d0e031251e29533f31f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "73339bd9035025c207111198a47916e66d5eec32a55c354e81a23117c0ded213"
    sha256 cellar: :any,                 arm64_linux:       "e152caac09598e8768de46b3c713c16824e23f09379109abcbee542de2d7a157"
    sha256 cellar: :any,                 x86_64_linux:      "1a3cb184c6e7c905f977554b61e492f2a5f48a65308289301681556fed84a1d3"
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
