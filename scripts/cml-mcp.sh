#!/usr/bin/env bash
# Launch the CML MCP server proxy (mcp-remote) with settings from .env.
# Used by .mcp.json so it works from the CLI and the VS Code extension alike.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

: "${CML_MCP_URL:?CML_MCP_URL is not set (see .env.example)}"

# Build the header from username/password unless CML_AUTH_HEADER is given.
if [[ -z "${CML_AUTH_HEADER:-}" ]]; then
  : "${CML_USERNAME:?CML_USERNAME is not set}"
  : "${CML_PASSWORD:?CML_PASSWORD is not set}"
  CML_AUTH_HEADER="Basic $(printf '%s' "$CML_USERNAME:$CML_PASSWORD" | base64)"
fi
export CML_AUTH_HEADER

# Node does not use the macOS keychain for a locally trusted self-signed cert,
# so hand it the certificate as a PEM. Use CML_CA_BUNDLE if set; otherwise
# export the server's certificate, but only keep it if macOS already trusts it.
if [[ -z "${NODE_EXTRA_CA_CERTS:-}" ]]; then
  if [[ -n "${CML_CA_BUNDLE:-}" ]]; then
    export NODE_EXTRA_CA_CERTS="$CML_CA_BUNDLE"
  elif [[ "$(uname)" == "Darwin" ]]; then
    HOST="$(printf '%s' "$CML_MCP_URL" | sed -E 's#https?://([^/:]+).*#\1#')"
    PEM="$ROOT/.certs/cml-ca.pem"
    mkdir -p "$ROOT/.certs"
    openssl s_client -connect "$HOST:443" -servername "$HOST" </dev/null 2>/dev/null |
      openssl x509 -out "$PEM" 2>/dev/null || true
    if [[ -s "$PEM" ]] && security verify-cert -c "$PEM" -p ssl -s "$HOST" >/dev/null 2>&1; then
      export NODE_EXTRA_CA_CERTS="$PEM"
    else
      echo "CML certificate is not trusted by macOS; set CML_CA_BUNDLE." >&2
    fi
  fi
fi

exec npx -y mcp-remote "$CML_MCP_URL" --header "X-Authorization:${CML_AUTH_HEADER}"
