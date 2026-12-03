
import QtQuick

Rectangle {
    id: caret

    readonly property Item field: parent
    property bool lit: true

    width: 2
    color: Theme.primary
    visible: !!field && field.cursorVisible && lit

    Timer {
        id: blink

        interval: Math.max(1, Qt.styleHints.cursorFlashTime / 2)
        running: !!caret.field && caret.field.cursorVisible && Qt.styleHints.cursorFlashTime > 0
        repeat: true
        onTriggered: caret.lit = !caret.lit
        onRunningChanged: caret.lit = true
    }

    Connections {
        function onCursorPositionChanged() {
            caret.lit = true;
            if (blink.running)
                blink.restart();

        }

        target: caret.field
    }

}
