class CotCli < Formula
  desc "Find what to improve in how you use your coding agent, and fix it"
  homepage "https://cot.run/"
  version "0.2.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.2.0/cot-cli_0.2.0_darwin_arm64.tar.gz"
      sha256 "d32282cc3c48bf45c8ab394d5114feaf3a210f55e84a1c1ef20a38aa75a7966e"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.2.0/cot-cli_0.2.0_darwin_amd64.tar.gz"
      sha256 "e1ba1962c752b5bfdd4a7bb323be738ee3c9caaf10dea1db3f12888be0b037d3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.2.0/cot-cli_0.2.0_linux_arm64.tar.gz"
      sha256 "7dafbea56ba3a2ebdc2f25fb12c264c58b8db9081ee6798a715b150195a73cd0"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.2.0/cot-cli_0.2.0_linux_amd64.tar.gz"
      sha256 "a7381ba34a9dc6ea53e0b72437915a4c8f2151585b8faf1c03598416a4ebe35c"
    end
  end

  def install
    bin.install "cot"
    # Another name, for people whose `cot` is the full app's.
    bin.install_symlink "cot" => "cot-cli"
    generate_completions_from_executable(bin/"cot", "completion")
  end

  def caveats
    return unless File.exist?("#{Dir.home}/.cot/bin/cot")

    <<~EOS
      You have the cot app too. If `cot` shows a list of the app's commands
      instead of the CLI, update the app, or run:
        cot-cli
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cot version")
  end
end
