class KeyDisplay:
    def draw(self, screen, keys, symbol, combination, colors):
        height, width = screen.getmaxyx()

        def write(y, x, value, color=0, bold=False):
            if not (0 <= y < height and 0 <= x < width - 1):
                return

            attr = color
            if bold:
                import curses
                attr |= curses.A_BOLD

            try:
                screen.addnstr(y, x, value, width - x - 1, attr)
            except curses.error:
                pass

        center = width // 2

        write(0, 0, "ACTIVE INPUT", colors["muted"], True)

        if keys:
            labels = [f" {key} " for key in keys]
            total_width = sum(len(label) for label in labels)
            total_width += (len(labels) - 1) * 2

            x = max(1, center - total_width // 2)

            for label in labels:
                write(2, x, label, colors["key"], True)
                x += len(label) + 2

        display_symbol = symbol or "·"

        write(
            4,
            0,
            display_symbol,
            colors["accent"],
            True,
        )

        write(
            6,
            0,
            combination or "Waiting for input...",
            colors["text"],
        )
