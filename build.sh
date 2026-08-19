#!/usr/bin/env bash
# Builds vertical-clock.plasmoid from the vertical-clock/ folder.
#
# Plasma's "Install Widget From Local File" requires metadata.json at the ROOT
# of the zip. That is why zip runs from inside the package and not from outside
# it — zipping the folder would produce an archive Plasma refuses.
set -euo pipefail
cd "$(dirname "$0")"

PKG=package                  # the folder holding metadata.json and contents/
OUT=vertical-clock.plasmoid  # the installable artefact

command -v zip >/dev/null || { echo "error: zip not found" >&2; exit 1; }

# Validate the metadata before packaging: a broken JSON would only surface at
# install time, with an error message that does not say what went wrong.
python3 - "$PKG/metadata.json" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as fh:
    meta = json.load(fh)
for key in ("Id", "Name", "Version"):
    if not meta.get("KPlugin", {}).get(key):
        sys.exit("error: KPlugin.%s missing from metadata.json" % key)
if meta.get("KPackageStructure") != "Plasma/Applet":
    sys.exit('error: KPackageStructure must be "Plasma/Applet"')
PY

# The settings page shows the version, so a failed upgrade is visible without
# digging through ~/.local/share. Refuse to package if the two ever drift.
python3 - "$PKG/metadata.json" "$PKG/contents/ui/configGeneral.qml" <<'VERSIONCHECK'
import json, re, sys
meta = json.load(open(sys.argv[1], encoding="utf-8"))["KPlugin"]["Version"]
qml = open(sys.argv[2], encoding="utf-8").read()
found = re.search(r'widgetVersion:\s*"([^"]+)"', qml)
if not found:
    sys.exit("error: widgetVersion not found in configGeneral.qml")
if found.group(1) != meta:
    sys.exit("error: version mismatch - metadata.json %s, configGeneral.qml %s"
             % (meta, found.group(1)))
VERSIONCHECK

# The LICENCE ships inside the package as well as sitting at the repository root
# — the .plasmoid is what gets distributed and has to carry its own terms. Two
# copies can drift, so they are compared instead of trusted.
if [ -f LICENSE ] && ! cmp -s LICENSE "$PKG/LICENSE"; then
    echo "error: LICENSE and $PKG/LICENSE differ" >&2
    exit 1
fi

read -r ID VERSION < <(python3 -c "
import json
meta = json.load(open('$PKG/metadata.json', encoding='utf-8'))['KPlugin']
print(meta['Id'], meta['Version'])
")

rm -f "$OUT"
( cd "$PKG" && zip -qr "../$OUT" . -x '.*' -x '*/.*' )

echo "$OUT — $ID version $VERSION — $(du -h "$OUT" | cut -f1)"
echo
echo "To update an existing install, bump KPlugin.Version in metadata.json"
echo "before running this: Plasma ignores a package of the same version."
