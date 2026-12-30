class BibleImport < Formula
  include Language::Python::Virtualenv

  desc "Import custom Bibles into ProPresenter"
  homepage "https://github.com/martijnlentink/propresenter-custom-bibles"
  url "https://github.com/martijnlentink/propresenter-custom-bibles/archive/refs/tags/2026-12-30.tar.gz"
  sha256 "6ec15250fb7278289bdb332bbb5e1c414680fbed56d06b3abb0a06e109e150c5"

  livecheck do
    url :stable
    strategy :github_latest
    regex(/^v?(\d+(?:[.-]\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/bevanjkay/formulae"
    manifest_sha256 "1ed31daec2af8266e8ea84d0910c7f93e648b43a51467e67fa84ab1646e9de4a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0385de3f946e5d11a97715cbde5ac2629f3f5919e813a05a0b8c4130f118dedf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f8e51ac7722e1c672461c58666dc5a139a0155fa6f0cae1c15e9f1d8088a062e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d56d7f9e95df1b8ef746a60b58a033cf91d7a50b561e3b2114101374b8cfda7e"
    sha256 cellar: :any,                 arm64_linux:       "3aa27085ae42dabd8f52d3714b4952db910d0affa3e8612c880375ace7871893"
    sha256 cellar: :any,                 x86_64_linux:      "a788103e272e433e69b6446c657bea84a3f312805fab637220f0d72d0165bfd4"
  end

  depends_on "certifi" => :no_linkage
  depends_on "python-packaging" => :no_linkage
  depends_on "python@3.14"
  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  resource "altgraph" do
    url "https://files.pythonhosted.org/packages/7e/f8/97fdf103f38fed6792a1601dbc16cc8aac56e7459a9fff08c812d8ae177a/altgraph-0.17.5.tar.gz"
    sha256 "c87b395dd12fabde9c99573a9749d67da8d29ef9de0125c7f536699b4a9bc9e7"

    livecheck do
      url :url
    end
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"

    livecheck do
      url :url
    end
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"

    livecheck do
      url :url
    end
  end

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz"
    sha256 "6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6"

    livecheck do
      url :url
    end
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"

    livecheck do
      url :url
    end
  end

  resource "macholib" do
    url "https://files.pythonhosted.org/packages/10/2f/97589876ea967487978071c9042518d28b958d87b17dceb7cdc1d881f963/macholib-1.16.4.tar.gz"
    sha256 "f408c93ab2e995cd2c46e34fe328b130404be143469e41bc366c807448979362"

    livecheck do
      url :url
    end
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"

    livecheck do
      url :url
    end
  end

  resource "pyinstaller" do
    url "https://files.pythonhosted.org/packages/63/41/f90302845945abd4ed647933ff5ee7c6ac93983187be67f897b6cb613331/pyinstaller-6.22.3.tar.gz"
    sha256 "05eb2f5615503e72939a7224d68b4aff572c6b0438ee4a17d0a4b481f399362d"

    livecheck do
      url :url
    end
  end

  resource "pyinstaller-hooks-contrib" do
    url "https://files.pythonhosted.org/packages/3f/e8/6b548b5b5a43e830406ba8bbcaffaa15e1488d4ea5f5abd774db96976d0b/pyinstaller_hooks_contrib-2026.11.tar.gz"
    sha256 "f7e95f6fccc8a7120464fb3cd2bcaad8e89009665290cedb1e72231fc0314de8"

    livecheck do
      url :url
    end
  end

  resource "regex" do
    url "https://files.pythonhosted.org/packages/be/04/1620d9acec2b464f5d717e317d08536d5066dc925f674cefeec1d537bc63/regex-2026.12.31.tar.gz"
    sha256 "b6ff5c559a38a51b30680c00c267e80c79ab358ab81efb012ed6f58d4ae6e8a4"

    livecheck do
      url :url
    end
  end

  resource "requests" do
    url "https://files.pythonhosted.org/packages/ac/c3/e2a2b89f2d3e2179abd6d00ebd70bff6273f37fb3e0cc209f48b39d00cbf/requests-2.34.2.tar.gz"
    sha256 "f288924cae4e29463698d6d60bc6a4da69c89185ad1e0bcc4104f584e960b9ed"

    livecheck do
      url :url
    end
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"

    livecheck do
      url :url
    end
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"

    livecheck do
      url :url
    end
  end

  resource "urllib3" do
    url "https://files.pythonhosted.org/packages/d4/a4/bbf89623456fed491a6620fb1983795ae40d3bdd29baa3816895f4047240/urllib3-2.8.1.tar.gz"
    sha256 "e7d3300530d62cdca7358781619e2d9ec169098e948ec0a2c5bef45b652f6b95"

    livecheck do
      url :url
    end
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"

    livecheck do
      url :url
    end
  end

  def install
    inreplace "bible_import.spec",
              "target_arch='arm64' if sys.platform == 'darwin' else None,",
              "target_arch=None,"

    venv = virtualenv_create(buildpath, python3)
    venv.pip_install resources

    system "bin/pyinstaller", "bible_import.spec"
    bin.install "dist/bible_import" => "bible-import"
  end

  test do
    # The application creates a download folder in the current working directory
    # after initialisation. This test checks if the folder is created.
    fork do
      system bin/"bible-import"
    end
    sleep 20
    assert_path_exists testpath/"download"
  end
end
