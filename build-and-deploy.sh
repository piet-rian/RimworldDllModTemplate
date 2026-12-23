#!/usr/bin/env bash
set -Eeuo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
default_steam="/mnt/c/Program Files (x86)/Steam"
rimworld_dir="${RIMWORLD_DIR:-$default_steam/steamapps/common/RimWorld}"
harmony_dir="${HARMONY_DIR:-$default_steam/steamapps/workshop/content/294100/2009463077}"
mod_dir="${MOD_DIR:-$rimworld_dir/Mods/RimworldDllModTemplate}"
usage() { echo "Usage: $0 [--rimworld-dir PATH] [--harmony-dir PATH] [--mod-dir PATH]"; }
while (($#)); do
  case "$1" in
    --rimworld-dir) (($# >= 2)) || { usage >&2; exit 2; }; rimworld_dir="$2"; shift 2 ;;
    --harmony-dir) (($# >= 2)) || { usage >&2; exit 2; }; harmony_dir="$2"; shift 2 ;;
    --mod-dir) (($# >= 2)) || { usage >&2; exit 2; }; mod_dir="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done
rimworld_dir="$(realpath -m -- "$rimworld_dir")"
harmony_dir="$(realpath -m -- "$harmony_dir")"
mod_dir="$(realpath -m -- "$mod_dir")"
project="$script_dir/Source/RimworldDllModTemplate.csproj"
for dll in "$rimworld_dir/Assembly-CSharp.dll" "$rimworld_dir/Waylith.dll" "$rimworld_dir/UnityStubs.dll" "$harmony_dir/1.7/Assemblies/0Harmony.dll"; do
  [[ -f "$dll" ]] || { echo "Required reference DLL not found: $dll" >&2; exit 1; }
done
[[ "$mod_dir" != "$script_dir" ]] || { echo "Deployment directory cannot be the source directory: $mod_dir" >&2; exit 1; }
cd "$script_dir"
dotnet format whitespace . --folder --include Source/ --verify-no-changes
log_path="$(mktemp -t rimworld-mod-build.XXXXXX.log)"
if dotnet build "$project" -c Release --verbosity quiet -p:EnforceCodeStyleInBuild=true -warnaserror \
  "-p:RimWorldDir=$rimworld_dir" "-p:HarmonyDir=$harmony_dir" "-flp:LogFile=$log_path;Verbosity=normal;Encoding=UTF-8"; then
  echo "Release build succeeded: $script_dir/1.7/Core/Assemblies"
else
  status=$?
  echo "Release build failed (exit code $status). Build log: $log_path" >&2
  exit "$status"
fi
assemblies="$script_dir/1.7/Core/Assemblies"
compgen -G "$assemblies/*.dll" >/dev/null || { echo "No built DLLs found: $assemblies" >&2; exit 1; }
for path in About 1.7 Sounds Textures; do
  if [[ -d "$script_dir/$path" ]]; then
    rm -rf -- "$mod_dir/$path"
    mkdir -p "$mod_dir"
    cp -a -- "$script_dir/$path" "$mod_dir/$path"
  fi
done
for file in LoadFolders.xml LICENSE NOTICE.md; do
  [[ ! -f "$script_dir/$file" ]] || cp -a -- "$script_dir/$file" "$mod_dir/$file"
done
"$script_dir/verify-deployment.sh" "$mod_dir"
echo "Deployed Mod: $mod_dir"
