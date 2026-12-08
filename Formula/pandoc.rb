class Pandoc < Formula
  desc "Swiss-army knife of markup format conversion"
  homepage "https://pandoc.org/"
  url "https://github.com/jgm/pandoc/archive/refs/tags/3.14.tar.gz"
  sha256 "e4c4292642531b94793c2f5dea38f3b8d5424b2d048818a4d047f8b8320b999a"
  license "GPL-2.0-or-later"
  compatibility_version 10
  head "https://github.com/jgm/pandoc.git", branch: "main"

  bottle do
    root_url "https://github.com/metril/homebrew-intel-bottles/releases/download/pandoc-3.14"
    sha256 cellar: :any, sequoia: "503ee49c2b5542a2a1720e82f75b5992d221b3b97ffd76392dec2741fca8e9d9"
  end

  depends_on "metril/intel-bottles/cabal-install" => :build
  depends_on "metril/intel-bottles/ghc" => :build
  depends_on "metril/intel-bottles/gmp"

  uses_from_macos "unzip" => :build # for cabal install
  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Workaround to build aeson with GHC 9.14, https://github.com/haskell/aeson/issues/1155
    system "cabal", "v2-configure", "--allow-newer=base,containers,template-haskell", "--constraint=pandoc +http"
    system "cabal", "v2-update"
    system "cabal", "v2-install", "--only-download", *std_cabal_v2_args, "pandoc-cli"
  end

  def install
    system "cabal", "v2-install", *std_cabal_v2_args, "pandoc-cli"
    generate_completions_from_executable(bin/"pandoc", "--bash-completion",
                                         shells: [:bash], shell_parameter_format: :none)
    man1.install "pandoc-cli/man/pandoc.1"
  end

  test do
    input_markdown = <<~MARKDOWN
      # Homebrew

      A package manager for humans. Cats should take a look at Tigerbrew.
    MARKDOWN
    expected_html = <<~HTML
      <h1 id="homebrew">Homebrew</h1>
      <p>A package manager for humans. Cats should take a look at
      Tigerbrew.</p>
    HTML
    assert_equal expected_html, pipe_output("#{bin}/pandoc -f markdown -t html5", input_markdown, 0)
  end
end
