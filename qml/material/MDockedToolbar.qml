
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: toolbar

    property bool vibrant: false
    property alias spacing: row.spacing
    default property alias content: row.data

    objectName: "dockedToolbar"
    implicitHeight: Theme.toolbarHeight
    radius: 0
    color: vibrant ? Theme.primaryContainer : Theme.container

    RowLayout {
        id: row

        anchors.fill: parent
        anchors.leftMargin: Theme.toolbarInset
        anchors.rightMargin: Theme.toolbarInset
        spacing: Theme.toolbarSpacingMin
    }

}
