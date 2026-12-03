import QtQuick
import QtQuick.Controls
import QtQuick.Controls.impl
import QtQuick.Templates as T

T.Dialog {

    id: dialog

    readonly property bool fullScreen: parent ? parent.width < 600 : false
    readonly property real minimumWidth: 280
    readonly property real maximumWidth: 560
    property bool acceptEnabled: true
    property string acceptText: ""
    property Item initialFocus: null
    property Flickable scrollSource: null
    readonly property bool moreBelow: !!scrollSource && scrollSource.contentHeight > scrollSource.height + 1 && scrollSource.contentY < scrollSource.contentHeight - scrollSource.height - 1
    property bool built: false
    property bool standardFooter: false
    readonly property int dismissiveButtons: Dialog.Cancel | Dialog.Close | Dialog.Abort | Dialog.No | Dialog.NoToAll
    readonly property int footerActions: standardButtons & ~dismissiveButtons
    property string symbol: ""
    readonly property Component
    buttonBar: DialogButtonBox {
        visible: dialog.fullScreen ? dialog.footerActions !== Dialog.NoButton : dialog.standardButtons !== Dialog.NoButton
        alignment: Qt.AlignRight
        buttonLayout: DialogButtonBox.AndroidLayout
        implicitHeight: !visible ? 0 : dialog.fullScreen ? 56 : contentHeight + 48
        padding: dialog.fullScreen ? 8 : 24
        spacing: 8

        background: Item {
            Rectangle {
                objectName: "dialogScrollDivider"
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: Theme.outlineVariant
                visible: dialog.moreBelow
                opacity: visible ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.fast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.fastEffectsCurve
                    }

                }

            }

        }

        delegate: MButton {
            readonly property bool confirming: DialogButtonBox.buttonRole === DialogButtonBox.AcceptRole || DialogButtonBox.buttonRole === DialogButtonBox.YesRole

            objectName: dialog.objectName + "_button_" + DialogButtonBox.buttonRole
            visible: !dialog.fullScreen || (DialogButtonBox.buttonRole !== DialogButtonBox.RejectRole && DialogButtonBox.buttonRole !== DialogButtonBox.NoRole)
            ink: Theme.primary
            enabled: !confirming || dialog.acceptEnabled
            Component.onCompleted: {
                if (confirming && dialog.acceptText) {
                    text = Qt.binding(() => {
                    return dialog.acceptText;
                });
                }
            }
        }

    }

    function fitWidth(preferred) {
        if (!parent)
            return Math.min(preferred, maximumWidth);

        const room = parent.width - 48;
        return fullScreen ? parent.width : Math.min(room, Math.max(minimumWidth, Math.min(preferred, maximumWidth)));
    }

    function fitPanes(preferred) {
        if (!parent)
            return preferred;

        return fullScreen ? parent.width : Math.min(parent.width - 48, preferred);
    }

    function fitHeight(preferred) {
        if (!parent)
            return preferred;

        return fullScreen ? parent.height : Math.min(parent.height - 48, preferred);
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset, implicitContentWidth + leftPadding + rightPadding, implicitHeaderWidth, implicitFooterWidth)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset, implicitContentHeight + topPadding + bottomPadding + (implicitHeaderHeight > 0 ? implicitHeaderHeight + spacing : 0) + (implicitFooterHeight > 0 ? implicitFooterHeight + spacing : 0))
    focus: true
    onAboutToShow: {
        if (!footer) {
            footer = buttonBar.createObject(dialog);
            standardFooter = true;
        }
        built = true;
    }
    onOpened: {
        if (initialFocus) {
            initialFocus.forceActiveFocus(Qt.TabFocusReason);
        }
    }
    padding: 24
    topPadding: fullScreen ? 24 : 0
    bottomPadding: !fullScreen && standardFooter && footer && footer.visible ? 0 : 24
    anchors.centerIn: parent

    T.Overlay.modal: Rectangle {
        color: Theme.scrimColor()
    }

    T.Overlay.modeless: Rectangle {
        color: Color.transparent(dialog.palette.shadow, 0.12)
    }

    background: Rectangle {
        color: Theme.high
        radius: dialog.fullScreen ? 0 : Theme.shapeExtraLarge

        Loader {
            anchors.fill: parent
            z: -1
            active: dialog.built

            sourceComponent: MElevation {
                radius: dialog.background.radius
                level: dialog.fullScreen ? 0 : 3
            }

        }

    }

    header: Loader {
        active: dialog.built

        sourceComponent: Item {
            implicitHeight: dialog.fullScreen ? 56 : 24 + (dialogIcon.visible ? dialogIcon.height + 16 : 0) + titleLabel.implicitHeight + 16

            MButton {
                id: closeAffordance

                objectName: "dialogClose"
                visible: dialog.fullScreen
                symbol: "close"
                tip: "Close"
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                onClicked: dialog.reject()
            }

            Icon {
                id: dialogIcon

                objectName: "dialogIcon"
                visible: !dialog.fullScreen && dialog.symbol.length > 0
                name: dialog.symbol
                size: 24
                ink: Theme.secondary
                anchors.horizontalCenter: parent.horizontalCenter
                y: 24
            }

            KanadeText {
                id: titleLabel

                heading: true
                objectName: "dialogTitle"
                x: dialog.fullScreen ? closeAffordance.x + closeAffordance.width + 8 : 24
                width: parent.width - x - 24
                y: dialogIcon.visible ? dialogIcon.y + dialogIcon.height + 16 : dialog.fullScreen ? (parent.height - implicitHeight) / 2 : 24
                horizontalAlignment: dialogIcon.visible ? Text.AlignHCenter : Text.AlignLeft
                text: dialog.title
                font.pixelSize: Theme.headlineSmall
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }

            Rectangle {
                objectName: "dialogHeaderDivider"
                visible: dialog.fullScreen
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: Theme.outlineVariant
            }

        }

    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: Theme.enterDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.fastEffectsCurve
            }

            NumberAnimation {
                property: "scale"
                from: 0.94
                to: 1
                duration: Theme.springFastSpatialMs
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.springFastSpatial
            }

        }

    }

    exit: Transition {
        NumberAnimation {
            property: "opacity"
            from: 1
            to: 0
            duration: Theme.exitDuration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.fastEffectsCurve
        }

    }

}
