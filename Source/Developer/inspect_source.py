"""Inspect the supplied addon sources without changing the game directory."""
import re
import sys
from pathlib import Path

sys.stdout.reconfigure(errors="backslashreplace")
GAME = Path(r"E:\world of warcraft 3.3.5a hd\Interface\AddOns")
SOURCE = GAME / "Carbonite/Carbonite.lua"
text = SOURCE.read_bytes().decode("latin1")
lines = text.split("\n")
if sys.argv[1] == "index":
    pattern = re.compile(sys.argv[2])
    for index, line in enumerate(lines):
        if pattern.search(line):
            print(f"{index+1}: {line[:180]}")
elif sys.argv[1] == "range":
    start, count = map(int, sys.argv[2:4])
    for index in range(start-1, min(len(lines), start+count-1)):
        print(f"{index+1}: {lines[index][:240]}")
elif sys.argv[1] == "function":
    names = sys.argv[2:]
    for name in names:
        match = re.search(r"^function " + re.escape(name) + r"\(", text, re.M)
        if not match:
            print("MISSING", name)
            continue
        end = re.search(r"^function ", text[match.end():], re.M)
        end_index = match.end() + end.start() if end else len(text)
        print(text[match.start():end_index][:18000])
