import QtQuick
import QtQuick.Controls

MenuSeparator {
    property real inset: 0

    topPadding: 6
    bottomPadding: 6
    leftPadding: inset
    rightPadding: inset

    contentItem: Rectangle {
        implicitWidth: 220
        implicitHeight: 1
        color: Theme.outlineVariant
    }

}
