#!/bin/sh
set -eu

UPSTREAM_REPO="https://github.com/pingdotgg/t3code.git"
UPSTREAM_TAG="v0.1.17-nightly.20261212.6133"
UPSTREAM_SHA="12b85feed0ca0ed922b433599cbdb60f08a69703"

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
CODE_PATCH="$SCRIPT_DIR/patches/working-overview.patch"
I18N_PATCH="$SCRIPT_DIR/patches/working-overview-i18n.patch"

CUSTOM_ROOT="$HOME/.t3/custom-frontends"
INSTALL_DIR="$CUSTOM_ROOT/working-overview"
SRC_DIR="$CUSTOM_ROOT/.working-overview-src"
MARKER=".working-overview"

die() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    die "required command not found: $1 ($2)"
  fi
}

need_cmd git "install Git first"
need_cmd vp "install Vite+ first: https://viteplus.dev"

[ -f "$CODE_PATCH" ] || die "missing patch file: $CODE_PATCH"
[ -f "$I18N_PATCH" ] || die "missing patch file: $I18N_PATCH"
[ -n "${HOME:-}" ] || die "HOME is not set"
[ ! -L "$CUSTOM_ROOT" ] || die "refusing symlinked destination parent: $CUSTOM_ROOT"
[ ! -L "$INSTALL_DIR" ] || die "refusing symlinked install directory: $INSTALL_DIR"
[ ! -L "$SRC_DIR" ] || die "refusing symlinked source directory: $SRC_DIR"

if [ -e "$INSTALL_DIR" ] && [ ! -f "$INSTALL_DIR/$MARKER" ] && [ -n "$(ls -A "$INSTALL_DIR" 2>/dev/null || true)" ]; then
  die "refusing to replace non-empty directory without $MARKER marker: $INSTALL_DIR"
fi
if [ -e "$SRC_DIR" ] && [ ! -f "$SRC_DIR/$MARKER" ] && [ -n "$(ls -A "$SRC_DIR" 2>/dev/null || true)" ]; then
  die "refusing to replace non-empty directory without $MARKER marker: $SRC_DIR"
fi

STAGING_DIR=""
BACKUP_DIR=""
cleanup() {
  [ -n "$STAGING_DIR" ] && rm -rf "$STAGING_DIR"
  if [ -n "$BACKUP_DIR" ] && [ -e "$BACKUP_DIR" ]; then
    # Interrupted between moving the old build aside and installing the new
    # one: put the previous build back instead of deleting it.
    if [ ! -e "$INSTALL_DIR" ]; then
      mv "$BACKUP_DIR" "$INSTALL_DIR" || printf 'warning: previous build left at %s\n' "$BACKUP_DIR" >&2
    else
      rm -rf "$BACKUP_DIR"
    fi
  fi
  return 0
}
trap cleanup EXIT
trap 'exit 130' HUP INT TERM

mkdir -p "$CUSTOM_ROOT"

if [ -d "$SRC_DIR/.git" ]; then
  printf 'Resetting cached upstream checkout (%s)...\n' "$UPSTREAM_TAG"
  git -C "$SRC_DIR" fetch --depth 1 origin "refs/tags/$UPSTREAM_TAG:refs/tags/$UPSTREAM_TAG"
  git -C "$SRC_DIR" reset --hard "$UPSTREAM_TAG"
  git -C "$SRC_DIR" clean -fdx -e node_modules -e '*/node_modules' -e "$MARKER"
else
  rm -rf "$SRC_DIR"
  printf 'Cloning upstream T3 Code at %s...\n' "$UPSTREAM_TAG"
  git clone --depth 1 --branch "$UPSTREAM_TAG" "$UPSTREAM_REPO" "$SRC_DIR"
  : > "$SRC_DIR/$MARKER"
fi

ACTUAL_SHA="$(git -C "$SRC_DIR" rev-parse HEAD)"
if [ "$ACTUAL_SHA" != "$UPSTREAM_SHA" ]; then
  die "upstream tag $UPSTREAM_TAG resolved to $ACTUAL_SHA, expected $UPSTREAM_SHA"
fi

printf 'Applying Working Overview patches...\n'
git -C "$SRC_DIR" apply "$CODE_PATCH" "$I18N_PATCH"

printf 'Installing dependencies with Vite+...\n'
(cd "$SRC_DIR" && vp i)

printf 'Building web frontend...\n'
(cd "$SRC_DIR/apps/web" && vp build)

[ -f "$SRC_DIR/apps/web/dist/index.html" ] || die "build finished without apps/web/dist/index.html"

STAGING_DIR="$(mktemp -d "$CUSTOM_ROOT/.working-overview.staging.XXXXXX")"
cp -R "$SRC_DIR/apps/web/dist/." "$STAGING_DIR/"
: > "$STAGING_DIR/$MARKER"

if [ -e "$INSTALL_DIR" ]; then
  BACKUP_DIR="$CUSTOM_ROOT/.working-overview.backup.$$"
  mv "$INSTALL_DIR" "$BACKUP_DIR"
fi

if ! mv "$STAGING_DIR" "$INSTALL_DIR"; then
  if [ -n "$BACKUP_DIR" ] && [ -e "$BACKUP_DIR" ]; then
    mv "$BACKUP_DIR" "$INSTALL_DIR" || true
    BACKUP_DIR=""
  fi
  die "failed to move new build into $INSTALL_DIR"
fi
STAGING_DIR=""

if [ -n "$BACKUP_DIR" ]; then
  rm -rf "$BACKUP_DIR"
  BACKUP_DIR=""
fi

printf '\nBuilt and installed Working Overview to:\n  %s\n\n' "$INSTALL_DIR"
printf 'Next steps in T3 Code desktop:\n'
printf '  1. Open View -> Use Custom Frontend...\n'
printf '  2. Paste: %s\n' "$INSTALL_DIR"
printf '  3. Choose Trust and Use\n'
printf '  4. Open Working overview in the sidebar\n\n'
printf 'Revert anytime with View -> Restore Bundled Frontend.\n'
