class Tvmv < Formula
  desc "Bulk-rename TV episode files with minimal fuss"
  homepage "https://github.com/keithfancher/tvmv"
  url "https://github.com/keithfancher/tvmv/archive/refs/tags/0.7.1.tar.gz"
  sha256 "05a03b351f6536045ca692fedd607a7c50bd2951b8698435b81504b559d22e4c"
  license "GPL-3.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "337e4fe4b26afe2457296b6e9eac9cdc7f802e17b077633f21be6beb8ccd4ef4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06d3964d192d38c3a2e2acf55c8b419808091b0712fde19e9380c5fcaa0e9510"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "12365dd4412b9c62b8f5ec10a07fd3c40842bcdeea2dbd068289c57700c38dbd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c3f26f8a523818cc1c225164e041973dda315faae26f6c119e96b37d57f54058"
    sha256 cellar: :any,                 arm64_linux:       "8d12fe7ed6de902c2815f48731cf03171affd8aeb3bd3080c760f2dec3ba3bf0"
    sha256 cellar: :any,                 x86_64_linux:      "de718e34fc0f7ee69f6d6390bbc605804401799714be8be40d3c47fac30d6d02"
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
