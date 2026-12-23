#!/usr/bin/env bash
set -Eeuo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if (($# != 1)); then echo "Usage: $0 MOD_DIRECTORY" >&2; exit 2; fi
source_root="$(realpath -- "$script_dir")"
destination="$(realpath -m -- "$1")"
[[ -d "$destination" ]] || { echo "Deployment directory is missing: $destination" >&2; exit 1; }
[[ "$source_root" != "$destination" ]] || { echo "Specify the deployed Mod directory: $destination" >&2; exit 1; }
assemblies="$source_root/1.7/Core/Assemblies"
[[ -d "$assemblies" ]] || { echo "Build the Mod first. Assembly directory is missing: $assemblies" >&2; exit 1; }
compgen -G "$assemblies/*.dll" >/dev/null || { echo "Build the Mod first. No DLLs found: $assemblies" >&2; exit 1; }
[[ -f "$source_root/LoadFolders.xml" ]] || { echo "Source LoadFolders.xml is missing: $source_root/LoadFolders.xml" >&2; exit 1; }
list_mod_files() {
  local root="$1" folder
  [[ ! -f "$root/LoadFolders.xml" ]] || printf '%s\n' LoadFolders.xml
  for folder in About 1.7 Sounds Textures Assemblies Defs Languages Patches; do
    [[ ! -d "$root/$folder" ]] || find "$root/$folder" -type f \( -iname '*.dll' -o -iname '*.xml' \) -printf '%P\n' | sed "s#^#$folder/#"
  done
}
mapfile -t expected < <(list_mod_files "$source_root" | sort -u)
mapfile -t deployed < <(list_mod_files "$destination" | sort -u)
failures=0
for rel in "${expected[@]}"; do
  if [[ ! -f "$destination/$rel" ]]; then echo "Missing: $rel" >&2; failures=$((failures + 1)); continue; fi
  if ! cmp -s -- "$source_root/$rel" "$destination/$rel"; then echo "Content mismatch: $rel" >&2; failures=$((failures + 1)); fi
done
for rel in "${deployed[@]}"; do
  if [[ ! -f "$source_root/$rel" ]]; then echo "Unexpected: $rel" >&2; failures=$((failures + 1)); fi
done
((failures == 0)) || { echo "Deployment verification failed: $destination" >&2; exit 1; }
echo "Verified deployment (${#expected[@]} DLL/XML files): $destination"
