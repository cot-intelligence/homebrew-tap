cask "cot" do
  version "1.16.1"
  sha256 "4f3b00ae3df4ce86ba7f0f4230a6ffc88ed763fb78c274b71dddaf4a9d5c1e59"

  url "https://github.com/cot-intelligence/cot/releases/download/v#{version}/cot_#{version}_aarch64.dmg"
  name "cot"
  desc "Self-hosted observability for AI coding agents"
  homepage "https://cot.run/"

  auto_updates true
  depends_on arch: :arm64
  depends_on :macos

  app "cot.app"
end
