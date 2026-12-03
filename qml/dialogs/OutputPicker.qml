import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

Popup {
    id: popup

    property point anchorPosition: Qt.point(0, 0)

    function showAt(anchor) {
        const at = anchor.mapToItem(parent, 0, 0);
        anchorPosition = Qt.point(at.x + anchor.width, at.y);
        open();
    }

    objectName: "outputPicker"
    width: Math.min(330, parent.width - 32)
    height: Math.min(380, parent.height - 32, devices.contentHeight + 96)
    padding: 16
    focus: true
    x: Math.max(16, Math.min(parent.width - width - 16, anchorPosition.x - width))
    y: Math.max(16, Math.min(parent.height - height - 16, anchorPosition.y - height - 10))
    onOpened: {
        devices.currentIndex = app.audioDevices.findIndex((d) => {
            return d.id === app.audioDeviceId;
        });
        devices.forceActiveFocus();
    }
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    background: Rectangle {
        radius: Theme.shapeExtraLarge
        color: Theme.high
        border.width: 1
        border.color: Theme.outlineVariant
    }

    enter: Transition {
        NumberAnimation {
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.enterDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.enterCurve
        }

    }

    exit: Transition {
        NumberAnimation {
            property: "opacity"
            to: 0
            duration: Theme.exitDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.exitCurve
        }

    }

    contentItem: ColumnLayout {
        spacing: 8

        KanadeText {
            heading: true
            text: "Audio output"
            font.pixelSize: Theme.titleMedium
            typeRole: "titleMedium"
            Layout.fillWidth: true
        }

        ListView {
            MSmoothWheel {}
            id: devices

            objectName: "outputDevices"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: popup.visible ? app.audioDevices : []
            Keys.onReturnPressed: {
                const device = app.audioDevices[currentIndex];
                if (device) {
                    app.audioDeviceId = device.id;
                    popup.close();
                }
            }

            ScrollBar.vertical: MScrollBar {
            }

            delegate: MButton {
                required property var modelData
                required property int index

                objectName: "outputChoice_" + index
                width: devices.width - 8
                height: 48
                text: modelData.name
                leftAligned: true
                contentInset: 44
                selected: app.audioDeviceId === modelData.id
                tip: modelData.name
                Accessible.role: Accessible.RadioButton
                Accessible.checkable: true
                Accessible.checked: selected
                Accessible.onPressAction: clicked()
                onClicked: {
                    app.audioDeviceId = modelData.id;
                    popup.close();
                }

                MRadioButton {
                    objectName: "outputRadio_" + parent.index
                    anchors.left: parent.left
                    anchors.leftMargin: -4
                    anchors.verticalCenter: parent.verticalCenter
                    checked: parent.selected
                    enabled: false
                    presentational: true
                    Accessible.ignored: true
                }

            }

        }

    }

}
