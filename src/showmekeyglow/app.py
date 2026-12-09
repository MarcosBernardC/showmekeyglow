import json
import sys
import threading
from collections import deque
from pathlib import Path

from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from .capture import KeyCapture
from .events import EventProcessor, MODIFIERS
from .ui.qt_bridge import QtBridge


def main():
    app = QGuiApplication(sys.argv)

    engine = QQmlApplicationEngine()
    bridge = QtBridge()

    bridge.quitRequested.connect(app.quit)

    engine.rootContext().setContextProperty("bridge", bridge)

    qml_file = Path(__file__).parent / "ui" / "qml" / "Main.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))

    if not engine.rootObjects():
        return 1

    capture = KeyCapture()
    processor = EventProcessor()
    recent_events = deque(maxlen=5)

    process = capture.start()

    def reader():
        for line in process.stdout:
            try:
                data = json.loads(line)
                event = processor.process(data)

                if event is None:
                    continue

                recent_events.appendleft({
                    "timestamp": event.timestamp,
                    "combination": event.combination,
                    "final_symbol": event.final_symbol,
                    "state": event.state,
                })

                active = {
                    MODIFIERS[key]
                    for key in processor.pressed
                    if key in MODIFIERS
                }

                normal_keys = [
                    key for key in processor.pressed
                    if key not in MODIFIERS
                ]

                bridge.publish(
                    {
                        "super": "SUPER" in active,
                        "shift": "SHIFT" in active,
                        "alt": "ALT" in active,
                        "altgr": "ALTGR" in active,
                    },
                    processor.get_symbol(normal_keys, list(active)),
                    list(recent_events),
                )

                if (
                    event.state == "PRESSED"
                    and set(active) == {"CTRL", "SHIFT"}
                    and set(normal_keys) == {"KEY_Q"}
                ):
                    bridge.quitRequested.emit()
                    break

            except (json.JSONDecodeError, ValueError):
                continue

    thread = threading.Thread(target=reader, daemon=True)
    thread.start()

    try:
        return app.exec()
    except KeyboardInterrupt:
        return 0
    finally:
        capture.stop()
        thread.join(timeout=2)
        engine.deleteLater()


if __name__ == "__main__":
    sys.exit(main())
