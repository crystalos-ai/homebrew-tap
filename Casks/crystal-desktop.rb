cask "crystal-desktop" do
  version "1.2022.1"
  sha256 "64dde8693926007807976f875eea3d84421b3a81df344b29eee1a482730381af"

  url "https://github.com/crystalos-ai/homebrew-tap/releases/download/desktop-stable-1.2022.1/Crystal-homebrew.tar.gz"
  name "Crystal Desktop"
  desc "Governed coding agent sessions for your projects"
  homepage "https://crystalos.com/"

  livecheck do
    skip "Release pins are updated only after protected release qualification"
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :ventura

  # Homebrew skips the launcher when another bin/crystal (such as the Crystal
  # language formula) is there; its own link from an earlier install is kept.
  # Both sides are resolved so a symlinked prefix or Caskroom still matches. A
  # dangling link is judged by where it points: only the cask's own is replaced,
  # because Homebrew would overwrite any broken link, such as a command on an
  # unmounted volume.
  launcher = HOMEBREW_PREFIX/"bin/crystal"
  own_root = begin
    caskroom_path.realpath
  rescue SystemCallError
    caskroom_path
  end
  foreign_launcher = if launcher.exist?
    !launcher.realpath.to_s.start_with?("#{own_root}/")
  elsif launcher.symlink?
    target = File.expand_path(launcher.readlink.to_s, launcher.dirname.to_s)
    !target.start_with?("#{caskroom_path}/", "#{own_root}/")
  else
    false
  end
  binary "crystal" unless foreign_launcher

  installer script: {
    executable: "install.sh",
    args:       ["--package", "#{staged_path}/Crystal.pkg", "--upgrade"],
    sudo:       false,
  }

  uninstall script: {
    executable: "uninstall.sh",
    sudo:       false,
  }

  zap script: {
    executable: "remove.sh",
    sudo:       false,
  }

  caveats <<~EOS
    Crystal installs in ~/Applications/Crystal.app for your user only; no admin password.
    Open it and sign in with the account your organization uses for CrystalOS.
    Your organization must be enabled by CrystalOS before your first session.
    If it isn't yet, Crystal will say so and let you request access.
    The `crystal` terminal command is turned on inside Crystal:
    Settings → Optional terminal commands → Set up terminal.
    If another `crystal` command (such as the Crystal language) is installed, Homebrew skips
    this launcher; Crystal's own terminal command still works once it is set up in the app.
    Quit Crystal before `brew upgrade --greedy --cask crystal-desktop`.
  EOS
end
