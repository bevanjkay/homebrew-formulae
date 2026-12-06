class SkillsNpm < Formula
  desc "Install agent skills from npm"
  homepage "https://github.com/antfu/skills-npm"
  url "https://registry.npmjs.org/skills-npm/-/skills-npm-4.2.0.tgz"
  sha256 "39900a22c081a7784ccf264a8200bf7b8e0aaf4f6a2e88146c22964e62b13156"
  license "MIT"
  head "https://github.com/antfu/skills-npm.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "184fcfa97d9b0b220db0b2f44e0eda987663ca2131f52f7bef891be30d86fac5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "80ee34628b148835acc74d21da50e7b8dabba5530b29b1d59b2d903c33d12419"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9d50637779ac433860300d51447583c8d41e02923d6424db9da78b063c0ac751"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9becad390aa2201325c877ee1d82456666e18f3dc93752d01b48f73c545fa80b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7ce992eb9d67f3080442e7938d5aad8d5c5e700e285be68f612d5b21cf360485"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "42b831e52a989fc266e16508faab59290bcbbab36e945479b4a83c75c2dc95de"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["NO_COLOR"] = "1"
    assert_match version.to_s, shell_output("#{bin}/skills-npm --version")
    assert_match "Scanned 0 packages, no skills found", shell_output(bin/"skills-npm")
  end
end
