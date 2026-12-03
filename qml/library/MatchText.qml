import QtQuick
import QtQuick.Controls
import "../material"

KanadeText {
    id: label

    property string sourceText: ""
    property string query: ""
    property bool revealFocused: false
    property bool tooltipEnabled: true
    property bool pointerHovered: false
    readonly property bool hoveredForTooltip: hover.hovered || pointerHovered
    property int tooltipRearm: 0

    function dismissTooltip() {
        tooltipRearm = hoveredForTooltip ? 1 : 3;
    }

    function escapeText(value) {
        return value.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
    }

    function marked(value, search) {
        const words = search.toLowerCase().trim().split(/\s+/).filter((w) => {
            return w.length > 0;
        });
        if (!words.length)
            return escapeText(value);

        const lower = value.toLowerCase();
        let result = "", i = 0;
        while (i < value.length) {
            let length = 0;
            for (const word of words) if (lower.slice(i, i + word.length) === word) {
                length = Math.max(length, word.length);
            }
            if (length) {
                result += "<b>" + escapeText(value.slice(i, i + length)) + "</b>";
                i += length;
            } else {
                result += escapeText(value[i]);
                ++i;
            }
        }
        return result;
    }

    onRevealFocusedChanged: {
        if (!revealFocused && tooltipRearm === 3) {
            tooltipRearm = 0;
        }
    }
    onHoveredForTooltipChanged: {
        if (!hoveredForTooltip && tooltipRearm === 1)
            tooltipRearm = 2;
        else if (hoveredForTooltip && tooltipRearm === 2)
            tooltipRearm = 0;
    }
    text: query.trim() ? marked(sourceText, query) : sourceText
    textFormat: query.trim() ? Text.StyledText : Text.PlainText
    Accessible.name: sourceText

    HoverHandler {
        id: hover
    }

    Loader {
        id: tooltipLoader

        readonly property bool wanted: label.tooltipRearm === 0 && label.tooltipEnabled && label.truncated && label.visible && (label.hoveredForTooltip || label.revealFocused)

        function releaseIfIdle() {
            if (!wanted && (!item || !item.visible))
                active = false;

        }

        active: false
        onWantedChanged: {
            if (wanted)
                active = true;
            else
                releaseIfIdle();
        }
        Component.onCompleted: {
            if (wanted) {
                active = true;
            }
        }

        sourceComponent: MTooltip {
            objectName: "fullTitleTip"
            parent: label
            visible: tooltipLoader.wanted
            onClosed: Qt.callLater(tooltipLoader.releaseIfIdle)
            delay: 650
            timeout: -1
            width: Math.min(360, label.Window.window ? label.Window.window.width - 32 : 360)
            text: label.sourceText

            contentItem: KanadeText {
                text: label.sourceText
                wrapMode: Text.Wrap
                maximumLineCount: 8
                font.pixelSize: Theme.bodySmall
                color: Theme.inverseSurfaceText
            }

        }

    }

}
