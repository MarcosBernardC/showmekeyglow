import curses
from collections import deque


class TerminalUI:
    def __init__(self):
        self.events = deque(maxlen=100)

    def add_event(self, event):
        self.events.append(event)

    def draw(self, screen):
        screen.erase()
        height, width = screen.getmaxyx()

        def write(y, x, value):
            if 0 <= y < height and x < width - 1:
                screen.addnstr(y, x, value, width - x - 1)

        write(0, 0, "+" + "-" * (width - 2) + "+")
        write(1, 2, "SHOWMEKEYGLOW TUI")
        write(2, 2, "STATUS: CAPTURING")

        write(4, 2, "TIME       KEY COMBINATION       FINAL SYMBOL   STATE")
        write(5, 2, "-" * (width - 4))

        for index, event in enumerate(self.events):
            y = 6 + index

            if y >= height - 2:
                break

            line = (
                f"{event.timestamp:<10} "
                f"{event.combination:<23} "
                f"{event.final_symbol:<14} "
                f"{event.state}"
            )

            write(y, 2, line)

        write(height - 1, 2, "Q: QUIT")
        screen.refresh()
