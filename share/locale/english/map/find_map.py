#!/usr/bin/env python3
# Find the map that contains a world position (in meters, like the
# BasePosition/100 values below) - same calculation as find_map.sh.
#
# Usage (from this folder):  python3 find_map.py [x y]
# Without arguments the old example position 4693 9642 is used.
#
# Step 3d: ported from Python 2 (print statement, integer "/") to Python 3.
# The old script also opened "<number> <name>/Setting.txt" because it used the
# whole index line; it now uses the map name (2nd column) like find_map.sh.

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def read_rects():
	rects = []
	with open(os.path.join(HERE, "index"), encoding="ascii") as index:
		for line in index:
			parts = line.split()
			if len(parts) < 2:
				continue
			name = parts[1]
			x = y = w = h = None
			with open(os.path.join(HERE, name, "Setting.txt"), encoding="latin-1") as setting:
				for setting_line in setting:
					tokens = setting_line.split()
					if not tokens:
						continue
					if tokens[0] == "BasePosition":
						x, y = [int(item) // 100 for item in tokens[1:3]]
					elif tokens[0] == "MapSize":
						w, h = [int(item) * 256 for item in tokens[1:3]]
			if None in (x, y, w, h):
				print(f"> {name}: BasePosition/MapSize missing, skipped", file=sys.stderr)
				continue
			rects.append((name, x, y, x + w, y + h))
	return rects


def main():
	if len(sys.argv) == 3:
		x, y = int(sys.argv[1]), int(sys.argv[2])
	elif len(sys.argv) == 1:
		x, y = 4693, 9642
	else:
		print("Usage: python3 find_map.py [x y]")
		return 1

	found = False
	for name, x1, y1, x2, y2 in read_rects():
		if x1 <= x <= x2 and y1 <= y <= y2:
			print(name)
			found = True
	if not found:
		print("Coordinates are not on any map")
	return 0


if __name__ == "__main__":
	sys.exit(main())
