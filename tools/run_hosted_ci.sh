#!/usr/bin/env bash
set -euo pipefail

if [[ "${GITHUB_ACTIONS:-}" != true || "$(uname -sm)" != 'Darwin arm64' ]]; then
 printf '[hosted-ci] Requires the disposable GitHub-hosted arm64 macOS runner.\n' >&2
 exit 1
fi

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
source "$ROOT/tools/project_data_env.sh"
linkedspec_project_data_enter_run "$ROOT/tools/run_hosted_ci.sh" "$@"
cd "$ROOT"

download() {
 local url=$1 checksum=$2 destination=$3
 curl --proto '=https' --fail --silent --show-error --location --retry 3 \
  --output "$destination" "$url"
 printf '%s  %s\n' "$checksum" "$destination" | shasum -a 256 -c -
}

hosted_data="$LINKEDSPEC_CACHE_ROOT/hosted-ci"
sdk_stage="$LINKEDSPEC_RUN_DIR/hosted-sdk"
mkdir -p "$hosted_data" "$sdk_stage"
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1
export HOMEBREW_CACHE="$hosted_data/brew-cache" HOMEBREW_LOGS="$hosted_data/brew-logs"
export HOMEBREW_TEMP="$TMPDIR"
brew install bash luajit pcre2 pkgconf ripgrep
system_prefix=$(brew --prefix)

# The contained process probe uses the standalone Command Line Tools and
# resolves installed system toolchains from the runner's Homebrew prefix.
sudo xcode-select --switch /Library/Developer/CommandLineTools
export PATH="$system_prefix/bin:$PATH"
system_sdks="$system_prefix/libexec/linkedspec-ci"
mkdir -p "$system_sdks"

download https://storage.googleapis.com/dart-archive/channels/stable/release/3.13.3/sdk/dartsdk-macos-arm64-release.zip \
 c703bcbb25ca0cc5df9109fb8272d52786ac14782437bd9e365a01985273c1cc "$sdk_stage/dart.zip"
unzip -q "$sdk_stage/dart.zip" -d "$sdk_stage"
mv "$sdk_stage/dart-sdk" "$system_sdks/dart"
ln -s "$system_sdks/dart/bin/dart" "$system_prefix/bin/dart"
rm -- "$sdk_stage/dart.zip"

download https://julialang-s3.julialang.org/bin/mac/aarch64/1.12/julia-1.12.6-macaarch64.tar.gz \
 277d82fbd2eda99d0963b3e41f3dc979d7486f181399f8430fb637318ccd6a31 "$sdk_stage/julia.tar.gz"
mkdir "$system_sdks/julia"
tar -xf "$sdk_stage/julia.tar.gz" -C "$system_sdks/julia" --strip-components=1
ln -s "$system_sdks/julia/bin/julia" "$system_prefix/bin/julia"
rm -- "$sdk_stage/julia.tar.gz"

lua_root="$hosted_data/puc-lua"
mkdir -p "$lua_root/pkgconfig"
download https://www.lua.org/ftp/lua-5.4.8.tar.gz \
 4f18ddae154e793e46eeab727c59ef1c0c0c2b744e7b94219710d76f530629ae "$sdk_stage/lua.tar.gz"
tar -xf "$sdk_stage/lua.tar.gz" -C "$lua_root"
make -C "$lua_root/lua-5.4.8" macosx
cat > "$lua_root/pkgconfig/lua.pc" <<'PACKAGE'
includedir=${pcfiledir}/../lua-5.4.8/src
Name: Lua
Description: PUC Lua headers for LinkedSpec CI
Version: 5.4.8
Cflags: -I${includedir}
PACKAGE
export PATH="$lua_root/lua-5.4.8/src:$PATH"
export LINKEDSPEC_LUA_CMD="$lua_root/lua-5.4.8/src/lua"
export PKG_CONFIG_PATH="$lua_root/pkgconfig:$system_prefix/lib/pkgconfig"

# Seed a disposable caller home for the same contained-process positive and
# negative controls used locally. Put its data on the checkout volume too.
caller_home="$hosted_data/caller-home"
mkdir -p "$caller_home/.cargo"
printf '[user]\n\tname = LinkedSpec CI\n\temail = linkedspec-ci@users.noreply.github.com\n' > "$caller_home/.gitconfig"
printf 'private cache probe\n' > "$caller_home/.cargo/.package-cache"
export HOME="$caller_home"

export RUSTUP_HOME="$hosted_data/rustup" RUSTUP_TOOLCHAIN=1.95.0
rustup toolchain install "$RUSTUP_TOOLCHAIN" --profile minimal --component rustfmt
export CARGO_BUILD_JOBS=1 RUST_TEST_THREADS=2 CARGO_INCREMENTAL=0
export CARGO_PROFILE_DEV_DEBUG=0 CARGO_PROFILE_TEST_DEBUG=0

python3 - <<'PYTHON'
import json
from pathlib import Path
import subprocess
import sys

sys.path.insert(0, 'tools')
from test_task_tree_index import BASE

# These authored inputs are used by task-index tests with lazy fetching off.
sources = [f'{BASE}:scripts/check_task_tree_partitions.pl',
           f'{BASE}:doctrine/readme_stability/routes.jsonl']
for path in sorted(Path('doctrine/task_partitions').glob('*.json')):
    source = json.loads(path.read_text(encoding='utf-8')).get('source')
    if source:
        sources.append(f"{source['commit']}:{source['path']}")
for source in sources:
    subprocess.run(['git', 'cat-file', 'blob', source], stdout=subprocess.DEVNULL, check=True)
PYTHON

git submodule update --init --depth 1 -- rgx
# RGX owns transitive preparation. Keep its extra dependency downloads outside
# the LinkedSpec Cargo cache, whose offline check counts its locked crates.
CARGO_HOME="$hosted_data/rgx-cargo" CARGO_NET_OFFLINE=false \
 env -u CARGO_TARGET_DIR make -C rgx bootstrap
CARGO_NET_OFFLINE=false bash tools/run_cargo_local.sh fetch --locked --manifest-path rust/Cargo.toml
(cd dart && bash ../tools/run_dart_project_data.sh pub get --enforce-lockfile)
JULIA_PKG_OFFLINE=false bash tools/run_julia_project_data.sh --project=julia -e 'using Pkg; Pkg.instantiate()'

bash --version
perl -V:version
prove --version
rustc --version
dart --version
julia --version
lua -v
luajit -v
df -h "$ROOT"
exec bash tools/run_ci_local.sh
