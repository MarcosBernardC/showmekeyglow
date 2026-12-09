from dataclasses import dataclass


MODIFIERS = {
    "KEY_LEFTCTRL": "CTRL",
    "KEY_RIGHTCTRL": "CTRL",
    "KEY_LEFTSHIFT": "SHIFT",
    "KEY_RIGHTSHIFT": "SHIFT",
    "KEY_LEFTALT": "ALT",
    "KEY_RIGHTALT": "ALT",
    "KEY_LEFTMETA": "SUPER",
    "KEY_RIGHTMETA": "SUPER",
}

SPECIAL_KEYS = {
    "KEY_SPACE": "SPACE",
    "KEY_ENTER": "ENTER",
    "KEY_ESC": "ESC",
    "KEY_TAB": "TAB",
    "KEY_BACKSPACE": "BACKSPACE",
    "KEY_DELETE": "DELETE",
    "KEY_UP": "UP",
    "KEY_DOWN": "DOWN",
    "KEY_LEFT": "LEFT",
    "KEY_RIGHT": "RIGHT",
}

SHIFT_SYMBOLS = {
    "1": "!",
    "2": '"',
    "3": "·",
    "4": "$",
    "5": "%",
    "6": "&",
    "7": "/",
    "8": "(",
    "9": ")",
    "0": "=",
    "MINUS": "?",
    "EQUAL": "¿",
    "GRAVE": "ª",
    "COMMA": ";",
    "DOT": ":",
    "BACKSLASH": "Ç",
    "RIGHTBRACE": "*",
    "LEFTBRACE": "^",
    "APOSTROPHE": "¨",
    "SLASH": "_",
    "-": "_",
    "=": "+",
    "[": "{",
    "]": "}",
    ";": ":",
    "'": '"',
    ",": "<",
    ".": ">",
    "/": "?",
    "\\": "|",
    "`": "~",
}

@dataclass
class KeyEvent:
    timestamp: str
    combination: str
    final_symbol: str
    state: str


class EventProcessor:
    def __init__(self):
        self.pressed = {}

    def process(self, data: dict):
        if data.get("event_name") != "KEYBOARD_KEY":
            return None

        key = data.get("key_name", "UNKNOWN")
        state = data.get("state_name", "UNKNOWN")

        if state == "PRESSED":
            self.pressed[key] = True
        elif state == "RELEASED":
            self.pressed.pop(key, None)
        else:
            return None

        active = list(self.pressed)

        modifiers = [
            MODIFIERS[key]
            for key in active
            if key in MODIFIERS
        ]

        normal_keys = [
            key for key in active
            if key not in MODIFIERS
        ]

        labels = [
            *modifiers,
            *[
                SPECIAL_KEYS.get(key, key.removeprefix("KEY_"))
                for key in normal_keys
            ],
        ]

        combination = " + ".join(labels) or "-"

        final_symbol = self.get_symbol(normal_keys, modifiers)

        return KeyEvent(
            timestamp=str(data.get("time_stamp", "")),
            combination=combination,
            final_symbol=final_symbol,
            state=state,
        )

    @staticmethod
    def get_symbol(keys, modifiers):
        if not keys:
            return ""

        key = keys[-1].removeprefix("KEY_")

        if key in SPECIAL_KEYS:
            return f"[{SPECIAL_KEYS['KEY_' + key]}]"

        if "SHIFT" in modifiers:
            if key in SHIFT_SYMBOLS:
                return SHIFT_SYMBOLS[key]

            if len(key) == 1 and key.isalpha():
                return key.upper()

        if len(key) == 1:
            return key.lower() if key.isalpha() else key

        return ""
