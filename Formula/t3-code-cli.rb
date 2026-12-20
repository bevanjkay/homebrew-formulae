class T3CodeCli < Formula
  desc "CLI tool for T3 Code"
  homepage "https://t3.codes/"
  url "https://registry.npmjs.org/t3/-/t3-0.1.17.tgz"
  sha256 "839e1899f58aa308f5ca607d63964caa1911237a12ffb91d8eb48f2c5272ffcf"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "1a89f49053400589d55cc9fb939edd8b985cea19ae2c70193310b7b7c2d83fb4"
    sha256 cellar: :any, arm64_golden_gate: "a95934411f8fbc6a72d91e4b6591c3dbd630f8970a5728da092f18221b523689"
    sha256 cellar: :any, arm64_tahoe:       "4664e23cb2bac0d871221f60604376d5931adc6613c3705ea7e5c24ee8eb11f0"
    sha256 cellar: :any, arm64_sequoia:     "6173b58f0368931723de17e4b59bbf274785fe36e2c30325ce6f34aab2a0a32d"
    sha256 cellar: :any, arm64_linux:       "624e811313638008d06795454201e1726ed4c55001bd0bd63ce854c6a075609f"
    sha256 cellar: :any, x86_64_linux:      "51961dc8245092ad75c28c75fa8e5cf258506a35ca09821756db2ad2646736cc"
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
    url "https://github.com/pingdotgg/t3code/releases/download/v0.1.17/t3-0.1.17-darwin-arm64.tar.gz"
    sha256 "602fd5e77515e30f04c9f1b08b7e2ea6f4a1cd8a32b4f375d0d669dd030f8cec"

    livecheck do
      formula :parent
    end
  end

  resource "linux-arm64" do
    url "https://github.com/pingdotgg/t3code/releases/download/v0.1.17/t3-0.1.17-linux-arm64.tar.gz"
    sha256 "16e3f22dcad0a3263d8c8908961ab085a7ccdfcbc69abd9400f262a7def0f931"

    livecheck do
      formula :parent
    end
  end

  resource "linux-x64" do
    url "https://github.com/pingdotgg/t3code/releases/download/v0.1.17/t3-0.1.17-linux-x64.tar.gz"
    sha256 "bf4f5fb427ccc44d980f67884252febc8f34f5902ac07734c1cac2b2b33f332e"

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
