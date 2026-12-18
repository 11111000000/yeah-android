#!/usr/bin/env python3
"""Negative control for the splash gate.

Rewrites the given APK in place WITHOUT the splash logo asset.  Run
against a packaged build and the splash gate must fail -- that is how
the claim proves the gate bites.  Restore with git checkout of the
artifact (the real tree is never committed in a broken state: the
mutated copy lives in mathc's isolated run).
"""
import sys
import zipfile

def main():
    if len(sys.argv) < 2:
        sys.exit("usage: break-splash-control.py APK [ASSET]")
    apk = sys.argv[1]
    drop = sys.argv[2] if len(sys.argv) > 2 else \
        "assets/yeah-mobile/yeah/logo.png"
    with zipfile.ZipFile(apk) as z:
        items = [(i, z.read(i.filename)) for i in z.infolist()
                 if i.filename != drop]
    with zipfile.ZipFile(apk, "w") as w:
        for info, data in items:
            w.writestr(info, data)
    print(f"break-splash-control: dropped {drop} from {apk}")

if __name__ == "__main__":
    main()
