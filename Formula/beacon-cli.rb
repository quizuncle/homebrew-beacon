class BeaconCli < Formula
  desc "Headless runner for Beacon API bundles - collections and flows in CI"
  homepage "https://beacon.quizuncle.com/"
  url "https://github.com/quizuncle/beacon-releases/releases/download/v0.6.0/beacon-cli-0.6.0.js"
  sha256 "4f9d845dc0e7591fb00da6a57715732b64cd8da8ff5d2b75f8526768dec3b329"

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
