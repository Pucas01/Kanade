import QtQuick
import QtQuick.Layouts

MButton {
    property bool opens: false

    trailingSymbol: opens ? "chevron" : ""
    leftAligned: true
    contentInset: 0
    labelSize: Theme.bodyLarge
    labelTypeRole: "bodyLarge"
    Layout.fillWidth: true
    Layout.minimumWidth: 0
}
