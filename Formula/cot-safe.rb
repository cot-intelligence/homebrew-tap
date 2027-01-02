class CotSafe < Formula
  desc "Find the credentials on your Mac and see how they are stored"
  homepage "https://github.com/cot-intelligence/safe"
  version "0.1.0"
  license "AGPL-3.0-only"

  depends_on arch: :arm64
  depends_on :macos

  on_macos do
    on_arm do
      url "https://github.com/cot-intelligence/safe/releases/download/v0.1.0/cot-safe_0.1.0_darwin_arm64.tar.gz"
      sha256 "a7773b5f5d772fe33e2e3e65acb2e8f5b8241314334f83703a6cf003e2742b57"
    end
  end

  def install
    bin.install "safe"
  end

  def caveats
    <<~EOS
      Safe finds the credentials on your Mac. It does not protect them.
      Its command is `safe`. To start, run this in a project:
        safe discover
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/safe version")
  end
end
