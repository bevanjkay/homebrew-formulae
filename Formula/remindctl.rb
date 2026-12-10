class Remindctl < Formula
  desc "Command-line access to Apple Reminders"
  homepage "https://github.com/openclaw/remindctl"
  url "https://github.com/openclaw/remindctl/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "1f19180b5a390bc4288da23526075deee425a1abd7842a05a5ae27f11e8ed7ba"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "9110179814779e5c7768218cebbfef604c0a32fbb7d21da81a11c0fd26addbe4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "701274cf860fe4e07a65c37aebb2ae8399056a4769d6b760f6a9704753138d2e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c19cb36a5fbbc8e5ebf51927f44e8fed2a59f12d48f4c4906118cdbc4cb2642a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c30d6fc2a261b4fdb8405a8f85d1d8d6351c25f567c6bd3b4250e4de1dc50cb9"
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
