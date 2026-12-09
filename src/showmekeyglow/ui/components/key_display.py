class KeyDisplay:
    def draw(self, screen, keys, symbol, combination):
        height, width = screen.getmaxyx()
        center = width // 2

        def write(y, value, attr=0):
            if 0 <= y < height:
                x = max(0, (width - len(value)) // 2)
                screen.addnstr(y, x, value, width - x - 1, attr)

        key_y = max(2, height // 2 - 2)

        if keys:
            key_width = 12
            gap = 2
            total_width = len(keys) * key_width + (len(keys) - 1) * gap
            start_x = max(0, center - total_width // 2)

            for index, key in enumerate(keys):
                x = start_x + index * (key_width + gap)
                label = f"[ {key} ]"

                if x < width - 1:
                    screen.addnstr(key_y, x, label, width - x - 1)

        write(key_y + 2, symbol or "·")
        write(key_y + 4, combination or "Waiting for input...")
