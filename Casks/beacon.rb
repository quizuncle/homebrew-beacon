cask "beacon" do
  version "0.3.2"

  on_arm do
    sha256 "1a220961052ddf7ec1470cd83be0d4f8e9ead860d9125ba1ce517832d255e9cf"
    url "https://github.com/quizuncle/beacon-releases/releases/download/v#{version}/Beacon-#{version}-arm64.dmg"
  end
  on_intel do
    sha256 "e8cefba5193d021074cd00e8a7d8c4f7a62ca5d2d50eac10740326476baf1c02"
    url "https://github.com/quizuncle/beacon-releases/releases/download/v#{version}/Beacon-#{version}.dmg"
  end

  name "Beacon"
  desc "Keyboard-first desktop API client (Postman-style)"
  homepage "https://beacon.quizuncle.com/"

  # Beacon.app's Info.plist sets LSMinimumSystemVersion 12.0, so declare the same
  # floor here. Without it, Homebrew installs happily onto older macOS and the app
  # then fails to launch, and "brew audit --online" fails the cask outright with
  # "Artifact defined :monterey ... but the cask declared no minimum".
  #
  # A bare symbol is the minimum, not an exact match: `depends_on macos:` parses
  # with a default comparator of ">=" (Homebrew/cask/dsl/depends_on.rb). The old
  # ">= :monterey" string form meant the same thing and is deprecated.
  depends_on macos: :monterey

  app "Beacon.app"

  # Beacon isn't notarized (no paid Apple Developer subscription) — clear the
  # quarantine flag Gatekeeper attaches on download so the app opens normally
  # instead of macOS refusing to launch it as "from an unidentified developer".
  postflight do
    system_command "/usr/bin/xattr",
                    args: ["-cr", "#{appdir}/Beacon.app"],
                    sudo: false
  end

  zap trash: [
    # Lowercase: Electron names this directory from package.json's top-level
    # "name" (beacon), not from build.productName, which only sets CFBundleName.
    # Capitalised, this silently removes nothing on a case-sensitive volume.
    "~/Library/Application Support/beacon",
    "~/Library/Saved Application State/com.vivek.beacon.savedState",
    "~/Library/Preferences/com.vivek.beacon.plist",
  ]
end
