class Bat < Formula
  desc "Clone of cat(1) with syntax highlighting and Git integration"
  homepage "https://github.com/sharkdp/bat"
  url "https://github.com/sharkdp/bat/archive/refs/tags/v0.27.0.tar.gz"
  sha256 "e7da57c30a7bf3c731bbc95d0be29ef14bab9e26ef8f0871df8ccaee241678dc"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1
  head "https://github.com/sharkdp/bat.git", branch: "master"

  bottle do
    root_url "https://github.com/metril/homebrew-intel-bottles/releases/download/bat-0.27.0"
    sha256 cellar: :any, sequoia: "e3c96eaf5157f5ab0e980f86a85ccd29111df561484bc86b969fa00e77212e9e"
  end

  depends_on "pkgconf" => :build
  depends_on "metril/intel-bottles/rust" => :build
  depends_on "metril/intel-bottles/oniguruma"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RUSTONIG_DYNAMIC_LIBONIG"] = "1"
    ENV["RUSTONIG_SYSTEM_LIBONIG"] = "1"
    # Generate assets outside Cargo's version-dependent build directories.
    ENV["BAT_ASSETS_GEN_DIR"] = buildpath

    system "cargo", "install", *std_cargo_args

    man1.install buildpath/"assets/manual/bat.1"
    generate_completions_from_executable(bin/"bat", "--completion")
  end

  test do
    require "utils/linkage"

    pdf = test_fixtures("test.pdf")
    output = shell_output("#{bin}/bat #{pdf} --color=never")
    assert_match "Homebrew test", output

    library = formula_opt_lib("oniguruma")/shared_library("libonig")
    assert Utils.binary_linked_to_library?(bin/"bat", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end
