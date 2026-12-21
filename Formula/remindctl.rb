class Remindctl < Formula
  desc "Command-line access to Apple Reminders"
  homepage "https://github.com/openclaw/remindctl"
  url "https://github.com/openclaw/remindctl/archive/refs/tags/v0.4.1.tar.gz"
  sha256 "3b688f8037ae1a5979ebff0833974ca0024d497fa1183b72bb136af4ded983e3"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "c43e73377bb36abb5de698088322ea77ae7859252164df40d2372ec1d7a90c17"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "858157cfd479842a1fdd63b468aea36030d8216c4d36b466a54a8eb655b23b21"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eab4623eb4cbca5740480135f80d95839210d1cfaedc594a96a347b89938622f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae32b791c567849a0b724274faa51b7f41f210c2d990b977c5e5c36ba2ff89a0"
  end

  depends_on :macos

  on_macos do
    depends_on macos: :sequoia
  end

  resource "Commander" do
    url "https://github.com/steipete/Commander/archive/refs/tags/v0.3.1.tar.gz"
    sha256 "4bd16e7656fa123d82f494008fc754497741b6205359e352f1ef413523bb5d6c"

    livecheck do
      url "https://raw.githubusercontent.com/openclaw/remindctl/refs/tags/v#{LATEST_VERSION}/Package.resolved"
      strategy :json do |json|
        json["pins"]&.find { |pin| pin["identity"] == "commander" }&.dig("state", "version")
      end
    end
  end

  def install
    resource("Commander").stage(buildpath/"vendor/Commander")
    inreplace "Package.swift",
              %r{\.package\(url: "https://github\.com/steipete/Commander\.git",(?:[^()]|\([^()]*\))*\)},
              '.package(path: "vendor/Commander")'

    # Swift 6.1 (Xcode 16) misreports a data race on the closure's implicit captures
    inreplace "Sources/RemindCore/EventKitStore.swift",
              "originalCalendarID) {\n",
              "originalCalendarID) { [eventStore, reminder] in\n"
    # and rejects returning the freshly built, non-Sendable EKAlarm into the actor
    inreplace "Sources/RemindCore/EventKitLocation.swift",
              ") async throws -> EKAlarm {",
              ") async throws -> sending EKAlarm {"

    system "scripts/generate-version.sh"
    system "swift", "build", "--disable-sandbox", "--configuration", "release", "--product", "remindctl"

    system "/usr/bin/codesign", "--force", "--sign", "-",
           "--identifier", "com.steipete.remindctl", ".build/release/remindctl"

    bin.install ".build/release/remindctl"
    generate_completions_from_executable(bin/"remindctl", shell_parameter_format: :cobra,
                                                          shells:                 [:bash, :zsh])
  end

  def caveats
    <<~EOS
      remindctl needs Reminders access for the terminal app that runs it:
        System Settings > Privacy & Security > Reminders

      Trigger the prompt and check the current state with:
        remindctl authorize
        remindctl status
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/remindctl --version")
    assert_match "complete -F _remindctl_completion remindctl",
                 shell_output("#{bin}/remindctl completion bash")
  end
end
