class Remindctl < Formula
  desc "Command-line access to Apple Reminders"
  homepage "https://github.com/openclaw/remindctl"
  url "https://github.com/openclaw/remindctl/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "23ef8f7430618fc558631ad9262ab08640dce40cb04f2b55ad965872c1bec120"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "374adca858b5375c8f54d16e8719857e85a10dc59e62f553d989858ecd045666"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8031a611ad114ce262619e79edf0f1140c5fe11983b850313208b5e88cdf639d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d13756b9d0b156efff4eff98bd8d7cda6309dfea5b20f3dc8419abbffd1407a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "053238a63717b8e0002b96058993a18a30c8befd448048e4d0d9c0fd8e4ee8d2"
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
