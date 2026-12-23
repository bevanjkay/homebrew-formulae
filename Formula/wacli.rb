class Wacli < Formula
  desc "WhatsApp CLI built on whatsmeow"
  homepage "https://github.com/openclaw/wacli"
  url "https://github.com/openclaw/wacli/archive/refs/tags/v0.30.2.tar.gz"
  sha256 "3a1a7b7082d3c5bec8f5f41a08aeeccd681f7add9e6d0ecb715d4c6cc5f40b26"
  license "MIT"
  head "https://github.com/openclaw/wacli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "0f7a718460fc935f43382c1c7c865414bd03c64aa6665d5523b33f523c01f54d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "684081d881830b66a32934b26519751324f7510ed1292e1d0b87679d9e73415c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a98b3004270cc5a4ebc25ca53349c1a1a1ca13393d831dc243f89640599f1f66"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "36545e22f0e27a4b3d70016ae1115f152d53087cfd6f43bb6f3788e5bdf1f107"
    sha256 cellar: :any,                 arm64_linux:       "801099ca6a2cf89e7e4f06fdb5ae5ebdaaa72265ac9491d65048ae9b2fe7a53c"
    sha256 cellar: :any,                 x86_64_linux:      "4ee5353bc1433f302d2c76d9d0e31976132dbbe73090866e42d3e8038e6f460c"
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
