class Irrigator < Formula
  desc "Durable local workflows for coding agents"
  homepage "https://irrigator.dev"
  license "MIT"

  # BEGIN GENERATED STABLE RELEASE
  # Frozen runtime commit: ac444a3584e27aa2401a99a10dd0de7e4644f9a2
  # Source SHA-256: e90334627a448255dcfefb2f5085ddb50f70af0673261c997edcfbcc0b736a7f
  version "1.4.1"

  on_macos do
    on_arm do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.1/irrigator-1.4.1-darwin-arm64.tar.gz"
      sha256 "5068af3c406a72d90c5adb009be2c181182408e1e813989ea267141f43477e2f"
    end
    on_intel do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.1/irrigator-1.4.1-darwin-amd64.tar.gz"
      sha256 "fcbece05ceb3c535a7e7ebca660760dbe2b7a01626788995eeb038a9f13b30fb"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.1/irrigator-1.4.1-linux-arm64.tar.gz"
      sha256 "9974d6481857194b8e2beb67c5fc5fa40f106213e6d722539e301f3ac809bc3b"
    end
    on_intel do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.1/irrigator-1.4.1-linux-amd64.tar.gz"
      sha256 "f09317cac5426ab20b4e11f41941ab8f0f9a9eae777a37e37af7627382a79d33"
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
