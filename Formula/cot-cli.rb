class CotCli < Formula
  desc "Find what to improve in how you use your coding agent, and fix it"
  homepage "https://cot.run/"
  version "0.3.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.3.0/cot-cli_0.3.0_darwin_arm64.tar.gz"
      sha256 "c429327928627b60487cbfab89039cd21b173bf1ea8a3a199637d59148b69e40"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.3.0/cot-cli_0.3.0_darwin_amd64.tar.gz"
      sha256 "3afa4d24a82b78316ae894f8cfe28ffb49d91cb256b6f4131b50d0f44c529fc4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.3.0/cot-cli_0.3.0_linux_arm64.tar.gz"
      sha256 "33a115cb5252f126a0ddcacad6000b6cb61d1edcc007f9d2eb2b56f021fd98a2"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.3.0/cot-cli_0.3.0_linux_amd64.tar.gz"
      sha256 "93aa41f1115e3836bdf95d3b2bd4812d4603b298b91b866f32185fbb9f999583"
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
      instead of the CLI, run this once. It offers to fix that with one key:
        cot-cli
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cot version")
  end
end
