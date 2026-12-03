
import QtQuick
import QtQuick.Controls
import "../library"

ListView {
    id: carousel

    property real cellWidth: 180
    property var openHandler: null

    objectName: "carousel"
    orientation: ListView.Horizontal
    spacing: 8
    leftMargin: 0
    rightMargin: 0
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    snapMode: ListView.SnapToItem
    flickDeceleration: 2400
    reuseItems: true
    cacheBuffer: Math.round(cellWidth * 2)

    ScrollBar.horizontal: MScrollBar {
    }

    delegate: Item {
        id: cell

        required property var modelData
        required property int index
        property bool pooled: false
        readonly property real offset: x - carousel.contentX
        readonly property real outside: Math.max(0, Math.max(-offset, offset + width - carousel.width))
        readonly property real squeeze: Math.max(0, Math.min(1, outside / width))
        readonly property bool leading: offset < 0
        readonly property real maskWidth: Math.max(48, width - squeeze * (width - 48))

        objectName: "carouselCell_" + index
        visible: !pooled
        ListView.onPooled: pooled = true
        ListView.onReused: pooled = false
        width: carousel.cellWidth
        height: carousel.height

        Item {
            objectName: "carouselMask"
            x: cell.leading ? cell.width - width : 0
            width: cell.maskWidth
            height: cell.height
            clip: true

            ArtCard {
                objectName: "carouselCard"
                width: carousel.cellWidth
                x: cell.leading ? parent.width - width : 0
                anchors.top: parent.top
                track: cell.modelData
                openHandler: carousel.openHandler
                corner: Theme.shapeExtraLarge
                parallax: cell.squeeze * (cell.leading ? 1 : -1)
            }

        }

    }

}
