import curses
from collections import deque

from ..events import MODIFIERS, SPECIAL_KEYS
from .components.key_display import KeyDisplay


class TerminalUI:
    def __init__(self):
        self.events = deque(maxlen=4)
        self.key_display = KeyDisplay()
        self.colors = {}

    def setup(self, screen):
        if not curses.has_colors():
            return

        curses.start_color()
        curses.use_default_colors()

        palette = {
            "text": curses.COLOR_WHITE,
            "muted": curses.COLOR_BLACK,
            "accent": curses.COLOR_GREEN,
            "key": curses.COLOR_BLUE,
            "modifier": curses.COLOR_MAGENTA,
            "success": curses.COLOR_GREEN,
            "border": curses.COLOR_WHITE,
        }

        self.colors = {}

        for pair, (name, foreground) in enumerate(palette.items(), start=1):
            curses.init_pair(pair, foreground, -1)
            self.colors[name] = curses.color_pair(pair)

        # screen.bkgd(" ", self.colors["background"])

    def add_event(self, event):
        self.events.appendleft(event)

    def put(self, screen, y, x, value, color=0, bold=False):
        height, width = screen.getmaxyx()

        if not (0 <= y < height and 0 <= x < width - 1):
            return

        attr = color | (curses.A_BOLD if bold else 0)

        try:
            screen.addnstr(y, x, value, width - x - 1, attr)
        except curses.error:
            pass

    def draw_box(self, screen, y, x, width, height):
        if width < 4 or height < 3:
            return

        border = self.colors.get("border", 0)

        self.put(screen, y, x, "╭" + "─" * (width - 2) + "╮", border)
        self.put(screen, y + height - 1, x,
                 "╰" + "─" * (width - 2) + "╯", border)

        for row in range(y + 1, y + height - 1):
            self.put(screen, row, x, "│", border)
            self.put(screen, row, x + width - 1, "│", border)

    def draw(self, screen, processor):
        screen.erase()

        height, width = screen.getmaxyx()

        colors = self.colors
        text = colors.get("text", 0)
        muted = colors.get("muted", 0)
        accent = colors.get("accent", 0)

        if height < 16 or width < 45:
            self.put(
                screen, 1, 2,
                "Terminal too small. Resize Kitty.",
                accent, True,
            )
            screen.refresh()
            return

        # Header
        self.put(
            screen, 0, 2,
            "◈ SHOWMEKEYGLOW",
            accent, True,
        )

        status = "● CAPTURING"
        self.put(
            screen, 0, width - len(status) - 3,
            status,
            colors.get("success", accent),
            True,
        )

        self.put(
            screen, 1, 2,
            "KEYBOARD MONITOR",
            muted,
        )

        self.put(
            screen, 2, 2,
            "─" * (width - 4),
            colors.get("border", 0),
        )

        # Active input panel
        panel_x = 2
        panel_y = 4
        panel_width = width - 4
        panel_height = 9

        self.draw_box(
            screen,
            panel_y,
            panel_x,
            panel_width,
            panel_height,
        )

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
                SPECIAL_KEYS.get(
                    key,
                    key.removeprefix("KEY_"),
                )
                for key in normal_keys
            ],
        ]

        symbol = processor.get_symbol(normal_keys, modifiers)
        combination = " + ".join(keys)

        self.key_display.draw(
            screen,
            keys,
            symbol,
            combination,
            colors,
        )

        # Recent events
        history_y = 15

        if history_y < height - 3:
            self.put(
                screen, history_y, 2,
                "RECENT EVENTS",
                text, True,
            )

            for index, event in enumerate(self.events):
                y = history_y + 1 + index

                if y >= height - 2:
                    break

                self.put(
                    screen, y, 2,
                    event.combination,
                    text,
                )

                self.put(
                    screen, y, width - 13,
                    event.state,
                    colors.get("success", accent)
                    if event.state == "PRESSED"
                    else muted,
                )

        # Footer
        self.put(
            screen,
            height - 1,
            2,
            "Q  QUIT",
            muted,
        )

        self.put(
            screen,
            height - 1,
            width - 20,
            "SHOWMEKEYGLOW 0.1.0",
            muted,
        )

        screen.refresh()
