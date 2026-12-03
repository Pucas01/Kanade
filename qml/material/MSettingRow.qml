import QtQuick
import QtQuick.Layouts

MButton {
    property bool opens: false

    trailingSymbol: opens ? "chevron" : ""
    leftAligned: true
    contentInset: 16
    labelSize: Theme.bodyLarge
    labelTypeRole: "bodyLarge"
    Layout.fillWidth: true
    Layout.leftMargin: -16
    Layout.rightMargin: -16
    Layout.minimumWidth: 0
}
