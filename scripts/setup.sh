#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   bash scripts/setup.sh          install whatever is missing, then run every check
#   bash scripts/setup.sh --check  change nothing; print FAIL lines and exit non-zero on problems
#
# Supports Omarchy/Arch (pacman), macOS (Homebrew) and Debian (apt). Written for bash 3.2 so it
# runs on macOS's stock bash: no associative arrays, no mapfile.

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Commands the config needs, with the package that provides each one per platform:
# "<command>|<pacman>|<brew>|<apt>". "-" means that platform gets it another way (see
# install_special_cases and DEBIAN_MISE_TOOLS).
REQUIRED_COMMANDS=(
	"nvim|neovim|neovim|-"
	"git|git|git|git"
	"make|base-devel|-|build-essential"
	"cc|base-devel|-|build-essential"
	"curl|curl|curl|curl"
	"unzip|unzip|unzip|unzip"
	"tar|tar|-|tar"
	"rg|ripgrep|ripgrep|ripgrep"
	"fd|fd|fd|fd-find"
	"lazygit|lazygit|lazygit|lazygit"
	"tree-sitter|tree-sitter-cli|tree-sitter-cli|-"
	"mise|mise|mise|-"
)

# Global mise tools: node (for Mason's npm-based servers) plus every mise_cmd(...) server in
# lua/plugins/nvim-lspconfig.lua. Format: "<tool>|<version>". ruby-lsp is deliberately absent; its
# launcher installs it into each project's Ruby (see AGENTS.md).
REQUIRED_MISE_TOOLS=(
	"node|lts"
	"npm:@tailwindcss/language-server|latest"
	"npm:typescript-language-server|latest"
	# Pinned below 7.x: TS 7 is the new native (Go) compiler and no longer
	# ships lib/tsserver.js, which typescript-language-server requires.
	"npm:typescript|6.0.3"
	"elixir-ls|latest"
)

# Debian stable's neovim (0.10) and tree-sitter-cli (0.22) are older than this config needs, so
# Debian gets both from mise instead of apt.
DEBIAN_MISE_TOOLS=(
	"neovim|0.12"
	"tree-sitter|latest"
)

# Languages whose idiomatic version files (.ruby-version, Gemfile, .nvmrc) mise must read, so
# project overrides never hardcode a version.
REQUIRED_IDIOMATIC_TOOLS=(ruby node elixir)

check_only=false
if [[ "${1:-}" == "--check" ]]; then
	check_only=true
fi

export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"

fail=0
failed() {
	echo "FAIL: $*"
	fail=1
}

detect_platform() {
	if [[ "$(uname -s)" == "Darwin" ]]; then
		echo brew
	elif command -v pacman >/dev/null 2>&1; then
		echo pacman
	elif command -v apt-get >/dev/null 2>&1; then
		echo apt
	else
		echo unsupported
	fi
}

has_command() {
	if [[ "$1" == "fd" ]]; then
		command -v fd >/dev/null 2>&1 || command -v fdfind >/dev/null 2>&1
	else
		command -v "$1" >/dev/null 2>&1
	fi
}

mise_tools() {
	local entry
	for entry in "${REQUIRED_MISE_TOOLS[@]}"; do
		echo "$entry"
	done
	if [[ "$platform" == "apt" ]]; then
		for entry in "${DEBIAN_MISE_TOOLS[@]}"; do
			echo "$entry"
		done
	fi
}

install_system_packages() {
	local column packages="" entry command package
	case "$platform" in
		pacman) column=2 ;;
		brew) column=3 ;;
		apt) column=4 ;;
	esac

	for entry in "${REQUIRED_COMMANDS[@]}"; do
		command="${entry%%|*}"
		package="$(echo "$entry" | cut -d'|' -f"$column")"
		if has_command "$command" || [[ "$package" == "-" ]]; then
			continue
		fi
		case " $packages " in
			*" $package "*) ;;
			*) packages="$packages $package" ;;
		esac
	done

	if [[ -z "$packages" ]]; then
		return
	fi
	echo "FIX: installing$packages"
	case "$platform" in
		pacman) sudo pacman -S --needed --noconfirm $packages ;;
		brew) brew install $packages ;;
		apt) sudo apt-get update && sudo apt-get install -y $packages ;;
	esac
}

