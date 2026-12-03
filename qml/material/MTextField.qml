
import QtQuick
import QtQuick.Controls

TextField {
    id: field

    property string variant: "outlined"
    readonly property bool filled: variant === "filled"
    property string label: ""
    readonly property bool labelInAccessibleTree: label.length > 0 && echoMode !== TextInput.Normal
    property color labelSurface: Theme.high
    property string supporting: ""
    property string errorText: ""
    readonly property bool errored: errorText.length > 0
    readonly property bool dimmed: !enabled
    readonly property color accent: dimmed ? onSurface(Theme.disabledSurfaceOpacity) : errored ? Theme.error : activeFocus ? Theme.primary : Theme.outline
    readonly property bool floatingLabel: activeFocus || length > 0 || preeditText.length > 0
    readonly property bool handlesTextInput: true
    readonly property real supportSpace: supportLine.visible ? supportLine.implicitHeight + 4 : 0

    function onSurface(amount) {
        return Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, amount);
    }

    function linkVisibleLabel() {
        if (field.labelInAccessibleTree && !Accessible.labelledBy)
            Accessible.labelledBy = fieldLabel;

    }

    implicitHeight: 56 + supportSpace
    leftPadding: 16
    rightPadding: 16
    topPadding: field.filled && field.label.length ? 24 : 16
    bottomPadding: (field.filled && field.label.length ? 8 : 16) + supportSpace
    selectByMouse: true
    verticalAlignment: TextInput.AlignVCenter
    font.family: Theme.fontFamily
    font.pixelSize: Theme.bodyLarge
    color: dimmed ? onSurface(Theme.disabledContentOpacity) : Theme.text
    placeholderTextColor: dimmed ? onSurface(Theme.disabledContentOpacity) : Theme.muted
    selectionColor: Theme.textSelection
    selectedTextColor: Theme.text
    bottomInset: supportSpace
    Accessible.name: field.label.length ? field.label : field.placeholderText
    onLabelInAccessibleTreeChanged: Qt.callLater(linkVisibleLabel)
    Component.onCompleted: Qt.callLater(linkVisibleLabel)
    Accessible.description: errored ? errorText : supporting

    KanadeText {
        id: fieldLabel

        objectName: "fieldLabel"
        x: field.leftPadding
        y: field.floatingLabel ? (field.filled ? 8 : -height / 2) : (field.height - field.supportSpace - height) / 2
        text: field.label
        visible: text.length > 0
        font.pixelSize: field.floatingLabel ? Theme.labelMedium : Theme.bodyLarge
        color: field.dimmed ? field.onSurface(Theme.disabledContentOpacity) : field.errored ? Theme.error : field.activeFocus ? Theme.primary : Theme.muted
        Accessible.name: field.label
        Accessible.ignored: !field.labelInAccessibleTree

        Rectangle {
            objectName: "fieldLabelMask"
            anchors.fill: parent
            anchors.leftMargin: -4
            anchors.rightMargin: -4
            color: field.labelSurface
            visible: field.floatingLabel && !field.filled
            z: -1
        }

        Behavior on y {
            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

        Behavior on font.pixelSize {
            NumberAnimation {
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

    }

    KanadeText {
        id: supportLine

        objectName: "fieldSupport"
        visible: text.length > 0
        x: field.leftPadding
        y: field.height - field.supportSpace + 4
        width: field.width - field.leftPadding - field.rightPadding
        text: field.errored ? field.errorText : field.supporting
        color: field.errored ? Theme.error : Theme.muted
        font.pixelSize: Theme.bodySmall
        wrapMode: Text.Wrap
        Accessible.ignored: true
    }

    cursorDelegate: MCaret {
    }

    background: Rectangle {
        objectName: "fieldContainer"
        radius: field.filled ? 0 : Theme.shapeExtraSmall
        topLeftRadius: field.filled ? Theme.shapeExtraSmall : radius
        topRightRadius: topLeftRadius
        color: field.filled ? (field.dimmed ? field.onSurface(0.04) : Theme.highest) : "transparent"
        border.width: field.filled ? 0 : field.activeFocus || field.errored ? 2 : 1
        border.color: field.accent

        Rectangle {
            objectName: "fieldIndicator"
            visible: field.filled
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: field.activeFocus || field.errored ? 2 : 1
            color: field.dimmed ? field.onSurface(Theme.disabledContentOpacity) : field.errored ? Theme.error : field.activeFocus ? Theme.primary : Theme.muted

            Behavior on color {
                ColorAnimation {
                    duration: Theme.fast
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.fastEffectsCurve
                }

            }

        }

        Behavior on border.color {
            ColorAnimation {
                duration: Theme.fast
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.fastEffectsCurve
            }

        }

    }

}
