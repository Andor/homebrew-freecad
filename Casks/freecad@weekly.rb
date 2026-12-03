cask "freecad@weekly" do
  arch arm: "arm64", intel: "x86_64"

  on_arm do
    if MacOS.version >= :sequoia
      version "2026.12.02"
      sha256 "e08e25957b137bc38e0fcda2cd7d6971a8cf434a39d8120b637da1f1b8991085"

      url "https://github.com/FreeCAD/FreeCAD/releases/download/weekly-#{version}/FreeCAD_weekly-#{version}-macOS15-#{arch}.dmg"
    else
      version "2026.12.02"
      sha256 "f20d03fcf9758e029fcab818d905763adcf9dc7c0abc3a0b3c38e80d5597b0ce"

      url "https://github.com/FreeCAD/FreeCAD/releases/download/weekly-#{version}/FreeCAD_weekly-#{version}-macOS11-#{arch}.dmg"
    end
  end
  on_intel do
    version "2026.12.02"
    sha256 "7c3c018b1e9f67c6a622aa12504063a903ef128d1e4cbb68be1414db429b2140"

    url "https://github.com/FreeCAD/FreeCAD/releases/download/weekly-#{version}/FreeCAD_weekly-#{version}-macOS10-#{arch}.dmg"
  end

  name "FreeCAD Weekly"
  desc "3D parametric modeller (weekly development build)"
  homepage "https://www.freecad.org/"

  livecheck do
    url "https://github.com/FreeCAD/FreeCAD/releases"
    regex(/weekly[._-]v?(\d+(?:\.\d+)+)/i)
    strategy :github_releases
  end

  conflicts_with cask: "freecad"
  depends_on macos: ">= :big_sur"

  app "FreeCAD.app"

  zap trash: [
    "~/Library/Application Support/FreeCAD",
    "~/Library/Caches/FreeCAD",
    "~/Library/Preferences/com.freecad.FreeCAD.plist",
    "~/Library/Preferences/FreeCAD",
  ]
end
