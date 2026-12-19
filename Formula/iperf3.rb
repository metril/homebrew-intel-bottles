class Iperf3 < Formula
  desc "Update of iperf: measures TCP, UDP, and SCTP bandwidth"
  homepage "https://github.com/esnet/iperf"
  url "https://downloads.es.net/pub/iperf/iperf-3.22.2.tar.gz"
  sha256 "b9c1cc6c7e16152e0fff7921bd3a88d9d242c4670edf4df6ef815e89d9b260a4"
  license "BSD-3-Clause"

  livecheck do
    url "https://downloads.es.net/pub/iperf/"
    regex(/href=.*?iperf[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/metril/homebrew-intel-bottles/releases/download/iperf3-3.22.2"
    sha256 cellar: :any, sequoia: "c1814df0cd911b88ed9889a5f2e1e0340da71ac7de6fa6186d434c8f2ad0a2fa"
  end

  head do
    url "https://github.com/esnet/iperf.git", branch: "master"

    depends_on "metril/intel-bottles/autoconf" => :build
    depends_on "metril/intel-bottles/automake" => :build
    depends_on "metril/intel-bottles/libtool" => :build
  end

  depends_on "metril/intel-bottles/openssl@4"

  allow_network_access! :test

  def install
    system "./bootstrap.sh" if build.head?
    openssl_prefix = dep("openssl").opt_prefix
    system "./configure", "--disable-silent-rules",
                          "--disable-profiling",
                          "--with-openssl=#{openssl_prefix}",
                          *std_configure_args
    system "make", "clean" # there are pre-compiled files in the tarball
    system "make", "install"
  end

  test do
    port = free_port
    with_test_process(bin/"iperf3", "--server", "--port", port.to_s, signal: "INT") do
      sleep 1
      assert_match "Bitrate", shell_output("#{bin}/iperf3 --client 127.0.0.1 --port #{port} --time 1")
    end
  end
end
