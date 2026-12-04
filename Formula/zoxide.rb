class Zoxide < Formula
  desc "Shell extension to navigate your filesystem faster"
  homepage "https://github.com/ajeetdsouza/zoxide"
  url "https://github.com/ajeetdsouza/zoxide/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "86f29b85c02341f05d41407357bb061934ad0e9cb4c620cb14be39bf45a36508"
  license "MIT"

  bottle do
    root_url "https://github.com/metril/homebrew-intel-bottles/releases/download/zoxide-0.11.0"
    sha256 cellar: :any_skip_relocation, sequoia: "ccb09e0e5bc24cac4b21bed5e736b8485354b121f6cf59cb03af25b5ed0d22b3"
  end

  depends_on "metril/intel-bottles/rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    bash_completion.install "contrib/completions/zoxide.bash" => "zoxide"
    zsh_completion.install "contrib/completions/_zoxide"
    fish_completion.install "contrib/completions/zoxide.fish"
    share.install "man"
  end

  test do
    assert_empty shell_output("#{bin}/zoxide add /").strip
    assert_equal "/", shell_output("#{bin}/zoxide query").strip
  end
end
