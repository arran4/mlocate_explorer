#!/usr/bin/env bash
# Verify the exact Flatpak recipe against a local Linux archive (including draft assets).
set -euo pipefail
archive=$(realpath "${1:?Linux archive path}")
manifest=${2:-}
if [[ -n "$manifest" ]]; then manifest=$(realpath "$manifest"); fi
config=$(realpath .pull-packaging.txtar)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
id=com.arran4.mlocate_explorer.mlocate_explorer
python3 - "$archive" "$manifest" "$config" "$work/$id.json" <<'PY'
import datetime, hashlib, json, pathlib, sys
archive, manifest, config, output = sys.argv[1:]
archive = pathlib.Path(archive)
digest = hashlib.sha256(archive.read_bytes()).hexdigest()
if manifest:
    doc = json.loads(pathlib.Path(manifest).read_text())
else:
    import re
    template = re.split(r"(?m)^-- .+ --\r?$", pathlib.Path(config).read_text().split("-- flatpak-binary/manifest.json.tmpl --\n", 1)[1], maxsplit=1)[0]
    doc = json.loads(template.replace("{{ json .Asset.URL }}", json.dumps("https://example.invalid/local.zip")).replace("{{ json .Asset.SHA256 }}", json.dumps(digest)).replace("{{ .Version }}", "0.0.0").replace("{{ .ReleaseDate }}", datetime.date.today().isoformat()))
source = doc["modules"][-1]["sources"][0]
assert source["type"] == "archive" and source["sha256"] == digest, "Release archive hash mismatch"
source.pop("url")
source["path"] = str(archive)
pathlib.Path(output).write_text(json.dumps(doc, indent=2) + "\n")
PY
cd "$work"
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak-builder --user --install-deps-from=flathub --force-clean --repo=repo build "$id.json"
flatpak build-bundle repo application.flatpak "$id" master
flatpak install --user --noninteractive ./application.flatpak
flatpak info --user "$id"
flatpak run --user --command=sh "$id" -ec '
  for binary in /app/lib/mlocate_explorer/mlocate_explorer /app/lib/mlocate_explorer/lib/*.so; do
    echo "Checking $binary"
    # Plugins are loaded by the Flutter runner, whose $ORIGIN/lib search path
    # is not inherited when ldd inspects a plugin as a standalone ELF.
    result=$(LD_LIBRARY_PATH="/app/lib/mlocate_explorer/lib:${LD_LIBRARY_PATH:-/app/lib}" ldd "$binary")
    printf "%s\n" "$result"
    if printf "%s\n" "$result" | grep -q "not found"; then exit 1; fi
  done
'
xvfb-run -a dbus-run-session -- bash -ec '
  id=com.arran4.mlocate_explorer.mlocate_explorer
  flatpak run --user --nosocket=wayland --socket=x11 --env=LIBGL_ALWAYS_SOFTWARE=1 "$id" >gui.log 2>&1 &
  pid=$!
  trap "flatpak kill $id || true; cat gui.log; kill $pid 2>/dev/null || true" EXIT
  # Check process startup; interactive file chooser tests are separate.
  for i in $(seq 1 20); do
    sleep 1
    kill -0 "$pid"
  done
  ! grep -Ei "error while loading shared libraries|symbol lookup error" gui.log
'
flatpak uninstall --user --noninteractive "$id"
