class Ash < Formula
  desc "Programming language for scripts, apps and websites"
  homepage "https://github.com/DaM1eN02/ash"
  version "0.3.0"

  on_macos do
    on_arm do
      url "https://github.com/DaM1eN02/ash/releases/download/v0.3.0/ash-macos-arm64.tar.gz"
      sha256 "4ee05066ff8e64b9c752fa72bc5adb6c68cfb671260f14ab46291df31f26152b"
    end
    on_intel do
      url "https://github.com/DaM1eN02/ash/releases/download/v0.3.0/ash-macos-x64.tar.gz"
      sha256 "8a527e837ac88cf4fe6bc1c515bd90f4c5559326647f3170fb0856c371a75718"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/DaM1eN02/ash/releases/download/v0.3.0/ash-linux-arm64.tar.gz"
      sha256 "36384b30f1491987ba65b1ee5766010e3dcb2e8be2f8afe8cdd342e24082cb3a"
    end
    on_intel do
      url "https://github.com/DaM1eN02/ash/releases/download/v0.3.0/ash-linux-x64.tar.gz"
      sha256 "18a4502c9b454839225992ac59dcee7aae6e062b79e0ba96a0e0dbe4ef3eb131"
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
