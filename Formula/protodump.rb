class Protodump < Formula
  desc "Dump all Protobuf file descriptors from a given binary as .proto files"
  homepage "https://github.com/arkadiyt/protodump"
  url "https://github.com/arkadiyt/protodump/archive/d398fada3452b87e6f0879d9cdf3dad31bb74d6e.tar.gz"
  version "2026.09.27"
  sha256 "201008e79fa0e7030e909859884ebe49280a671afbc9c7bc22d56e3e073e5bad"
  head "https://github.com/arkadiyt/protodump.git", branch: "main"

  livecheck do
    url "https://api.github.com/repos/arkadiyt/protodump/commits/main"
    strategy :json do |json|
      json.dig("commit", "committer", "date")&.then { |d| d[0, 10].tr("-", ".") }
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "6e742b5ded5d822bdb70dbac9a6561d3bbfd2cfaf739bc3a68d2b6a302018783"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6daf2df181632a870fdd73343480b7dab02ffca86e65b3b20970ba8f0c4958a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4aee9ce9562212f422affd40ced3f82db89de3f6e0813523a16e178a5b7d7de7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fdadaf24a0d1f4e29be936b32338ec6fb26c676fc78627e4b6746df85293cac8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cf3842142581fcb7ceae0a03fcb8bb0acb9d1e4e57b98846938d76b2761da1ce"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "53dbd99cdea1f56f06d89fdd5105a13fb5b97bf09d6479da63952390f375ecf2"
  end

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w"), "./cmd/protodump"
  end

  test do
    output = shell_output("#{bin}/protodump 2>&1")
    assert_match "The file to extract definitions from", output
  end
end
