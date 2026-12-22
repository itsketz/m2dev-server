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

# [4c-11] Windows: orderly shutdown with CTRL_BREAK_EVENT instead of taskkill /F. The servers handle
# it like SIGTERM (console handler in libthecore/signal.cpp: save players, flush the db caches).
# GenerateConsoleCtrlEvent only reaches processes on the caller's own console, and stop.py may run in
# another window than start.py. Therefore a short helper process without a console attaches to the
# console of the server process and sends CTRL_BREAK_EVENT to its process group (start.py starts
# every server with CREATE_NEW_PROCESS_GROUP, group id = PID).
WIN_BREAK_HELPER = """
import ctypes, sys
k = ctypes.WinDLL("kernel32", use_last_error=True)
pid = int(sys.argv[1])
k.FreeConsole()
if not k.AttachConsole(pid):
	sys.exit(2)
k.SetConsoleCtrlHandler(None, True)
ok = k.GenerateConsoleCtrlEvent(1, pid)  # 1 = CTRL_BREAK_EVENT
k.FreeConsole()
sys.exit(0 if ok else 3)
"""

def send_ctrl_break(pid):
	r = subprocess.run([sys.executable, "-c", WIN_BREAK_HELPER, str(pid)],
		stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
		creationflags=subprocess.DETACHED_PROCESS, timeout=30)
	return r.returncode == 0

def force_kill(pid, name):
	print(f"> WARNING: terminating {name} (PID {pid}) by force (taskkill /F) - players are NOT saved, the db does NOT flush its caches!")
	subprocess.call(["taskkill", "/F", "/PID", str(pid)],
		stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def stop_pid(pid, name):
	try:
		if os.name == "nt":
			if not is_running(pid):
				print(f"> Process {pid} ({name}) not found, skipping.")
			elif not send_ctrl_break(pid):
				# no console to attach to (e.g. not started by start.py): no orderly shutdown possible
				print(f"> WARNING: could not send CTRL_BREAK to {name} (PID {pid}).")
				force_kill(pid, name)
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
	if os.name == "nt":
		# [4c-11] never os.kill(pid, 0) on Windows: Python calls TerminateProcess for every signal
		# other than CTRL_C_EVENT/CTRL_BREAK_EVENT (0 would end the process).
		import ctypes
		k = ctypes.WinDLL("kernel32", use_last_error=True)
		k.OpenProcess.restype = ctypes.c_void_p
		k.WaitForSingleObject.argtypes = [ctypes.c_void_p, ctypes.c_uint32]
		k.CloseHandle.argtypes = [ctypes.c_void_p]
		SYNCHRONIZE = 0x00100000
		PROCESS_QUERY_LIMITED_INFORMATION = 0x1000
		h = k.OpenProcess(SYNCHRONIZE | PROCESS_QUERY_LIMITED_INFORMATION, False, pid)
		if not h:
			return ctypes.get_last_error() == 5  # ERROR_ACCESS_DENIED: exists, but not ours
		try:
			return k.WaitForSingleObject(h, 0) == 0x102  # WAIT_TIMEOUT = still running
		finally:
			k.CloseHandle(h)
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
	# [4c-11] seit F-12c auch unter Windows (geordnetes Beenden mit CTRL_BREAK_EVENT).
	deadline = time.time() + STOP_TIMEOUT
	pending = [(e.get("pid"), e.get("name")) for e in entries if e and e.get("pid")]
	while pending and time.time() < deadline:
		pending = [(pid, name) for pid, name in pending if is_running(pid)]
		if pending:
			time.sleep(0.5)
	for pid, name in pending:
		print(f"> WARNING: {name} (PID {pid}) still running after {STOP_TIMEOUT} s")
		if os.name == "nt":
			# [4c-11] last resort only after the timeout (Unix: the process is left running as before)
			force_kill(pid, name)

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
		
	print_green("> All requested processes stopped.")

if __name__ == "__main__":
	main()