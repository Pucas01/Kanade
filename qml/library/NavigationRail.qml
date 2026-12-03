
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"
import "../player"

ColumnLayout {
    id: rail

    property bool expandedPreference: false
    property bool roomToExpand: false
    readonly property bool expanded: expandedPreference && roomToExpand
    property string current: ""
    property var pins: []
    property var recents: []
    readonly property var shownRecents: recents.slice(0, 8)
    readonly property var shownPins: expansion > 0.5 ? pins.slice(0, 6) : []
    property bool libraryPending: false
    property bool fabApplies: false
    property real fabWidth: 0
    property real fabHeight: 0
    readonly property alias fabSlot: railFabSlot
    readonly property alias miniHost: railMiniHost
    readonly property alias settingsHost: railSettingsHost
    property real expansion: expanded ? 1 : 0
    readonly property real wideWidth: Math.max(220, Math.min(360, rail.parent ? rail.parent.width * 0.2 : 220))
    readonly property real shownWidth: 96 + (wideWidth - 96) * expansion
    readonly property real itemInset: 20
    property var pinSelected: function(item) {
        return false;
    }

    signal toggleRequested()
    signal chosen(string key)
    signal pinChosen(var item)

    objectName: "navigationRail"
    Accessible.role: Accessible.Pane
    Accessible.name: "Navigation"
    Layout.preferredWidth: shownWidth
    Layout.minimumWidth: shownWidth
    Layout.maximumWidth: shownWidth
    Layout.fillHeight: true
    Layout.topMargin: 24
    spacing: 4

    MButton {
        objectName: "navigationMenuButton"
        symbol: rail.expanded ? "menu_open" : "menu"
        tip: rail.expanded ? "Collapse navigation" : "Expand navigation"
        enabled: rail.roomToExpand
        Layout.alignment: Qt.AlignLeft
        Layout.leftMargin: (1 - rail.expansion) * (rail.shownWidth - width) / 2 + rail.expansion * 24
        onClicked: rail.toggleRequested()
    }

    Item {
        id: railFabSlot

        objectName: "railFabSlot"
        visible: rail.fabApplies
        Layout.preferredWidth: visible ? rail.fabWidth : 0
        Layout.preferredHeight: visible ? rail.fabHeight : 0
        Layout.alignment: Qt.AlignLeft
        Layout.leftMargin: (1 - rail.expansion) * (rail.shownWidth - rail.fabWidth) / 2 + rail.expansion * rail.itemInset
        Layout.topMargin: 4
        Layout.bottomMargin: 4
    }

    Repeater {
        model: [{
            "key": "home",
            "icon": "home",
            "label": "Home"
        }, {
            "key": "search",
            "icon": "search",
            "label": "Search"
        }, {
            "key": "library",
            "icon": "library",
            "label": "Library"
        }]

        MNavigationItem {
            required property var modelData

            objectName: "nav_" + modelData.key
            expanded: rail.expanded
            expansion: rail.expansion
            Layout.alignment: Qt.AlignLeft
            Layout.preferredWidth: 80 + (rail.shownWidth - rail.itemInset - 80) * rail.expansion
            Layout.leftMargin: (1 - rail.expansion) * (rail.shownWidth - 80) / 2
            itemPadding: rail.itemInset
            Layout.preferredHeight: 64 - 8 * rail.expansion
            symbol: modelData.icon
            text: modelData.label
            selected: rail.current === modelData.key
            badged: modelData.key === "library" && rail.libraryPending
            onClicked: rail.chosen(modelData.key)
        }

    }

    MDivider {
        objectName: "navigationDivider"
        visible: rail.shownPins.length > 0
        Layout.preferredWidth: rail.shownWidth - 2 * rail.itemInset
        Layout.alignment: Qt.AlignLeft
        Layout.leftMargin: rail.itemInset
        Layout.topMargin: 4
    }

    KanadeText {
        objectName: "navigationPinnedLabel"
        visible: rail.shownPins.length > 0
        text: "Pinned"
        color: Theme.muted
        font.pixelSize: Theme.titleSmall
        typeRole: "titleSmall"
        Layout.leftMargin: rail.itemInset + 16
        Layout.alignment: Qt.AlignLeft
    }

    Repeater {
        model: rail.shownPins

        MNavigationItem {
            required property var modelData
            required property int index

            objectName: "navPin_" + index
            expanded: true
            Layout.alignment: Qt.AlignLeft
            Layout.preferredWidth: rail.shownWidth - rail.itemInset
            Layout.preferredHeight: implicitHeight
            itemPadding: rail.itemInset
            artUrl: modelData.art || ""
            text: modelData.title || ""
            selected: rail.current === "library" && !!modelData.id && rail.pinSelected(modelData)
            onClicked: rail.pinChosen(modelData)
        }

    }

    MDivider {
        objectName: "navigationRecentDivider"
        visible: rail.shownRecents.length > 0
        Layout.preferredWidth: rail.shownWidth - 2 * rail.itemInset
        Layout.alignment: Qt.AlignLeft
        Layout.leftMargin: rail.itemInset
        Layout.topMargin: 4
        Layout.bottomMargin: 4
    }

    Repeater {
        model: rail.shownRecents

        AbstractButton {
            id: recent

            required property var modelData
            required property int index
            readonly property bool current: rail.current === "library" && rail.pinSelected(modelData)
            readonly property real artX: (1 - rail.expansion) * (rail.shownWidth - 44) / 2 + rail.expansion * (rail.itemInset + 6)

            objectName: "navRecent_" + index
            Layout.alignment: Qt.AlignLeft
            Layout.preferredWidth: rail.shownWidth
            Layout.preferredHeight: 56
            visible: y + height < rail.height - 150
            focusPolicy: Qt.StrongFocus
            hoverEnabled: true
            Accessible.name: modelData.title || ""
            onClicked: rail.pinChosen(modelData)

            background: Item {
                Rectangle {
                    x: (1 - rail.expansion) * (recent.width - 56) / 2 + rail.expansion * rail.itemInset
                    width: (1 - rail.expansion) * 56 + rail.expansion * (recent.width - rail.itemInset)
                    height: parent.height
                    radius: Theme.shapeLarge + (Theme.shapeFull(height) - Theme.shapeLarge) * rail.expansion
                    color: recent.current ? Theme.secondaryContainer : Theme.secondaryContainerText
                    opacity: recent.current ? 1 : recent.down ? Theme.pressedOpacity : recent.hovered || recent.visualFocus ? Theme.hoverOpacity : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.fast
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.fastEffectsCurve
                        }
                    }
                }
            }

            contentItem: Item {
                Artwork {
                    x: recent.artX
                    anchors.verticalCenter: parent.verticalCenter
                    width: 44
                    height: 44
                    url: recent.modelData.art || ""
                    radius: Theme.shapeMedium
                    pixels: 96
                }

                KanadeText {
                    x: recent.artX + 44 + 14
                    width: Math.max(0, recent.width - x - rail.itemInset)
                    anchors.verticalCenter: parent.verticalCenter
                    opacity: Math.max(0, rail.expansion * 2 - 1)
                    text: recent.modelData.title || ""
                    elide: Text.ElideRight
                    color: recent.current ? Theme.secondaryContainerText : Theme.text
                    font.pixelSize: Theme.labelLarge
                    labelRole: true
                    typeRole: "labelLarge"
                }
            }

            ToolTip.visible: hovered && rail.expansion < 0.5
            ToolTip.text: modelData.title || ""
            ToolTip.delay: 400
        }
    }

    Item {
        Layout.fillHeight: true
    }

    Item {
        id: railMiniHost

        Layout.preferredWidth: 48 + (rail.shownWidth - 2 * rail.itemInset - 48) * rail.expansion
        Layout.preferredHeight: 48
        Layout.alignment: Qt.AlignLeft
        Layout.leftMargin: (1 - rail.expansion) * (rail.shownWidth - 48) / 2 + rail.expansion * rail.itemInset
    }

    Item {
        id: railSettingsHost

        Layout.preferredWidth: 48 + (rail.shownWidth - 2 * rail.itemInset - 48) * rail.expansion
        Layout.preferredHeight: 48
        Layout.alignment: Qt.AlignLeft
        Layout.leftMargin: (1 - rail.expansion) * (rail.shownWidth - 48) / 2 + rail.expansion * rail.itemInset
        Layout.bottomMargin: 20
    }

    Behavior on expansion {
        NumberAnimation {
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

}
