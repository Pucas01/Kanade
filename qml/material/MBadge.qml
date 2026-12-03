
import QtQuick

Item {
    id: badge

    property int count: -1
    property int limit: 999
    property string subject: ""
    property bool present: true
    readonly property real inset: labelled ? 12 : 6
    readonly property real lift: labelled ? 14 : 6
    readonly property bool labelled: count >= 0
    readonly property string display: count > limit ? limit + "+" : String(count)

    visible: present && (!labelled || count > 0)
    implicitWidth: labelled ? Math.max(16, tally.implicitWidth + 8) : 6
    implicitHeight: labelled ? 16 : 6
    Accessible.role: Accessible.StaticText
    Accessible.name: labelled ? display + " " + subject : subject
    Accessible.ignored: !visible || subject.length === 0

    Rectangle {
        anchors.fill: parent
        radius: Theme.shapeFull(Math.min(width, height))
        color: Theme.error
    }

    KanadeText {
        id: tally

        anchors.centerIn: parent
        visible: badge.labelled
        text: badge.display
        font.pixelSize: Theme.labelSmall
        labelRole: true
        color: Theme.errorText
    }

}
