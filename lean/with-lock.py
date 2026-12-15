#!/usr/bin/env python3
"""Hold the shared sprint file lock until the Lean subprocess exits."""
import fcntl
import os
import subprocess
import sys
import time

path = "/tmp/math-sprint-lean-build.lock"
while True:
    try:
        fd = os.open(path, os.O_RDWR | os.O_CREAT, 0o600)
    except IsADirectoryError:
        time.sleep(1)
        continue
    with os.fdopen(fd, "r+b") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        held = os.fstat(lock.fileno())
        try:
            named = os.stat(path)
        except FileNotFoundError:
            continue
        if (held.st_dev, held.st_ino) != (named.st_dev, named.st_ino):
            continue
        print("Acquired shared sprint Lean lock.", flush=True)
        sys.exit(subprocess.call(sys.argv[1:]))
