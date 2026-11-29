class Irrigator < Formula
  desc "Durable local workflows for coding agents"
  homepage "https://irrigator.dev"
  license "MIT"

  # BEGIN GENERATED STABLE RELEASE
  # Frozen runtime commit: 378e393d8f67e98468413a90c330986173ee1ed2
  # Source SHA-256: d6fa60276a6a7ff7bd4b332367dc9a26abe664642a1d465b5d0dbe60c2000288
  version "1.4.0"

  on_macos do
    on_arm do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.0/irrigator-1.4.0-darwin-arm64.tar.gz"
      sha256 "dba54160ebc5df22ae597390bff6af7dc8afdefddf8c605914dd8675ff9023a6"
    end
    on_intel do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.0/irrigator-1.4.0-darwin-amd64.tar.gz"
      sha256 "ffc58563470ed3df5fe1a0c94487d034f4578016888c4ace40d52cfe61b6c264"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.0/irrigator-1.4.0-linux-arm64.tar.gz"
      sha256 "cc22418142e33af3b40d91caf5f09c87f6e220aa4b23d700276cbe845f2ecab9"
    end
    on_intel do
      url "https://github.com/grainulation/irrigator/releases/download/v1.4.0/irrigator-1.4.0-linux-amd64.tar.gz"
      sha256 "8a3cb6228ffc53700a9ecfd8122fcce39879ba77c3a497629928b70d24f13e6d"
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
