cask "beacon" do
  version "0.2.2"

  on_arm do
    sha256 "302b775adca716f08d4c807d6389e1ff255a5a13493dee85c15576a105818ce0"
    url "https://github.com/quizuncle/beacon-releases/releases/download/v#{version}/Beacon-#{version}-arm64.dmg"
  end
  on_intel do
    sha256 "66837082bbaa8e1d8d29d0b34a495afd3ebb64875796b2cf361c1a267aa36caa"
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
