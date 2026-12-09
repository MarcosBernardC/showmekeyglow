import json
import sys
import threading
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

    engine.rootContext().setContextProperty("bridge", bridge)

    qml_file = Path(__file__).parent / "ui" / "qml" / "Main.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))

    if not engine.rootObjects():
        return 1

    capture = KeyCapture()
    processor = EventProcessor()

    process = capture.start()

    def reader():
        for line in process.stdout:
            try:
                data = json.loads(line)
                processor.process(data)

                active = {
                    MODIFIERS[key]
                    for key in processor.pressed
                    if key in MODIFIERS
                }

                bridge.publish(
                    {
                        "super": "SUPER" in active,
                        "shift": "SHIFT" in active,
                        "alt": "ALT" in active,
                        "altgr": "ALTGR" in active,
                    },
                    processor.get_symbol(
                        [
                            key for key in processor.pressed
                            if key not in MODIFIERS
                        ],
                        list(active),
                    ),
                )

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
