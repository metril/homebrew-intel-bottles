class Starship < Formula
  desc "Cross-shell prompt for astronauts"
  homepage "https://starship.rs/"
  url "https://github.com/starship/starship/archive/refs/tags/v1.28.1.tar.gz"
  sha256 "5594f98715739cd399f5ffccedafe1ae3b159985d8bcd6cbc73ccf7e1b2c2c34"
  license "ISC"
  head "https://github.com/starship/starship.git", branch: "main"

  bottle do
    root_url "https://github.com/metril/homebrew-intel-bottles/releases/download/starship-1.28.1"
    sha256 cellar: :any_skip_relocation, sequoia: "192cb124bf3af821cbf99bbf6a6cabee565e719118d87d6493f646774a9c5b10"
  end

  depends_on "metril/intel-bottles/cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "metril/intel-bottles/rust" => :build

  on_linux do
    depends_on "dbus"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"starship", "completions")
  end

  test do
    ENV["STARSHIP_CONFIG"] = ""
    assert_equal "[1;32m❯[0m ", shell_output("#{bin}/starship module character")
  end
end
