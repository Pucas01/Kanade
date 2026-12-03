import QtQuick

Text {
    id: label

    property bool emphasized: false
    property bool labelRole: false
    property string typeRole: ""
    property bool heading: false
    property bool scaled: false
    property real metricSize: Theme.bodyMedium
    property real lineSpacing: 0

    objectName: "kanadeText"
    Accessible.role: heading ? Accessible.Heading : Accessible.StaticText
    font.family: Theme.fontFamily
    font.variableAxes: ({
        "wdth": Theme.regularWidth
    })
    color: Theme.text
    font.pixelSize: Theme.bodyMedium
    font.weight: Theme.weightFor(emphasized, labelRole, metricSize, typeRole)
    onFontChanged: {
        if (metricSize !== label.font.pixelSize) {
            metricSize = label.font.pixelSize;
        }
    }
    Component.onCompleted: metricSize = font.pixelSize
    font.letterSpacing: Theme.trackingFor(metricSize, labelRole, typeRole, emphasized)
    lineHeight: lineSpacing > 0 ? Math.round(font.pixelSize * lineSpacing) : Theme.lineFor(font.pixelSize, labelRole, typeRole)
    lineHeightMode: Text.FixedHeight
    textFormat: Text.PlainText
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
