import json
import subprocess


class KeyCapture:
    def __init__(self):
        self.process = None

    def start(self):
        self.process = subprocess.Popen(
            ["pkexec", "showmethekey-cli"],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            bufsize=1,
        )
        return self.process

    def stop(self):
        if self.process and self.process.poll() is None:
            try:
                self.process.stdin.write("stop\n")
                self.process.stdin.flush()
            except (AttributeError, OSError):
                pass

            try:
                self.process.wait(timeout=2)
            except subprocess.TimeoutExpired:
                self.process.terminate()
                self.process.wait()
