import curses
from collections import deque

from .components.key_display import KeyDisplay
from ..events import MODIFIERS, SPECIAL_KEYS


class TerminalUI:
    def __init__(self):
        self.events = deque(maxlen=5)
        self.key_display = KeyDisplay()

    def add_event(self, event):
        self.events.appendleft(event)

    def draw(self, screen, processor):
        screen.erase()
        height, width = screen.getmaxyx()

        def write(y, x, value):
            if 0 <= y < height and 0 <= x < width - 1:
                screen.addnstr(y, x, value, width - x - 1)

        active = list(processor.pressed)

        modifiers = [
            MODIFIERS[key]
            for key in active
            if key in MODIFIERS
        ]

        normal_keys = [
            key for key in active
            if key not in MODIFIERS
        ]

        keys = [
            *modifiers,
            *[
                SPECIAL_KEYS.get(key, key.removeprefix("KEY_"))
                for key in normal_keys
            ],
        ]

        symbol = processor.get_symbol(normal_keys, modifiers)
        combination = " + ".join(keys)

        write(0, 2, "SHOWMEKEYGLOW")
        write(1, 2, "STATUS: CAPTURING")

        self.key_display.draw(
            screen,
            keys,
            symbol,
            combination,
        )

        history_y = height - 8

        write(history_y, 2, "RECENT EVENTS")
        write(history_y + 1, 2, "-" * (width - 4))

        for index, event in enumerate(self.events):
            y = history_y + 2 + index

            if y >= height - 2:
                break

            write(
                y,
                2,
                f"{event.combination:<25} {event.final_symbol:<8} {event.state}",
            )

        write(height - 1, 2, "Q: QUIT")
        screen.refresh()
