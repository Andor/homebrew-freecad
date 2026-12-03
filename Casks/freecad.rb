cask "freecad" do
  arch arm: "arm64", intel: "x86_64"
  os_tag = on_arch_conditional arm: (MacOS.version >= :sequoia ? "macOS15" : "macOS11"), intel: "macOS10"

  version "26.3"
  sha256 arm:   (MacOS.version >= :sequoia ? "ae6e50eac61e826b7beb48502f612f7ab7b28c0306a79f4e6c9625f047dfbb42" : "3b296b443528135074378be6fea5ed7c69d507e9bb6f3605eeeae6163b550ce8"),
         intel: "77a6b4b424a71227ed71fc09c05acb9f7becdd08df55fee8d2792cadb667d00b"

  url "https://github.com/FreeCAD/FreeCAD/releases/download/#{version}/FreeCAD_#{version}-#{os_tag}-#{arch}.dmg"
  name "FreeCAD"
  desc "3D parametric modeller"
  homepage "https://www.freecad.org/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :big_sur"

  app "FreeCAD.app"

  zap trash: [
    "~/Library/Application Support/FreeCAD",
    "~/Library/Caches/FreeCAD",
    "~/Library/Preferences/com.freecad.FreeCAD.plist",
    "~/Library/Preferences/FreeCAD",
  ]
end
