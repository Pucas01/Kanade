
import QtQuick

Rectangle {
    id: card

    property string variant: "filled"
    default property alias content: body.data

    radius: Theme.shapeMedium
    color: variant === "filled" ? Theme.highest : variant === "outlined" ? Theme.surface : Theme.surfaceLow
    border.width: variant === "outlined" ? 1 : 0
    border.color: Theme.outlineVariant

    MElevation {
        anchors.fill: parent
        radius: parent.radius
        level: card.variant === "elevated" ? 1 : 0
    }

    Item {
        id: body

        anchors.fill: parent
    }

}
