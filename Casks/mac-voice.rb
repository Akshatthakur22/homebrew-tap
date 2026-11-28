cask "mac-voice" do
  version "0.0.0"
  sha256 "0000000000000000000000000000000000000000000000000000000000000"

  url "https://github.com/Akshatthakur22/MacVoice/releases/download/v#{version}/MacVoice.zip"
  name "MacVoice"
  desc "Local, on-device voice dictation that types with real keystrokes"
  homepage "https://github.com/Akshatthakur22/MacVoice"

  # VERIFY ":tahoe" is a recognized macos symbol in your installed Homebrew
  # version before relying on this (`brew cask-audit`/`brew install` will
  # error loudly with "unknown macos requirement" if not - that's a
  # cask-definition problem, not a Gatekeeper one). It should mean macOS 26,
  # matching Resources/VoiceTypingApp-Info.plist's LSMinimumSystemVersion.
  # The app itself already refuses to launch below macOS 26 with a clear
  # message either way, so this line is a nicer pre-flight check, not the
  # only safety net - delete it if your Homebrew doesn't recognize the symbol.
  depends_on macos: ">= :tahoe"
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
    MacVoice isn't signed with a paid Apple Developer ID yet, so on first
    launch macOS will say it "cannot be opened" or is from an
    "unidentified developer." This is normal Gatekeeper behavior for an
    unsigned app, not a sign anything is wrong.

    To open it the first time:
      1. Open #{appdir}, right-click (Control-click) MacVoice, choose "Open".
      2. Click "Open Anyway" in the dialog that appears.
         (If you don't see that option immediately, check System Settings →
         Privacy & Security → scroll down → "Open Anyway" next to MacVoice,
         then try opening it again.)

    If it still won't open, run this once in Terminal, then try again:
      xattr -cr "#{appdir}/MacVoice.app"

    MacVoice needs two permissions to work:
      - Microphone:   System Settings → Privacy & Security → Microphone
      - Accessibility: System Settings → Privacy & Security → Accessibility
    Enable MacVoice in both.

    IMPORTANT: because MacVoice is ad-hoc signed, EVERY new version has a
    different, unique signature. macOS ties Microphone/Accessibility grants
    to that signature, so expect to re-grant both permissions after every
    `brew upgrade` until MacVoice ships with a real Developer ID signature.
  EOS
end
