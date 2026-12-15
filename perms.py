#!/usr/bin/env python3
"""
Sets safe file permissions for the server files (Unix: FreeBSD/Linux).

Replaces the former perms.py, which made every MariaDB data file and the
server binaries writable for every user (0777) - see Documents/TODO.md [3d-11].

What this script does (only inside the server directory, never in MariaDB's
data directory):
  1. Executables (share/bin/game, share/bin/db, quest compilers 'qc'):
     0750 - owner may run/replace them, group may run them, others nothing.
  2. Files with credentials (share/conf/game.txt, share/conf/db.txt) and the
     channel CONFIG files: 0600 / 0640 - not readable for other users.
  3. Removes the "writable for everyone" bit from every other file and folder
     of the server directory.
  4. Optional: --check-db PATH only *reports* problems in MariaDB's data
     directory (world-readable/-writable entries); it never changes it.
     MariaDB manages its own files - fix them with
       chown -R mysql:mysql <datadir> && chmod 750 <datadir>

Usage:
  python3 perms.py              # apply (run as the user that runs the server)
  python3 perms.py --dry-run    # only show what would change
  python3 perms.py --check-db /var/db/mysql
"""

import argparse
import glob
import os
import stat
import sys

GAME_ROOT_DIR = os.path.dirname(os.path.abspath(__file__))

EXECUTABLE_MODE = 0o750
SECRET_MODE = 0o600
CONFIG_MODE = 0o640

EXECUTABLES = [
	os.path.join('share', 'bin', 'game'),
	os.path.join('share', 'bin', 'db'),
]
EXECUTABLE_GLOBS = [
	os.path.join('share', 'locale', '*', 'quest', 'qc'),
]
SECRET_FILES = [
	os.path.join('share', 'conf', 'game.txt'),
	os.path.join('share', 'conf', 'db.txt'),
]
CONFIG_GLOBS = [
	os.path.join('channels', '**', 'CONFIG'),
]


def set_mode(path, mode, dry_run, changes):
	try:
		current = stat.S_IMODE(os.lstat(path).st_mode)
	except OSError as e:
		print(f"  ! cannot read {path}: {e}")
		return
	if current == mode:
		return
	changes.append(path)
	print(f"  {oct(current)} -> {oct(mode)}  {os.path.relpath(path, GAME_ROOT_DIR)}")
	if dry_run:
		return
	try:
		os.chmod(path, mode)
	except OSError as e:
		print(f"  ! failed: {e}")


def remove_world_write(dry_run, changes, handled):
	for root, dirs, files in os.walk(GAME_ROOT_DIR):
		dirs[:] = [d for d in dirs if d != '.git']
		for name in dirs + files:
			path = os.path.join(root, name)
			if path in handled or os.path.islink(path):
				continue
			try:
				current = stat.S_IMODE(os.lstat(path).st_mode)
			except OSError:
				continue
			if current & stat.S_IWOTH:
				set_mode(path, current & ~stat.S_IWOTH, dry_run, changes)


def check_db_dir(db_dir):
	print(f"\nChecking MariaDB data directory (read-only): {db_dir}")
	if not os.path.isdir(db_dir):
		print("  ! not found or not readable - skipped")
		return
	problems = 0
	for root, dirs, files in os.walk(db_dir):
		for name in dirs + files:
			path = os.path.join(root, name)
			try:
				mode = stat.S_IMODE(os.lstat(path).st_mode)
			except OSError:
				continue
			if mode & (stat.S_IWOTH | stat.S_IROTH):
				problems += 1
				if problems <= 20:
					print(f"  ! {oct(mode)}  {path}  (readable/writable for other users)")
	if problems:
		print(f"  {problems} entries are accessible for other users. Fix as root:")
		print(f"    chown -R mysql:mysql {db_dir} && chmod 750 {db_dir}")
		print(f"    find {db_dir} -type f -exec chmod 660 {{}} + ; find {db_dir} -type d -exec chmod 750 {{}} +")
	else:
		print("  OK - nothing accessible for other users")


def main():
	parser = argparse.ArgumentParser(description="Set safe permissions for the server files.")
	parser.add_argument('--dry-run', action='store_true', help='only show what would change')
	parser.add_argument('--check-db', metavar='PATH', help="report (do not change) permissions of MariaDB's data directory")
	args = parser.parse_args()

	if os.name == 'nt':
		print("Windows: file permissions are managed by NTFS. Restrict share\\conf\\game.txt and db.txt")
		print("to the account that runs the server (Explorer > Properties > Security, or icacls).")
		return 0

	if hasattr(os, 'geteuid') and os.geteuid() == 0:
		print("WARNING: running as root. The server itself should NOT run as root; run this script")
		print("as the user that runs the server, or chown the server directory to that user first.\n")

	changes = []
	handled = set()
	print(f"Server directory: {GAME_ROOT_DIR}" + ("  (dry run)" if args.dry_run else ""))

	print("\nExecutables (0750):")
	paths = [os.path.join(GAME_ROOT_DIR, p) for p in EXECUTABLES]
	for pattern in EXECUTABLE_GLOBS:
		paths += glob.glob(os.path.join(GAME_ROOT_DIR, pattern))
	for path in paths:
		if os.path.isfile(path) and not os.path.islink(path):
			set_mode(path, EXECUTABLE_MODE, args.dry_run, changes)
			handled.add(path)

	print("\nFiles with credentials (0600):")
	for rel in SECRET_FILES:
		path = os.path.join(GAME_ROOT_DIR, rel)
		if os.path.isfile(path) and not os.path.islink(path):
			set_mode(path, SECRET_MODE, args.dry_run, changes)
			handled.add(path)

	print("\nChannel CONFIG files (0640):")
	for pattern in CONFIG_GLOBS:
		for path in glob.glob(os.path.join(GAME_ROOT_DIR, pattern), recursive=True):
			if os.path.isfile(path) and not os.path.islink(path):
				set_mode(path, CONFIG_MODE, args.dry_run, changes)
				handled.add(path)

	print("\nRemoving 'writable for everyone' from all other files and folders:")
	remove_world_write(args.dry_run, changes, handled)

	if args.check_db:
		check_db_dir(args.check_db)

	print(f"\n{len(changes)} change(s)" + (" would be made." if args.dry_run else " made."))
	return 0


if __name__ == '__main__':
	sys.exit(main())
