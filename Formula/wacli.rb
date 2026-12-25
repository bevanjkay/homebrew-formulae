class Wacli < Formula
  desc "WhatsApp CLI built on whatsmeow"
  homepage "https://github.com/openclaw/wacli"
  url "https://github.com/openclaw/wacli/archive/refs/tags/v0.31.0.tar.gz"
  sha256 "971a4c1f2a24eee0b47415dacd6a7d621a38f9ee66fc2569cb6c93c75cbeae5e"
  license "MIT"
  head "https://github.com/openclaw/wacli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "1905d05fadfaba9a6adff01ad9918453a9d763bd6121133cf05c3a8b34b85995"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d2c6b6a3506adac408c7f84cdaa273e8ce08432d63c30ffcd32468e55196aef8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a56af5db49ab35f5524b3f40dc93400fb52b8327b03ab190c658bb34f1d7557e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "938df37f982d9b4e668a9012679c7d4ef2b2f6e32302857090c774ef5fd4b9db"
    sha256 cellar: :any,                 arm64_linux:       "a84dea8e0b01a8e3ee1972c5f94400955a42756da87cedc17d1920550ab78160"
    sha256 cellar: :any,                 x86_64_linux:      "63bb9100d18604dbe40325f897ce055cc0df7558353dbbd41e039bff6bd5d801"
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
