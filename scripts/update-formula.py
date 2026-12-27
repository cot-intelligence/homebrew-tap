#!/usr/bin/env python3
"""Write the cot-cli formula for a published release, checking its downloads."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
from urllib.error import HTTPError
from urllib.request import Request, urlopen


REPO = "cot-intelligence/cli"
FORMULA = Path(__file__).resolve().parents[1] / "Formula/cot-cli.rb"
VERSION = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+")
SYSTEMS = {"macos": "darwin", "linux": "linux"}
PROCESSORS = {"arm": "arm64", "intel": "amd64"}

HEAD = '''class CotCli < Formula
  desc "Find what to improve in how you use your coding agent, and fix it"
  homepage "https://cot.run/"
  version "{version}"
  license "AGPL-3.0-only"
'''

TAIL = '''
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
'''


def release_metadata(version):
    suffix = f"tags/v{version}" if version else "latest"
    headers = {"Accept": "application/vnd.github+json", "User-Agent": "cot-homebrew-tap"}
    if token := os.environ.get("GH_TOKEN"):
        headers["Authorization"] = f"Bearer {token}"
    request = Request(f"https://api.github.com/repos/{REPO}/releases/{suffix}", headers=headers)
    with urlopen(request, timeout=30) as response:
        return json.load(response)


def verified_download(release, name):
    """Return the URL and SHA-256 of an asset, after downloading it."""
    assets = [asset for asset in release["assets"] if asset["name"] == name]
    if len(assets) != 1 or assets[0].get("state") != "uploaded":
        raise ValueError(f"Expected one uploaded {name}")
    asset = assets[0]
    url = f"https://github.com/{REPO}/releases/download/{release['tag_name']}/{name}"
    if asset["browser_download_url"] != url:
        raise ValueError(f"Unexpected download URL for {name}")

    digest = hashlib.sha256()
    size = 0
    # Do not send the API token to the download host or its redirects.
    with urlopen(url, timeout=60) as response:
        while chunk := response.read(1024 * 1024):
            digest.update(chunk)
            size += len(chunk)
    sha256 = digest.hexdigest()
    if f"sha256:{sha256}" != asset.get("digest") or size != asset["size"]:
        raise ValueError(f"{name} does not match the release digest and size")
    print(f"Verified {name}: {sha256}")
    return url, sha256


def update(release, path=FORMULA):
    tag = release["tag_name"]
    version = tag.removeprefix("v")
    if not tag.startswith("v") or not VERSION.fullmatch(version):
        raise ValueError(f"Expected a stable vX.Y.Z tag, got {tag!r}")
    if release.get("draft") or release.get("prerelease"):
        raise ValueError("Only published stable releases can update the formula")
    if path.exists():
        current = re.search(r'^  version "([0-9.]+)"$', path.read_text(), re.MULTILINE).group(1)
        if tuple(map(int, version.split("."))) < tuple(map(int, current.split("."))):
            raise ValueError(f"Refusing to downgrade {current} to {version}")

    text = HEAD.format(version=version)
    for system, goos in SYSTEMS.items():
        text += f"\n  on_{system} do\n"
        for processor, goarch in PROCESSORS.items():
            url, sha256 = verified_download(release, f"cot-cli_{version}_{goos}_{goarch}.tar.gz")
            text += f'    on_{processor} do\n      url "{url}"\n      sha256 "{sha256}"\n    end\n'
        text += "  end\n"
    path.parent.mkdir(exist_ok=True)
    path.write_text(text + TAIL)
    if output := os.environ.get("GITHUB_OUTPUT"):
        with open(output, "a") as stream:
            stream.write(f"version={version}\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", help="Stable release version; defaults to latest")
    args = parser.parse_args()
    if args.version and not VERSION.fullmatch(args.version):
        parser.error("--version must be X.Y.Z")
    try:
        release = release_metadata(args.version)
    except HTTPError as error:
        # Before the first public release there is nothing to do.
        if error.code == 404 and not args.version and not FORMULA.exists():
            print(f"{REPO} has no public release yet")
            return
        raise
    update(release)


if __name__ == "__main__":
    main()
