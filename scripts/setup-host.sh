#!/usr/bin/env bash
set -euo pipefail

# ── setup-host.sh ──────────────────────────────────────────────────
# Prompts for a hostname and username, then updates all Nix config
# files to replace the default "example" references.
#
# Usage:
#   ./scripts/setup-host.sh                      # interactive
#   ./scripts/setup-host.sh myhost myuser        # non-interactive
# ───────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# ── Helpers ────────────────────────────────────────────────────────

die() { echo "error: $*" >&2; exit 1; }

prompt() {
  local -r prompt_msg="$1"
  local -r default="$2"
  if [[ -n "${HOSTNAME:-}" ]]; then
    printf '%s [%s]: ' "$prompt_msg" "$default"
  else
    printf '%s: ' "$prompt_msg"
  fi
  read -r input
  echo "${input:-$default}"
}

sed_file() {
  # Portable sed in-place (macOS / Linux compatible)
  if command -v sed &>/dev/null && sed --version &>/dev/null 2>&1; then
    sed -i '' "$@"
  else
    sed -i "$@"
  fi
}

# ── Input ──────────────────────────────────────────────────────────

HOSTNAME_ARG="${1:-}"
USERNAME_ARG="${2:-}"

if [[ -z "$HOSTNAME_ARG" ]]; then
  HOSTNAME_ARG="$(prompt "Enter hostname" "")"
fi

if [[ -z "$USERNAME_ARG" ]]; then
  USERNAME_ARG="$(prompt "Enter username" "")"
fi

# Validate hostname
if [[ -z "$HOSTNAME_ARG" ]]; then
  die "Hostname is required."
fi
if [[ ! "$HOSTNAME_ARG" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]]; then
  die "Invalid hostname '$HOSTNAME_ARG'. Must be lowercase alphanumeric with hyphens (e.g. pentest-kali)."
fi

# Validate username
if [[ -z "$USERNAME_ARG" ]]; then
  die "Username is required."
fi
if [[ ! "$USERNAME_ARG" =~ ^[a-z_]([a-z0-9_-]*)$ ]]; then
  die "Invalid username '$USERNAME_ARG'. Must start with lowercase letter or underscore, followed by lowercase letters, digits, underscores or hyphens."
fi

NEW_HOST="$HOSTNAME_ARG"
NEW_USER="$USERNAME_ARG"

# ── Files to update ───────────────────────────────────────────────

FLAKE_NIX="$REPO_DIR/flake.nix"
CONFIG_NIX="$REPO_DIR/hosts/default/configuration.nix"
HOME_NIX="$REPO_DIR/hosts/default/home.nix"
TESTER_NIX="$REPO_DIR/modules/nixos/tester.nix"

for f in "$FLAKE_NIX" "$CONFIG_NIX" "$HOME_NIX" "$TESTER_NIX"; do
  [[ -f "$f" ]] || die "File not found: $f"
done

# ── Apply replacements ────────────────────────────────────────────

echo "→ Updating host config to: $NEW_HOST"

# flake.nix:  example = nixpkgs.lib.nixosSystem  →  $NEW_HOST = nixpkgs.lib.nixosSystem
sed_file "s/^        example = nixpkgs\.lib\.nixosSystem/        ${NEW_HOST} = nixpkgs.lib.nixosSystem/" "$FLAKE_NIX"

# configuration.nix: three occurrences
sed_file "s/userName = \"example\"/userName = \"${NEW_USER}\"/" "$CONFIG_NIX"
sed_file "s/hostName = \"example\"/hostName = \"${NEW_HOST}\"/" "$CONFIG_NIX"
sed_file 's/AllowUsers = \[ "example" \]/AllowUsers = [ "'"${NEW_USER}"'" ]/' "$CONFIG_NIX"

# home.nix: two occurrences
sed_file "s/home\.username = \"example\"/home.username = \"${NEW_USER}\"/" "$HOME_NIX"
sed_file "s/home\.homeDirectory = \"\/home\/example\"/home.homeDirectory = \"\/home\/${NEW_USER}\"/" "$HOME_NIX"

# tester.nix: default value
sed_file "s/default = \"example\"/default = \"${NEW_USER}\"/" "$TESTER_NIX"

echo "✓ Done. All references updated."
echo ""
echo "Next steps:"
echo "  1. Run   ./scripts/copy-hw-config.sh   to pull hardware config"
echo "  2. Run   sudo nixos-rebuild switch --flake .#${NEW_HOST}"
