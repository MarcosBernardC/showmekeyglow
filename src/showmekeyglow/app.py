import curses
import json
import threading
import time

from .capture import KeyCapture
from .events import EventProcessor
from .ui.terminal import TerminalUI


def main():
    capture = KeyCapture()
    ui = TerminalUI()
    processor = EventProcessor()

    process = capture.start()

    def reader():
        for line in process.stdout:
            try:
                data = json.loads(line)
                event = processor.process(data)

                if event:
                    ui.add_event(event)

            except (json.JSONDecodeError, ValueError):
                continue

    thread = threading.Thread(target=reader, daemon=True)
    thread.start()

    def interface(screen):
        screen.nodelay(True)
        curses.curs_set(0)

        while True:
            ui.draw(screen, processor)

            if screen.getch() in (ord("q"), ord("Q")):
                break

            time.sleep(0.03)

    try:
        curses.wrapper(interface)
    finally:
        capture.stop()
        thread.join(timeout=2)


if __name__ == "__main__":
    main()
