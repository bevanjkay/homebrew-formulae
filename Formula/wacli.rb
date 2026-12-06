class Wacli < Formula
  desc "WhatsApp CLI built on whatsmeow"
  homepage "https://github.com/openclaw/wacli"
  url "https://github.com/openclaw/wacli/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "ca8ba520250af5f81c00a62f0ba6ee2eae5f721d28ed6b383f21d2ec4d489e40"
  license "MIT"
  head "https://github.com/openclaw/wacli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "cd89d1b9116de50be85d7d1cdc4874f7077d87bf98f23591f5121841fbf608f4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "db4de9cb580b24d6b2f970bcb6051f642c9b478c860c517b258579b5625dae12"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7a75f4d0051d4ddca834318a11cd2af2498277e50e5c0d3db65fbc60541ad77a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d27e5897219924a0e4e29af2accede006f559757ade2988ae8485306c5009eee"
    sha256 cellar: :any,                 arm64_linux:       "47abca8d75f45cc2cc135980ed7dbdf5055beb1e32aab63d8d9e5e133397c582"
    sha256 cellar: :any,                 x86_64_linux:      "7fa4821e82c24c8b04fd22cd8845239e567c16107e86ddd539fb9da4a2a7eead"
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
