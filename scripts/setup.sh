#!/usr/bin/env bash
set -euo pipefail

# Keep this list in sync with the mise-wrapped LSP servers configured in
# lua/plugins/nvim-lspconfig.lua (the mise_cmd(...) calls).
# Format: "<mise tool>|<version>" ("latest" unless pinned for a reason).
REQUIRED_MISE_TOOLS=(
	"gem:ruby-lsp|latest"
	"npm:@tailwindcss/language-server|latest"
	"npm:typescript-language-server|latest"
	# Pinned below 7.x: TS 7 is the new native (Go) compiler and no longer
	# ships lib/tsserver.js, which typescript-language-server requires.
	"npm:typescript|6.0.3"
	"elixir-ls|latest"
)

# Languages whose idiomatic version files (.ruby-version, Gemfile, .nvmrc,
# etc.) mise should read, so per-project overrides never need to hardcode a
# version. Keep in sync with lua/config/projects/*.lua usage.
REQUIRED_IDIOMATIC_TOOLS=(
	"ruby"
	"node"
	"elixir"
)

check_only=false
if [[ "${1:-}" == "--check" ]]; then
	check_only=true
fi

fail=0

if ! command -v mise >/dev/null 2>&1; then
	echo "FAIL: mise is not installed (https://mise.jdx.dev)"
	exit 1
fi

idiomatic="$(mise settings get idiomatic_version_file_enable_tools 2>/dev/null || true)"
for tool in "${REQUIRED_IDIOMATIC_TOOLS[@]}"; do
	if echo "$idiomatic" | grep -qw "$tool"; then
		echo "OK: idiomatic version files enabled for $tool"
	elif $check_only; then
		echo "FAIL: idiomatic version files not enabled for $tool (run: mise settings add idiomatic_version_file_enable_tools $tool)"
		fail=1
	else
		echo "FIX: enabling idiomatic version files for $tool"
		mise settings add idiomatic_version_file_enable_tools "$tool"
	fi
done

# `mise which <bin>` requires a resolved runtime (e.g. an active ruby), which
# this repo has none of, so check install state via `mise ls <tool>` instead.
for entry in "${REQUIRED_MISE_TOOLS[@]}"; do
	tool="${entry%%|*}"
	version="${entry##*|}"
	if [[ -n "$(mise ls "$tool" 2>/dev/null)" ]]; then
		echo "OK: $tool is installed"
	elif $check_only; then
		echo "FAIL: $tool is not installed (run: mise use --global $tool@$version)"
		fail=1
	else
		echo "FIX: installing $tool@$version"
		mise use --global "$tool@$version"
	fi
done

exit $fail
