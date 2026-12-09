class Tvmv < Formula
  desc "Bulk-rename TV episode files with minimal fuss"
  homepage "https://github.com/keithfancher/tvmv"
  url "https://github.com/keithfancher/tvmv/archive/refs/tags/0.7.99.tar.gz"
  sha256 "83bfcda1b52fe277b753b4dc7a4f0175942b3712f716d6b1f288480a185a9a72"
  license "GPL-3.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "83f0a64cd50e9aee7819355ad12e00d5c76842cdb14b3ebb3684aca087b10bfe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "672621ad9b0da6bbec762d8c3747d0fc014dc8240e92ba472e5dea35198c05fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f646fea358e389b9f6feef0e0a1d38d37edd2ccfa368e69f73435b8fa3ea1039"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "251c1c06df44f7e619981606de7cc451eca47a2408e2a3a5841855e9053aaf67"
    sha256 cellar: :any,                 arm64_linux:       "e01ab6d8fc229445f81545f36828243bea7c7c79dd34e8bb374f6e1fcb438ce9"
    sha256 cellar: :any,                 x86_64_linux:      "0045872385a4ec82490c47545f7ec25529d4aa75361704c293aa488bec5b8465"
  end

  depends_on "ghc@9.10" => :build
  depends_on "haskell-stack" => :build

  uses_from_macos "zlib"

  def install
    stack_args = %w[
      --system-ghc
      --no-install-ghc
      --skip-ghc-check
    ]

    system "stack", "build", *stack_args
    system "stack", "install", *stack_args, "--local-bin-path=#{bin}"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tvmv -h")
  end
end
