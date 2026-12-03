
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
    readonly property var shownPins: expanded ? pins.slice(0, 6) : []
    property bool libraryPending: false
    property bool fabApplies: false
    property real fabWidth: 0
    property real fabHeight: 0
    readonly property alias fabSlot: railFabSlot
    readonly property alias miniHost: railMiniHost
    readonly property alias settingsHost: railSettingsHost
    property real shownWidth: expanded ? Math.max(220, Math.min(360, rail.parent ? rail.parent.width * 0.2 : 220)) : 96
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
        Layout.alignment: rail.expanded ? Qt.AlignLeft : Qt.AlignHCenter
        Layout.leftMargin: rail.expanded ? 24 : 0
        onClicked: rail.toggleRequested()
    }

    Item {
        id: railFabSlot

        objectName: "railFabSlot"
        visible: rail.fabApplies
        Layout.preferredWidth: visible ? rail.fabWidth : 0
        Layout.preferredHeight: visible ? rail.fabHeight : 0
        Layout.alignment: rail.expanded ? Qt.AlignLeft : Qt.AlignHCenter
        Layout.leftMargin: rail.expanded ? rail.itemInset : 0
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
            Layout.alignment: rail.expanded ? Qt.AlignLeft : Qt.AlignHCenter
            Layout.preferredWidth: rail.expanded ? rail.shownWidth - rail.itemInset : 80
            itemPadding: rail.itemInset
            Layout.preferredHeight: rail.expanded ? 56 : 64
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

        Layout.preferredWidth: rail.expanded ? rail.shownWidth - 2 * rail.itemInset : 48
        Layout.preferredHeight: 48
        Layout.alignment: rail.expanded ? Qt.AlignLeft : Qt.AlignHCenter
        Layout.leftMargin: rail.expanded ? rail.itemInset : 0
    }

    Item {
        id: railSettingsHost

        Layout.preferredWidth: rail.expanded ? rail.shownWidth - 2 * rail.itemInset : 48
        Layout.preferredHeight: 48
        Layout.alignment: rail.expanded ? Qt.AlignLeft : Qt.AlignHCenter
        Layout.leftMargin: rail.expanded ? rail.itemInset : 0
        Layout.bottomMargin: 20
    }

    Behavior on shownWidth {
        NumberAnimation {
            duration: Theme.springSpatialMs
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.springSpatial
        }

    }

}
