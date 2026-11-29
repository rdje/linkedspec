#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
 printf 'usage: %s <puc|luajit> <output-directory>\n' "$0" >&2
 exit 2
fi

runtime=$1
output=$2
case "$runtime" in
 puc) lua_pkg=lua ;;
 luajit) lua_pkg=luajit ;;
 *)
  printf 'build_lua_native: unsupported runtime %s\n' "$runtime" >&2
  exit 2
  ;;
esac

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd -- "$SCRIPT_DIR/.." && pwd)
source "$REPO_ROOT/tools/project_data_env.sh"
linkedspec_project_data_enter_run "$REPO_ROOT/tools/build_lua_native.sh" "$@"

fail() {
 printf 'build_lua_native: %s\n' "$*" >&2
 exit 1
}

device_id() {
 local path=$1
 local device

 if device=$(stat -c '%d' -- "$path" 2>/dev/null); then
  printf '%s\n' "$device"
 elif device=$(stat -f '%d' "$path" 2>/dev/null); then
  printf '%s\n' "$device"
 else
  fail "cannot determine filesystem device for $path"
 fi
}

case "$output" in
 /*) output_absolute=$output ;;
 *) output_absolute="$PWD/$output" ;;
esac
output_ancestor=$output_absolute
while [[ ! -d "$output_ancestor" ]]; do
 [[ ! -e "$output_ancestor" ]] || fail "native output is not a directory: $output"
 parent=$(dirname -- "$output_ancestor")
 [[ "$parent" != "$output_ancestor" ]] || fail "native output has no existing directory ancestor: $output"
 output_ancestor=$parent
done
[[ "$(device_id "$output_ancestor")" == "$(device_id "$REPO_ROOT")" ]] ||
 fail "native output must use the repository filesystem: $output"

CC_CMD=${LINKEDSPEC_CC_CMD:-cc}
compiler_platform_flags=()
if [[ "$(uname -s)" == Darwin && "$CC_CMD" == cc ]]; then
 developer_dir=$(xcode-select -p 2>/dev/null) || fail 'cannot resolve the active Apple developer directory'
 [[ -x "$developer_dir/usr/bin/clang" ]] || fail 'the active Apple clang executable is unavailable'
 [[ -d "$developer_dir/SDKs/MacOSX.sdk" ]] || fail 'the active macOS SDK is unavailable'
 CC_CMD="$developer_dir/usr/bin/clang"
 compiler_platform_flags=(-isysroot "$developer_dir/SDKs/MacOSX.sdk")
fi
command -v "$CC_CMD" >/dev/null 2>&1 || {
 printf 'build_lua_native: compiler is required: %s\n' "$CC_CMD" >&2
 exit 1
}
command -v pkg-config >/dev/null 2>&1 || {
 printf 'build_lua_native: pkg-config is required\n' >&2
 exit 1
}
pkg-config --exists "$lua_pkg" || {
 printf 'build_lua_native: pkg-config package %s is required\n' "$lua_pkg" >&2
 exit 1
}
pkg-config --exists libpcre2-8 || {
 printf 'build_lua_native: pkg-config package libpcre2-8 is required\n' >&2
 exit 1
}

lua_flags_text=$(pkg-config --cflags "$lua_pkg") || fail "cannot read C flags for $lua_pkg"
# Interpret the escaped spaces that pkg-config emits in include paths.
# shellcheck disable=SC2162
IFS=$' \t' read -a lua_flags <<< "$lua_flags_text"

if [[ "$runtime" == puc ]]; then
 puc_cmd=${LINKEDSPEC_LUA_CMD:-lua}
 command -v "$puc_cmd" >/dev/null 2>&1 || fail "PUC Lua 5.4.8 runtime is required: $puc_cmd was not found"
 report=$("$puc_cmd" -E -v 2>&1) || fail "PUC Lua 5.4.8 runtime is required: could not read the version of $puc_cmd"
 read -r runtime_name runtime_version _ <<< "$report"
 [[ "$runtime_name $runtime_version" == 'Lua 5.4.8' ]] ||
  fail "PUC Lua 5.4.8 runtime is required: $puc_cmd reports $runtime_name $runtime_version"

 package_version=$(pkg-config --modversion "$lua_pkg") || fail "cannot read the version of $lua_pkg"
 [[ "$package_version" == '5.4.8' ]] ||
  fail "pkg-config package lua must report 5.4.8 for the selected PUC runtime, got $package_version"

 if ! "$CC_CMD" "${compiler_platform_flags[@]}" "${lua_flags[@]}" -x c -fsyntax-only - <<'HEADER'
#include <lua.h>
#if LUA_VERSION_NUM != 504 || LUA_VERSION_RELEASE_NUM != 50408
#error "PUC Lua 5.4.8 headers are required"
#endif
HEADER
 then
  fail 'selected lua.h must match PUC Lua 5.4.8'
 fi
fi

mkdir -p "$output_absolute"
output=$(cd -P -- "$output_absolute" && pwd -P)
[[ "$(device_id "$output")" == "$(device_id "$REPO_ROOT")" ]] ||
 fail "native output crossed the repository filesystem after creation: $output"
lua_module_dir=$(cd -P -- "$REPO_ROOT/lua/src/linkedspec" && pwd -P)
[[ "$(device_id "$lua_module_dir")" == "$(device_id "$REPO_ROOT")" ]] ||
 fail 'Lua classifier output must use the repository filesystem'
bash "$REPO_ROOT/tools/run_python_project_data.sh" \
 unicode_case/generate_unicode_rule_label_contract.py --lua-only

link_flags=(-shared)
if [ "$(uname -s)" = Darwin ]; then
 link_flags=(-bundle -undefined dynamic_lookup)
fi

# shellcheck disable=SC2046
"$CC_CMD" "${compiler_platform_flags[@]}" -std=c99 -O2 -fPIC -Wall -Wextra -Werror \
 "${lua_flags[@]}" $(pkg-config --cflags libpcre2-8) \
 "${link_flags[@]}" \
 "$REPO_ROOT/lua/native/regex_pcre2.c" \
 $(pkg-config --libs libpcre2-8) \
 -o "$output/linkedspec_regex_pcre2.so"

"$CC_CMD" "${compiler_platform_flags[@]}" -std=c99 -O2 -fPIC -Wall -Wextra -Werror \
 "${lua_flags[@]}" \
 "${link_flags[@]}" \
 "$REPO_ROOT/lua/native/filesystem_native.c" \
 -o "$output/linkedspec_filesystem_native.so"

"$CC_CMD" "${compiler_platform_flags[@]}" -std=c99 -O2 -fPIC -Wall -Wextra -Werror \
 "${lua_flags[@]}" \
 "${link_flags[@]}" \
 "$REPO_ROOT/lua/native/mcp_system.c" \
 -o "$output/linkedspec_mcp_system.so"
