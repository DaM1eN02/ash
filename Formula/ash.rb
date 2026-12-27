class Ash < Formula
  desc "Programming language for scripts, apps and websites"
  homepage "https://github.com/DaM1eN02/ash"
  version "0.4.0"

  on_macos do
    on_arm do
      url "https://github.com/DaM1eN02/ash/releases/download/v0.4.0/ash-macos-arm64.tar.gz"
      sha256 "240bf751ffd8dd72fc6824df00a212f7e2f4129edcd72af3cdc92885a1bdcaea"
    end
    on_intel do
      url "https://github.com/DaM1eN02/ash/releases/download/v0.4.0/ash-macos-x64.tar.gz"
      sha256 "3b900b43f89f842ab3b72255ffd260c6edc0aeece95f910c944af3e2d0f5ea68"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/DaM1eN02/ash/releases/download/v0.4.0/ash-linux-arm64.tar.gz"
      sha256 "e44b859bc8783d6d71955db9b49c92bc2f361fba2547d28732981ed4cf3d95a5"
    end
    on_intel do
      url "https://github.com/DaM1eN02/ash/releases/download/v0.4.0/ash-linux-x64.tar.gz"
      sha256 "8d2148b68f82fef62fb2d0a75c957e5b7a152c7251cad7f20e938ac620897778"
    end
  end

  def install
    bin.install "ash"
    prefix.install "LICENSE", "THIRD-PARTY-LICENSES.txt"
  end

  test do
    (testpath/"main.ash").write "log(1 + 2)"
    assert_equal "3", shell_output("#{bin}/ash run main.ash").strip
  end
end
