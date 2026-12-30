class Openassembler < Formula
  include Language::Python::Virtualenv

  desc "Compiler from Python, CUDA C/C++, and PTX to NVIDIA SASS"
  homepage "https://github.com/lucialuka/OpenAssembler"
  url "https://github.com/lucialuka/OpenAssembler/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "2e03df71abda06901598ad2287e2762a2a2f6e5b0c27b9b994abb730a02aa575"
  license "Apache-2.0"
  head "https://github.com/lucialuka/OpenAssembler.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "python@3.15"

  # pip needs network access to fetch the hatchling build backend.
  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    version_output = shell_output("#{bin}/openassembler --version")
    assert_match "openassembler", version_output
    assert_match version.to_s, version_output unless build.head?

    (testpath/"vector_add.ptx").write <<~PTX
      .version 8.7
      .target sm_80
      .address_size 64

      .visible .entry vector_add(.param .u64 a, .param .u64 b, .param .u64 out, .param .u32 n)
      {
          ret;
      }
    PTX

    output = shell_output("#{bin}/openassembler inspect #{testpath}/vector_add.ptx")
    assert_match "native frontend", output
    assert_match "ptx: vector_add.ptx", output

    system libexec/"bin/python", "-c", <<~PYTHON
      from openassembler.isa.encode import Encoder
      assert Encoder("sm_80").encode("NOP")
    PYTHON
  end
end
