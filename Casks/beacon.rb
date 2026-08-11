cask "beacon" do
  version "0.1.0"

  on_arm do
    sha256 "2a6871778347078dcdc476dff484bed0b75f36eff6deaa56ee1bea9be2e67824"
    url "https://github.com/quizuncle/beacon-releases/releases/download/v#{version}/Beacon-#{version}-arm64.dmg"
  end
  on_intel do
    sha256 "cc83c0db5738d5f0d4cc2c78761c879783aa3d558a80b1250606d11faad8793e"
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
