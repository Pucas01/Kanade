
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

ColumnLayout {
    id: rail

    property bool expandedPreference: false
    property bool roomToExpand: false
    readonly property bool expanded: expandedPreference && roomToExpand
    property string current: ""
    property var pins: []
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

    SungText {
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
