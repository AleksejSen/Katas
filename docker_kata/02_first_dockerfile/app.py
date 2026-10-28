"""Tiny app for the Docker kata: prints where it runs."""

import os
import platform
import socket
import sys

print(f"Hello from {socket.gethostname()}!")
print(f"Python {sys.version.split()[0]} on {platform.platform()}")
print(f"Running as uid={os.getuid()}, cwd={os.getcwd()}")
print(f"GREETING env var: {os.environ.get('GREETING', '<not set>')}")
print(f"Arguments: {sys.argv[1:]}")
