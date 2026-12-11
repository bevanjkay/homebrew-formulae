class SurgeCli < Formula
  desc "CLI client for the surge.sh hosted service"
  homepage "https://surge.sh/"
  url "https://registry.npmjs.org/surge/-/surge-0.59.0.tgz"
  sha256 "89e7cd879173d72b99ae199008ea057d11b54d85ec41cdaf567e361b07550831"
  license "ISC"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "2625f17e9ee80780d6128ef5e386fa1b0b83da5d6c74fe6aa4f6e7023a292345"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e117c99f7e7b9abe5dfcff5a68e12128dd00f161808db14df6eb9e808787ca9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "da3fcbaf3e731cb55e6a9fd8ed6b488c144f818154f51bf6365a8fd4c21ab316"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b7d8f29c35a12e8ca554a63f62bae568af04856e7fe8855c93db38fd3e54446"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d2bea4335b7a962ed09eadc2ef4d74d4dbf5e2ee62ed1b09bfa23726d6bb2278"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "58e20f6178863610f97550502729ed5baae1f73b23e39d887ce21c817c8b4a97"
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
