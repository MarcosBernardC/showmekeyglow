from PySide6.QtCore import QObject, Property, Signal, Slot


class QtBridge(QObject):
    activeModifiersChanged = Signal()
    outputSymbolChanged = Signal()
    recentEventsChanged = Signal()

    quitRequested = Signal()

    updateRequested = Signal(dict, str, list)

    def __init__(self):
        super().__init__()

        self._active_modifiers = {
            "super": False,
            "shift": False,
            "alt": False,
            "altgr": False,
        }

        self._output_symbol = ""
        self._recent_events = []

        self.updateRequested.connect(self._update)

    @Property("QVariantMap", notify=activeModifiersChanged)
    def activeModifiers(self):
        return self._active_modifiers

    @Property(str, notify=outputSymbolChanged)
    def outputSymbol(self):
        return self._output_symbol

    @Property("QVariantList", notify=recentEventsChanged)
    def recentEvents(self):
        return self._recent_events

    @Slot(dict, str, list)
    def publish(self, modifiers, symbol, events):
        self.updateRequested.emit(modifiers, symbol, events)

    @Slot(dict, str, list)
    def _update(self, modifiers, symbol, events):
        self._active_modifiers = modifiers
        self._output_symbol = symbol
        self._recent_events = events

        self.activeModifiersChanged.emit()
        self.outputSymbolChanged.emit()
        self.recentEventsChanged.emit()
