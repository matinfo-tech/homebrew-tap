class PiiAirlock < Formula
  include Language::Python::Virtualenv

  desc "Local privacy gateway that keeps PII out of LLM traffic"
  homepage "https://pii-airlock.matinfo.tech/"
  url "https://files.pythonhosted.org/packages/99/c2/8aee943efac9c08154fd62d912c8a136e11d41aa71e33afb7a0170e06380/pii_airlock-0.10.0.tar.gz"
  sha256 "cf03899028c8df86853cca52c937c36755bcaeed0e580a335af0de97f3012103"
  license "MIT"

  depends_on "python@3.14"

  # cryptography publishes no Intel macOS wheel since 49.0: pip builds it from source.
  on_intel do
    depends_on "rust" => :build
    depends_on "openssl@3"
  end

  def install
    # spaCy, Presidio and cryptography ship binary wheels with a long native
    # dependency tree: install them into one venv from PyPI rather than
    # vendoring every wheel as a `resource` block.
    # python@3.14, not the newest Python: spaCy 3.8 cannot load models on 3.15.
    virtualenv_create(libexec, "python3.14")
    system libexec/"bin/python", "-m", "pip", "install", buildpath
    bin.install_symlink libexec/"bin/pii-airlock"
  end

  def caveats
    <<~EOS
      Detection needs spaCy models (not bundled). Download them once:
        pii-airlock download-models
      From 0.9.0 they are stored in ~/.local/share/pii-airlock/models, outside
      Homebrew's prefix, so `brew upgrade` keeps them. Check the setup with:
        pii-airlock doctor
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pii-airlock --version")
  end
end
