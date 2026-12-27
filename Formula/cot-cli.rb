class CotCli < Formula
  desc "Find what to improve in how you use your coding agent, and fix it"
  homepage "https://cot.run/"
  version "0.4.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.4.0/cot-cli_0.4.0_darwin_arm64.tar.gz"
      sha256 "3bb4a354243e99a1440d76fc9fbb7ae1b944ad171add6d382de18ec4f51a2eee"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.4.0/cot-cli_0.4.0_darwin_amd64.tar.gz"
      sha256 "c33b5f7f616d57d450ddc2524811d52eaceb80112a7f3b3a80c6fccfd967005a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.4.0/cot-cli_0.4.0_linux_arm64.tar.gz"
      sha256 "db4688d3b994a7799af83aaa92b274f97b6436f3deec1e8b0c00481d9892524b"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.4.0/cot-cli_0.4.0_linux_amd64.tar.gz"
      sha256 "840191f18a3391235e556bde798957168599008ec4712c8d7c5d2a8a26d93673"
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
