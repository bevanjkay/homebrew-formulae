class T3CodeCli < Formula
  desc "CLI tool for T3 Code"
  homepage "https://t3.codes/"
  url "https://registry.npmjs.org/t3/-/t3-0.1.15.tgz"
  sha256 "15ac569a2d2b5fd316cacb095929b2326c2df8fbbab0e5ee4711c4b624958984"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "8d2d887e26fcceac262fe01f6c7fae9297c4c2f5c268d97a0a3f37f7cb0ac92a"
    sha256               arm64_golden_gate: "117d361593be6ea4fdc17fb2ff0d54c030d62954943af8e8e60dfc2721331c8d"
    sha256               arm64_tahoe:       "bfd4e4ae50bf6c254000cc67d76a81f9aa41716f4de4fdff6e38d9c18ecda511"
    sha256               arm64_sequoia:     "a880d40f2a09ba5b07697bed5a03e0d6e6b99166c0432c94dc45e2e345ee5ce4"
    sha256 cellar: :any, arm64_linux:       "52a41c8854e7f8b828d91551eedb63f8c04939565fef0e411c4e390c36c8343b"
    sha256 cellar: :any, x86_64_linux:      "c7f2b82001ba5c66420a51c53d70f525662c8a9d7c9fbaf7e24a7b6a20e6dbac"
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
