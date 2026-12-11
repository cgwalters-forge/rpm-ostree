#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
# Verify container build flows
set -euo pipefail

examples=(tailscale replace-kernel)
set -x

workdir=${PWD}
for example in "${examples[@]}"; do
    cd coreos-layering-examples/${example}
    # Inject our code
    tar xvf ${workdir}/install.tar
    sed -ie 's,^\(FROM .*\),\1\nADD usr/ /usr/,' Containerfile
    # The deprecated `ostree container commit` needs an ostree repo in the
    # image, which fedora-coreos images no longer ship starting with Fedora 45.
    sed -i -z 's, *&& *\\\n *ostree container commit,,' Containerfile
    git diff

    # Our built binaries are using testing-devel, which might be a different
    # Fedora major version for example
    podman build --from quay.io/fedora/fedora-coreos:stable -t localhost/fcos-$example .
    cd ${workdir}
done

echo ok container image integration
