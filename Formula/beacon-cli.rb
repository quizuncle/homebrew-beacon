class BeaconCli < Formula
  desc "Headless runner for Beacon API bundles - collections and flows in CI"
  homepage "https://beacon.quizuncle.com/"
  url "https://github.com/quizuncle/beacon-releases/releases/download/v0.6.1/beacon-cli-0.6.1.js"
  sha256 "eaf1ca8903a712a71b8dbc47d12ad0f05553e2f315dabf20571de269eb11e2ef"

  # The artifact is a single esbuild bundle with a #!/usr/bin/env node shebang and no
  # dependencies of its own; it needs a Node >= 20 runtime and nothing else.
  depends_on "node"

  def install
    # A non-archive download is staged under the URL's own basename.
    libexec.install "beacon-cli-#{version}.js" => "beacon-cli.js"

    # A wrapper rather than a symlink to the shebanged file: the shebang resolves
    # `node` off the user's PATH, which on a machine without one (or with an ancient
    # one) fails at run time. This pins the Node this formula depends on.
    (bin/"beacon").write <<~SH
      #!/bin/bash
      exec "#{formula_opt_bin("node")}/node" "#{libexec}/beacon-cli.js" "$@"
    SH
    chmod 0755, bin/"beacon"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/beacon --version")
  end
end
