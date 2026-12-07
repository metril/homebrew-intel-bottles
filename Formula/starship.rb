class Starship < Formula
  desc "Cross-shell prompt for astronauts"
  homepage "https://starship.rs/"
  url "https://github.com/starship/starship/archive/refs/tags/v1.28.0.tar.gz"
  sha256 "e9446b85b4cccba158637bbd2b1106d80a85b129f5f3b86605993963174271be"
  license "ISC"
  head "https://github.com/starship/starship.git", branch: "main"

  bottle do
    root_url "https://github.com/metril/homebrew-intel-bottles/releases/download/starship-1.28.0"
    sha256 cellar: :any_skip_relocation, sequoia: "5f0479a8f5341a4a29f23a649812c6fa3637d97757d00996540b2cbdb9ee4da3"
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
