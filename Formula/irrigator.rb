class Irrigator < Formula
  desc "Durable local workflows for coding agents"
  homepage "https://irrigator.dev"
  license "MIT"

  # BEGIN GENERATED STABLE RELEASE
  # Frozen runtime commit: 53077d63e54f200e9594240d48c21e253c7bc9ed
  # Source SHA-256: 4cfc708d16cc00ca2068b551d7b63363be7b5236ee602822ecaca5754848dc49
  version "1.4.2"

  on_macos do
    on_arm do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.2/irrigator-1.4.2-darwin-arm64.tar.gz"
      sha256 "2e8fcbcd6f4fb021da9456e100e63fd535e77aedd77c0ea211e4a9370ba91b79"
    end
    on_intel do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.2/irrigator-1.4.2-darwin-amd64.tar.gz"
      sha256 "1e7a88dbb84d433fb30623d7d48e14fa755298fbd646781b0694b636035ee931"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.2/irrigator-1.4.2-linux-arm64.tar.gz"
      sha256 "18e4468568f345990fca0ea7d03a1a684b827b63dc2f12e8adb3c3385a2fc6be"
    end
    on_intel do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.2/irrigator-1.4.2-linux-amd64.tar.gz"
      sha256 "fc019fc76aa0ae3daf4dbf4f208aaf4dfd11bc203a65ff38616b90d94d9e5a0d"
    end
  end
  # END GENERATED STABLE RELEASE

  head do
    url "https://github.com/grainulation/irrigator.git", branch: "main"
    depends_on "go" => :build
  end

  def install
    if build.head?
      ENV["GOTOOLCHAIN"] = "local"
      ENV["GOWORK"] = "off"
      ENV["CGO_ENABLED"] = "0"
      ENV["GOFLAGS"] = ""
      system "go", "build", "-buildvcs=false", *std_go_args, "."
    else
      bin.install "irrigator"
      pkgshare.install "provenance.json", "SHA256SUMS"
    end
  end

  test do
    ENV["IRRIGATOR_LAUNCH_CONTEXT"] = ""
    ENV["IRRIGATOR_EXECUTOR"] = "local"
    ENV["IRRIGATOR_UI"] = "plain"
    ENV["IRRIGATOR_SESSION_REGISTRY"] = (testpath/"session.json").to_s
    reported_version = shell_output("#{bin}/irrigator version")
    if build.head?
      assert_match(/\A\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?\n\z/, reported_version)
    else
      assert_equal "#{version}\n", reported_version
    end
    system bin/"irrigator", "demo", "--run", testpath/"demo"
    system bin/"irrigator", "export", testpath/"demo", "--out", testpath/"results.json"
    assert_path_exists testpath/"results.json"
  end
end
