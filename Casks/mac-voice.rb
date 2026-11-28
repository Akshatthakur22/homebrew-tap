cask "mac-voice" do
  version "1.0.0"
  sha256 "70ae9e237ac1ed20eabcfc0816fbc789f888aedf881bc60d8fd98c4a4fcefab8"

  url "https://github.com/Akshatthakur22/MacVoice/releases/download/v#{version}/MacVoice.zip"
  name "MacVoice"
  desc "Local, on-device voice dictation that types with real keystrokes"
  homepage "https://github.com/Akshatthakur22/MacVoice"

  # :tahoe = macOS 26, matching Resources/VoiceTypingApp-Info.plist's
  # LSMinimumSystemVersion. Confirmed against a real Homebrew install
  # (7.0.17): the plain symbol form is required now - the ">= :tahoe"
  # string-comparison form that used to exist is deprecated and warns.
  # The app itself already refuses to launch below macOS 26 with a clear
  # message either way, so this is a nicer pre-flight check, not the only
  # safety net.
  depends_on macos: :tahoe
  depends_on arch: :arm64 # Apple Silicon only - see README

  app "MacVoice.app"

  zap trash: [
    "~/Library/Preferences/com.typer.voicetyping.plist",
    "~/Library/Saved Application State/com.typer.voicetyping.savedState",
    "~/Library/Caches/com.typer.voicetyping",
  ]

  livecheck do
    url :url
    strategy :github_latest
  end

  # MacVoice is not yet signed with a paid Apple Developer ID (ad-hoc signed
  # only - see scripts/release.sh). This cask does NOT strip the quarantine
  # flag Homebrew applies on download, and does not weaken Gatekeeper in any
  # way: the warning below is expected, standard macOS behavior for any
  # unsigned/unnotarized app, not a MacVoice bug.
  caveats <<~EOS
    First launch: MacVoice isn't signed with an Apple Developer ID yet, so
    macOS will flag it as unverified.

      1. In Finder, right-click MacVoice in #{appdir} → Open → Open Anyway.
         (Or: System Settings → Privacy & Security → Open Anyway.)
      2. If it still won't open:  xattr -cr "#{appdir}/MacVoice.app"

    Permissions (System Settings → Privacy & Security):
      - Microphone
      - Accessibility

    Note: ad-hoc signing means each release has a new signature, so both
    permissions may need to be re-granted after upgrading.
  EOS
end
