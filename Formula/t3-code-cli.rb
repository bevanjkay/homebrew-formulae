class T3CodeCli < Formula
  desc "CLI tool for T3 Code"
  homepage "https://t3.codes/"
  url "https://registry.npmjs.org/t3/-/t3-0.1.15.tgz"
  sha256 "15ac569a2d2b5fd316cacb095929b2326c2df8fbbab0e5ee4711c4b624958984"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "b7981dcfd8159ed523f68109b2cd2d39471a4d6bc1e4090fb63fdab25cd33f22"
    sha256 cellar: :any, arm64_golden_gate: "bff9ae999f8b60c20de8167717dbd3d115882b11ea388add1d495d78e75a3b91"
    sha256 cellar: :any, arm64_tahoe:       "60b36e38f337527655292399abbcd4bfa73397e64722ee14b167f0a7fe404f25"
    sha256 cellar: :any, arm64_sequoia:     "87e9d1dd28390a1fa219b8f3bf062b2932f1ae94d1385cbe1154e0e963aa4380"
    sha256 cellar: :any, arm64_linux:       "b3ac58936836abe0306510e046a9593ccb84f3ee62e03103c0a777c202e452f3"
    sha256 cellar: :any, x86_64_linux:      "9d97c001d94825ceac8c99158455ed169b52778f3554c53c37474a7c3a39297c"
  end

  depends_on "ripgrep"

  on_linux do
    # @transcribe-cpp ships a ggml Vulkan backend for on-device dictation.
    depends_on "vulkan-loader"
  end

  # Since 0.1.1 the npm package is only a launcher that downloads the
  # self-contained executable from the GitHub release at runtime. The npm
  # tarball stays as the stable URL so `brew bump` can still update this
  # formula: it cannot rewrite per-platform URLs in on_* blocks, but it does
  # update top-level resources that follow the parent's version.
  resource "darwin-arm64" do
    url "https://github.com/pingdotgg/t3code/releases/download/v0.1.15/t3-0.1.15-darwin-arm64.tar.gz"
    sha256 "df287940e8c75b23f766bc77110351e1d4569ab9e9e62773cc4e3adbe1009d64"

    livecheck do
      formula :parent
    end
  end

  resource "linux-arm64" do
    url "https://github.com/pingdotgg/t3code/releases/download/v0.1.15/t3-0.1.15-linux-arm64.tar.gz"
    sha256 "e7dc5bb8d5fd0059fbca314810fd12e5e42b65f4222514059e6cd1b8c4670015"

    livecheck do
      formula :parent
    end
  end

  resource "linux-x64" do
    url "https://github.com/pingdotgg/t3code/releases/download/v0.1.15/t3-0.1.15-linux-x64.tar.gz"
    sha256 "ea80913cdfb6c823614cac110dc86b32dc7a9fb3369cedacea029ef08414e7a4"

    livecheck do
      formula :parent
    end
  end

  def install
    # The executable loads client/, resource-monitor/ and its native
    # node_modules from its own directory, so keep the archive's layout in
    # libexec. A deeper path breaks relocation: the install name Homebrew
    # rewrites libfff_c.dylib to overruns the header padding it was linked with.
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    platform = "#{os}-#{arch}"
    odie "T3 Code has no #{platform} build!" unless resources.map(&:name).include?(platform)

    resource(platform).stage libexec

    # The musl builds need musl's libc.so, which a glibc system does not have
    # and `brew linkage` rejects; the glibc build beside each one is what loads.
    libexec.glob("node_modules/**/*musl*").each { |path| rm_r path if path.exist? } if OS.linux?

    generate_completions_from_executable(libexec/"t3", "--completions")

    (bin/"t3").write_env_script libexec/"t3", USE_BUILTIN_RIPGREP: "1"
  end

  service do
    run [opt_bin/"t3", "--no-browser", "--host", "127.0.0.1", "--port", "4141", "--base-dir", var/"t3-code-cli"]
    keep_alive true
    working_dir var/"t3-code-cli"
    log_path var/"log/t3-code-cli.log"
    error_log_path var/"log/t3-code-cli.log"
  end

  test do
    require "timeout"

    assert_match "t3 v#{version}", shell_output("#{bin}/t3 --version")

    port = free_port
    read, write = IO.pipe
    pid = fork do
      read.close
      exec bin/"t3", "--no-browser", "--host", "127.0.0.1", "--port", port.to_s, out: write, err: write
    end

    write.close

    begin
      startup_output = +""
      Timeout.timeout(10) do
        until startup_output.include?("Listening on http://") && startup_output.include?(":#{port}")
          startup_output << read.readpartial(4096)
        end
      end

      assert_match "Listening on http://", startup_output
      assert_match ":#{port}", startup_output

      output = shell_output("curl --fail --silent --retry 5 --retry-connrefused http://127.0.0.1:#{port}")
      refute_empty output
    ensure
      read.close
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
