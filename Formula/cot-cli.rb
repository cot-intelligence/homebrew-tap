class CotCli < Formula
  desc "Find what to improve in how you use your coding agent, and fix it"
  homepage "https://cot.run/"
  version "0.2.2"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.2.2/cot-cli_0.2.2_darwin_arm64.tar.gz"
      sha256 "96acf323fcfd409888371d51f92260389414fceef838b3734ff9a8bf1abd2845"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.2.2/cot-cli_0.2.2_darwin_amd64.tar.gz"
      sha256 "015eed07bcf96048dce7cf8c51fa48a90a788456f04e1ca7785408d9dc096898"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.2.2/cot-cli_0.2.2_linux_arm64.tar.gz"
      sha256 "c66482a26f173ef6396fbf03f559b49a64fc932b36806026167d01a3d3fd6d5b"
    end
    on_intel do
      url "https://github.com/cot-intelligence/cli/releases/download/v0.2.2/cot-cli_0.2.2_linux_amd64.tar.gz"
      sha256 "a00a2e806efbd0ee1ca95a15ca55dc4573201d7d2712304618257f0cb4e262c6"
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
