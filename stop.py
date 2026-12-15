import os
import sys
import time
import json
import subprocess
import signal
import traceback

GAMEDIR = os.getcwd()
PIDS_FILE = os.path.join(GAMEDIR, "pids.json")

def print_green(text):
	print("\033[1;32m" + text + "\033[0m")

def stop_pid(pid, name):
	try:
		if os.name == "nt":
			subprocess.call(["taskkill", "/F", "/PID", str(pid)],
			stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
		else:
			os.kill(pid, signal.SIGTERM)
	except ProcessLookupError:
		print(f"> Process {pid} ({name}) not found, skipping.")
	except Exception as e:
		print(f"> Error stopping {name} (PID {pid}): {e}")
		traceback.print_exc()

# [4c] Wartezeit je Gruppe (Kerne, Auth, db) auf das geordnete Ende nach SIGTERM. Ein Kern braucht
# normalerweise 2-3 s; bei nicht erreichbarer Datenbank schreibt er bis zu 30 s lang offene Abfragen.
STOP_TIMEOUT = 90

def is_running(pid):
	try:
		os.kill(pid, 0)
	except ProcessLookupError:
		return False
	except PermissionError:
		return True
	return True

def wait_stopped(entries):
	# [4c] Erst weitermachen, wenn die Prozesse wirklich beendet sind: Die Kerne speichern beim Beenden
	# alle Spieler ueber die db; wurde die db vorher gestoppt, gingen diese Daten verloren.
	if os.name == "nt":
		return
	deadline = time.time() + STOP_TIMEOUT
	pending = [(e.get("pid"), e.get("name")) for e in entries if e and e.get("pid")]
	while pending and time.time() < deadline:
		pending = [(pid, name) for pid, name in pending if is_running(pid)]
		if pending:
			time.sleep(0.5)
	for pid, name in pending:
		print(f"> WARNING: {name} (PID {pid}) still running after {STOP_TIMEOUT} s")

def kill_by_name(name):
	try:
		if os.name == "nt":
			subprocess.call(["taskkill", "/F", "/IM", f"{name}.exe"],
			stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
		else:
			subprocess.call(["pkill", "-1", name],
			stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
	except Exception as e:
		print(f"> Error killing {name} by name: {e}")
		traceback.print_exc()

def main():
	try:
		with open(PIDS_FILE, "r") as f:
			entries = json.load(f)
	except Exception as e:
		print(f"> Could not read PID file: {e}")
		traceback.print_exc()
		sys.exit(1)
		
	channels = entries.get("channel", [])
	for entry in channels:
		name = entry.get("name")
		pid  = entry.get("pid")
		print_green(f"> Stopping {name} (PID {pid})...")
		stop_pid(pid, name)
		time.sleep(0.2)
	wait_stopped(channels)
		
	auth = entries.get("auth")
	if auth:
		print_green(f"> Stopping {auth.get('name')} (PID {auth.get('pid')})...")
		stop_pid(auth.get('pid'), auth.get('name'))
		time.sleep(1)
		wait_stopped([auth])
		
	db = entries.get("db")
	if db:
		print_green(f"> Stopping {db.get('name')} (PID {db.get('pid')})...")
		stop_pid(db.get('pid'), db.get('name'))
		wait_stopped([db])
		
	print_green("> All requested processes stopped." if os.name != "nt" else "> All requested processes signaled.")

if __name__ == "__main__":
	main()