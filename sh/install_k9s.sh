#!/usr/bin/env bash
set -euo pipefail

read -rp "Insert Version (e.g. 0.32.5, Enter for latest): " ver
if [[ -z "${ver}" ]]; then
  ver="$(curl -fsSL https://api.github.com/repos/derailed/k9s/releases/latest | python3 -c 'import sys,json; print(json.load(sys.stdin)["tag_name"].lstrip("v"))')"
fi
ver="${ver#v}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

URL="https://github.com/derailed/k9s/releases/download/v${ver}/k9s_Linux_amd64.tar.gz"
echo "Downloading ${URL} ..."
curl -fsSL "${URL}" -o "${TMP_DIR}/k9s.tar.gz"
tar -zxf "${TMP_DIR}/k9s.tar.gz" -C "${TMP_DIR}"
mkdir -p "${HOME}/.local/bin"
mv "${TMP_DIR}/k9s" "${HOME}/.local/bin/k9s"
chmod +x "${HOME}/.local/bin/k9s"

echo "Installed: $("${HOME}/.local/bin/k9s" version --short 2>/dev/null | head -n 1 || echo "v${ver}")"
# export PATH=$PATH:$HOME/.local/bin
