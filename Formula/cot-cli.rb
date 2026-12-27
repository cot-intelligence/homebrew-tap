class CotCli < Formula
  desc "Find what to improve in how you use your coding agent, and fix it"
  homepage "https://cot.run/"
  version "0.5.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.5.0/cot-cli_0.5.0_darwin_arm64.tar.gz"
      sha256 "06e9a0a5c8b3fed2d124061920607f8e091c088389bf718f51004075e63fc32f"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.5.0/cot-cli_0.5.0_darwin_amd64.tar.gz"
      sha256 "e0adc56b614b304e8301065edcdd24098c25403c088d904f9f32c41baf3e4572"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.5.0/cot-cli_0.5.0_linux_arm64.tar.gz"
      sha256 "31f956d4e64bb88dcd07f170f07bee82737c34d0a0d782d547fdf798d27df96a"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.5.0/cot-cli_0.5.0_linux_amd64.tar.gz"
      sha256 "38ed51b0a50f1d31a4a1276643cd81fba38aa37b108b239dd39563babc2766f3"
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
