from PySide6.QtCore import QObject, Property, Signal, Slot


class QtBridge(QObject):
    activeModifiersChanged = Signal()
    outputSymbolChanged = Signal()
    updateRequested = Signal(dict, str)

    def __init__(self):
        super().__init__()

        self._active_modifiers = {
            "super": False,
            "shift": False,
            "alt": False,
            "altgr": False,
        }

        self._output_symbol = ""

        self.updateRequested.connect(self._update)

    @Property("QVariantMap", notify=activeModifiersChanged)
    def activeModifiers(self):
        return self._active_modifiers

    @Property(str, notify=outputSymbolChanged)
    def outputSymbol(self):
        return self._output_symbol

    @Slot(dict, str)
    def publish(self, modifiers, symbol):
        self.updateRequested.emit(modifiers, symbol)

    @Slot(dict, str)
    def _update(self, modifiers, symbol):
        self._active_modifiers = modifiers
        self._output_symbol = symbol

        self.activeModifiersChanged.emit()
        self.outputSymbolChanged.emit()
