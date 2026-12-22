class Wacli < Formula
  desc "WhatsApp CLI built on whatsmeow"
  homepage "https://github.com/openclaw/wacli"
  url "https://github.com/openclaw/wacli/archive/refs/tags/v0.30.1.tar.gz"
  sha256 "0b587975c794d10bef54c359d5c573528dfd521d0558b81fda38568e34086ca3"
  license "MIT"
  head "https://github.com/openclaw/wacli.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "fc29a45fd6f3dadb0ec77cde47541d85810463efcaa61cac424097cc020d1ae3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fafb0133857481c29d1d959cade05d9c3b63a21b4945d379b7b8a4f47cb5e92c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1166d10bed9801f0752c00d51986fa77193fca68ad472b65c7a491e13debe41c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5fa67b325d17469a7e5fbb056304bd9f03ff824bfda4b6e1b40c940783e67d0c"
    sha256 cellar: :any,                 arm64_linux:       "941a15e85162ee6cc34318e30a7e3fe9e763e8a15882a1db1c3c1ef0a27468f1"
    sha256 cellar: :any,                 x86_64_linux:      "af3ce173054a32a15f22e825b086e9e5bc3fd4ea65b5d796645e86b64bb83854"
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
