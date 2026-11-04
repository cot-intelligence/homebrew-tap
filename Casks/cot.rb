cask "cot" do
  version "1.15.0"
  sha256 "426445b61f961b59ae5905b824464ff2e566587b780f257590767c5737d8a84b"

  url "https://github.com/cot-intelligence/cot/releases/download/v#{version}/cot_#{version}_aarch64.dmg"
  name "cot"
  desc "Self-hosted observability for AI coding agents"
  homepage "https://cot.run/"

  auto_updates true
  depends_on arch: :arm64
  depends_on :macos

  app "cot.app"
end
