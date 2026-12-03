#!/bin/sh
# siboot for a-Shell or a-Shell mini (App Store). Paste into either and press Return:
#   curl -fsSL https://raw.githubusercontent.com/schizoomphaloskeptic/sitboot-dark/main/siboot-maindark/ashell/install.sh | sh
# It installs siboot and opens it. BRANCH below is where it downloads from.
#
# Puts siboot (siboot-maindark/ashell/bin/siboot.zip, checked against SHA256 below) in
# Documents/.siboot/app and the siboot command in Documents/bin, where
# a-Shell looks for commands. Run it again to update; `siboot update` and
# About › Check for updates do the same from siboot.
#
# a-Shell's sh without -c is dash, so a piped script runs as it is. No exit
# (it could close a-Shell's window), no cd (the terminal would stay where it
# went), no python3 -c (a-Shell joins and splits a command's arguments
# again). siboot is started on the last line, once dash has read the whole
# script: its input is this pipe's end then (or the terminal), and it needs
# none (its page does everything). Where raw.githubusercontent.com is blocked,
# the same file comes from jsDelivr; every copy is checked against SHA256 by
# the Python below, before anything in it runs. SIBOOT_NO_START=1 installs
# without starting it.
#
# a-Shell and a-Shell mini name themselves in TERM_PROGRAM, as siboot reads it
# (siboot/ashell.py). Pasted anywhere else (Open Minis, a computer), the line
# installs nothing and says where siboot runs (as BariStore 1.3.0's does).
SHA256=c3d63e0d6113bfc6661ebd4b793b62464314ae73050617d9ff11ecc22a0effec
VERSION=2.0.1
BRANCH=main
FILE=siboot-maindark/ashell/bin/siboot.zip
BASES="${SIBOOT_BASE:-https://raw.githubusercontent.com/schizoomphaloskeptic/sitboot-dark/$BRANCH https://cdn.jsdelivr.net/gh/schizoomphaloskeptic/sitboot-dark@$BRANCH https://fastly.jsdelivr.net/gh/schizoomphaloskeptic/sitboot-dark@$BRANCH https://gcore.jsdelivr.net/gh/schizoomphaloskeptic/sitboot-dark@$BRANCH}"

DOCS="$HOME/Documents"
WORK="$DOCS/.siboot/install"
ok=1
installed=0
if [ "$TERM_PROGRAM" != "a-Shell" ]; then
  echo "siboot runs in a-Shell or a-Shell mini, free on the"
  echo "App Store. Open one of them and paste this line there:"
  echo "  curl -fsSL https://raw.githubusercontent.com/schizoomphaloskeptic/sitboot-dark/main/siboot-maindark/ashell/install.sh | sh"
  ok=0
fi
if [ "$ok" = 1 ]; then
  rm -rf "$WORK"
  if ! mkdir -p "$WORK" "$DOCS/bin" 2>/dev/null; then
    echo "siboot can't write in $DOCS."
    ok=0
  fi
fi
if [ "$ok" = 1 ]; then
  # check.py: the SHA-256 checked, then the build put in place (siboot's
  # modules an earlier run left loaded in a-Shell's Python let go first).
  # Written with dash's own printf: a heredoc fed to cat, an a-Shell
  # command, read the terminal instead, and the line hung (2026-12-01).
  printf '%s\n' \
    'import hashlib' \
    'import sys' \
    '' \
    'path, want, done, base = sys.argv[1:5]' \
    'host = base.split("://")[-1].split("/")[0]' \
    'try:' \
    '    with open(path, "rb") as f:' \
    '        data = f.read()' \
    'except OSError:' \
    '    data = b""' \
    'if not data:' \
    '    print("No answer from %s; trying the next." % host)' \
    'elif hashlib.sha256(data).hexdigest() != want:' \
    '    print("The copy from %s is not the build this install line carries." % host)' \
    'else:' \
    '    for name in [m for m in sys.modules if m == "siboot" or m.startswith("siboot.")]:' \
    '        del sys.modules[name]' \
    '    sys.path.insert(0, path)' \
    '    from siboot import update' \
    '    version = update.place(path, want)' \
    '    with open(done, "w") as f:' \
    '        f.write(version)' \
    '    print("siboot %s is installed." % version)' \
    > "$WORK/check.py"
  echo "Downloading siboot $VERSION..."
  # Each copy is checked, and the next host tried, by what check.py leaves
  # (the done file), not by exit statuses.
  for base in $BASES; do
    url="$base/$FILE"
    zip="$WORK/siboot.zip"
    done_file="$WORK/done"
    rm -f "$zip" "$done_file"
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL --connect-timeout 15 --max-time 120 "$url" -o "$zip" 2>/dev/null || true
    elif command -v python3 >/dev/null 2>&1; then
      python3 - "$url" "$zip" <<'PY' 2>/dev/null || true
import sys, urllib.request
with urllib.request.urlopen(sys.argv[1], timeout=30) as r, open(sys.argv[2], "wb") as f:
    f.write(r.read())
PY
    fi
    python3 "$WORK/check.py" "$zip" "$SHA256" "$done_file" "$base"
    if [ -f "$done_file" ]; then
      installed=1
      break
    fi
  done
  if [ "$installed" != 1 ]; then
    echo "Could not install siboot $VERSION."
    ok=0
  fi
fi
if [ "$ok" = 1 ]; then
  BIN="$DOCS/bin/siboot"
  rm -f "$BIN"
  printf '%s\n' \
    '#!/usr/bin/env python3' \
    'import glob, os, sys' \
    'home = os.environ.get("HOME") or os.path.expanduser("~")' \
    'app_dir = os.path.join(home, "Documents", ".siboot", "app")' \
    'app = os.path.join(app_dir, "siboot.zip")' \
    'current_file = os.path.join(app_dir, "current")' \
    'if os.path.exists(current_file):' \
    '    try:' \
    '        with open(current_file, "r", encoding="utf-8") as f:' \
    '            ref = f.read().strip()' \
    '        if ref:' \
    '            cand = ref if os.path.isabs(ref) else os.path.join(app_dir, ref)' \
    '            if os.path.exists(cand):' \
    '                app = cand' \
    '            elif os.path.exists(cand + ".zip"):' \
    '                app = cand + ".zip"' \
    '    except OSError:' \
    '        pass' \
    'if not os.path.exists(app):' \
    '    zips = sorted(glob.glob(os.path.join(app_dir, "siboot*.zip")), key=os.path.getmtime, reverse=True)' \
    '    if zips:' \
    '        app = zips[0]' \
    'if not os.path.exists(app):' \
    '    sys.exit("siboot is not installed; run its install script again.")' \
    'sys.path.insert(0, app)' \
    'from siboot import launcher' \
    'sys.exit(launcher.run(sys.argv[1:]))' \
    > "$BIN"
  chmod +x "$BIN" 2>/dev/null || true
  rm -rf "$WORK"
  if [ "${SIBOOT_NO_START:-0}" != "1" ]; then
    exec "$BIN" </dev/null
  fi
fi