install_special_cases() {
	if [[ "$platform" == "brew" ]] && ! has_command cc; then
		echo "FIX: installing the Xcode Command Line Tools (make, cc)"
		xcode-select --install || true
		echo "Finish the Xcode Command Line Tools installer, then re-run this script."
		exit 1
	fi
	if [[ "$platform" == "apt" ]] && ! has_command mise; then
		echo "FIX: installing mise with the official installer (https://mise.run)"
		curl -fsSL https://mise.run | sh
		echo "NOTE: activate mise in your shell (https://mise.jdx.dev/getting-started.html) so nvim"
		echo "      and the other mise tools are on PATH in new terminals."
	fi
}

install_mise_setup() {
	local enabled tool entry version
	enabled="$(mise settings get idiomatic_version_file_enable_tools 2>/dev/null || true)"
	for tool in "${REQUIRED_IDIOMATIC_TOOLS[@]}"; do
		if ! echo "$enabled" | grep -qw "$tool"; then
			echo "FIX: enabling idiomatic version files for $tool"
			mise settings add idiomatic_version_file_enable_tools "$tool"
		fi
	done

	for entry in $(mise_tools); do
		tool="${entry%%|*}"
		version="${entry##*|}"
		if [[ -z "$(mise ls "$tool" 2>/dev/null)" ]]; then
			echo "FIX: installing $tool@$version"
			mise use --global "$tool@$version"
		fi
	done
}

install_nvim_plugins() {
	echo "Restoring plugins to lazy-lock.json"
	nvim --headless "+Lazy! restore" +qa
	echo "Installing Mason tools and treesitter parsers"
	nvim --headless -c "luafile $repo_dir/scripts/install.lua"
}

run_checks() {
	local entry command enabled tool version
	for entry in "${REQUIRED_COMMANDS[@]}"; do
		command="${entry%%|*}"
		if has_command "$command"; then
			echo "OK: $command"
		else
			failed "$command is not installed (run: bash scripts/setup.sh)"
		fi
	done

	if has_command mise; then
		enabled="$(mise settings get idiomatic_version_file_enable_tools 2>/dev/null || true)"
		for tool in "${REQUIRED_IDIOMATIC_TOOLS[@]}"; do
			if echo "$enabled" | grep -qw "$tool"; then
				echo "OK: mise reads idiomatic version files for $tool"
			else
				failed "mise doesn't read idiomatic version files for $tool (run: bash scripts/setup.sh)"
			fi
		done

		for entry in $(mise_tools); do
			tool="${entry%%|*}"
			version="${entry##*|}"
			if [[ -n "$(mise ls "$tool" 2>/dev/null)" ]]; then
				echo "OK: mise tool $tool"
			else
				failed "mise tool $tool is not installed (run: mise use --global $tool@$version)"
			fi
		done
	fi

	if ! has_command nvim; then
		return
	fi
	if ! nvim --clean --headless -c 'if !has("nvim-0.12") | cquit 1 | endif' -c qa; then
		failed "nvim is older than 0.12: $(nvim --version | head -1)"
		return
	fi
	echo "OK: $(nvim --version | head -1)"
	if ! nvim --headless -c "luafile $repo_dir/scripts/check.lua"; then
		fail=1
	fi
}

platform="$(detect_platform)"
if [[ "$platform" == "unsupported" ]]; then
	echo "FAIL: unsupported platform; this script knows pacman, Homebrew and apt"
	exit 1
fi

if ! $check_only; then
	install_system_packages
	install_special_cases
	install_mise_setup
	install_nvim_plugins
fi

run_checks
exit $fail
