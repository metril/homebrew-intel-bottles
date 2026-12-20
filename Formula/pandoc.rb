class Pandoc < Formula
  desc "Swiss-army knife of markup format conversion"
  homepage "https://pandoc.org/"
  url "https://github.com/jgm/pandoc/archive/refs/tags/3.15.tar.gz"
  sha256 "c41e209961b9efa4323996253178e2f649920c780539de7f4625db49c31cbb50"
  license "GPL-2.0-or-later"
  compatibility_version 11
  head "https://github.com/jgm/pandoc.git", branch: "main"

  bottle do
    root_url "https://github.com/metril/homebrew-intel-bottles/releases/download/pandoc-3.15"
    sha256 cellar: :any, sequoia: "78df7b3679909680dcbb0f656bca62a4f50fe689049d326ff01104c87ee5bf18"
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
    # Disable bundled zlib
    inreplace "cabal.project", "flags: +bundled-c-zlib", "flags: -bundled-c-zlib"

    system "cabal", "v2-configure", "--constraint=pandoc +http"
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
