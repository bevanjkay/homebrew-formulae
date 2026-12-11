class SurgeCli < Formula
  desc "CLI client for the surge.sh hosted service"
  homepage "https://surge.sh/"
  url "https://registry.npmjs.org/surge/-/surge-0.59.0.tgz"
  sha256 "89e7cd879173d72b99ae199008ea057d11b54d85ec41cdaf567e361b07550831"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "3e88fe9713eeb0bec1a2a8f55484709431c96ab98f73f3af673e018f404aa97d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cefa2cbc517c559221b318df8dbf49bf492acfa2240f10be0a651544cfd67a51"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a8393397aaa6395d61673f2601a27d6d488ea7bb3164a8fe27c06cfef02f9270"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea7b47b33a360a7ed219dee8d0603abd2ab499773dfc520aacc7558029fa7511"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c1afccde4106a0c5ad6c632c70c5ab84939e44d30725c85ab950c513ddb2bb3b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4df0c2660c2fdcfb832e58be4be834e4bd0ce1772473c4f3b7b3084c692628b7"
  end

  depends_on "node"

  def install
    system "npm", "install", "--no-deprecation", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/surge --version")
    assert_match "Not Authenticated", shell_output("#{bin}/surge whoami", 1)
  end
end
