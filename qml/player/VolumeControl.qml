import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

RowLayout {
    id: control

    property bool showSlider: true
    property string buttonName: "exactVolumeButton"
    property string sliderName: "popupVolumeSlider"
    readonly property bool popupVisible: popup.visible
    property Item anchorItem: button
    property real previousVolume: 0.7

    function openFrom(item) {
        anchorItem = item || button;
        popup.open();
    }

    function toggleMute() {
        if (app.volume > 0) {
            previousVolume = app.volume;
            app.volume = 0;
        } else {
            app.volume = previousVolume;
        }
    }

    spacing: 0

    MButton {
        id: button

        objectName: control.buttonName
        symbol: app.volume > 0 ? "volume" : "mute"
        tip: control.showSlider ? (app.volume > 0 ? "Mute" : "Unmute") : "Volume · " + Math.round(app.volume * 100) + "%"
        selected: popup.visible
        onClicked: control.showSlider ? control.toggleMute() : control.openFrom(button)
    }

    SeekBar {
        volumeMode: true
        visible: control.showSlider
        Layout.preferredWidth: 168
    }

    Popup {
        id: popup

        property real bottomY: 0
        readonly property real expandedHeight: 232
        readonly property real collapsedHeight: 72

        function place() {
            const centre = control.anchorItem.mapToItem(parent, control.anchorItem.width / 2, control.anchorItem.height / 2);
            x = Math.max(12, Math.min(parent.width - width - 12, centre.x - width / 2));
            bottomY = Math.min(parent.height - 12, centre.y + padding + muteButton.implicitHeight / 2);
        }

        objectName: "volumePopup"
        parent: Overlay.overlay
        width: 64
        height: expandedHeight
        y: bottomY - height
        padding: 8
        focus: true
        onAboutToShow: place()
        onOpened: slider.forceActiveFocus()
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        contentItem: ColumnLayout {
            spacing: 4
            clip: true

            KanadeText {
                objectName: "volumePercentLabel"
                Layout.alignment: Qt.AlignHCenter
                text: Math.round(app.volume * 100)
                color: Theme.muted
                font.pixelSize: Theme.labelMedium
                labelRole: true
            }

            Slider {
                id: slider

                objectName: control.sliderName
                Layout.alignment: Qt.AlignHCenter
                Layout.fillHeight: true
                implicitWidth: Theme.sliderHandleHeight.xsmall
                orientation: Qt.Vertical
                from: 0
                to: 1
                stepSize: app.volumeStep / 100
                value: app.volume
                wheelEnabled: true
                Accessible.name: "Volume"
                onMoved: app.volume = value

                background: Item {
                    x: slider.leftPadding + (slider.availableWidth - width) / 2
                    y: slider.topPadding
                    width: 16
                    height: slider.availableHeight

                    Rectangle {
                        width: parent.width
                        height: Math.max(0, slider.handle.y - slider.topPadding - Theme.sliderGap)
                        radius: Theme.shapeFull(width)
                        bottomLeftRadius: 2
                        bottomRightRadius: 2
                        color: Theme.secondaryContainer
                    }

                    Rectangle {
                        y: Math.min(parent.height, slider.handle.y - slider.topPadding + slider.handle.height + Theme.sliderGap)
                        width: parent.width
                        height: parent.height - y
                        radius: Theme.shapeFull(width)
                        topLeftRadius: 2
                        topRightRadius: 2
                        color: Theme.primary
                    }

                }

                handle: Rectangle {
                    x: slider.leftPadding + (slider.availableWidth - width) / 2
                    y: slider.topPadding + slider.visualPosition * (slider.availableHeight - height)
                    width: Theme.sliderHandleHeight.xsmall
                    height: slider.pressed ? Theme.sliderHandlePressed : Theme.sliderHandle
                    radius: height / 2
                    color: Theme.primary
                }

            }

            MButton {
                id: muteButton

                objectName: "volumeMute"
                Layout.alignment: Qt.AlignHCenter
                symbol: app.volume > 0 ? "volume" : "mute"
                tip: app.volume > 0 ? "Mute" : "Unmute"
                onClicked: control.toggleMute()
            }

        }

        background: Rectangle {
            radius: Theme.shapeFull(width)
            color: Theme.high

            MElevation {
                anchors.fill: parent
                radius: parent.radius
                level: 3
            }

        }

        enter: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "height"
                    from: popup.collapsedHeight
                    to: popup.expandedHeight
                    duration: Theme.springSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springSpatial
                }

                NumberAnimation {
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Theme.springFastEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastEffects
                }

            }

        }

        exit: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "height"
                    to: popup.collapsedHeight
                    duration: Theme.springFastSpatialMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastSpatial
                }

                NumberAnimation {
                    property: "opacity"
                    to: 0
                    duration: Theme.springFastEffectsMs
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.springFastEffects
                }

            }

        }

    }

}
