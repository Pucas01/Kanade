import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../material"

MDialog {
    id: dialog

    objectName: "viewLayoutDialog"
    title: "View layout"
    modal: true
    standardButtons: Dialog.Close
    width: Math.min(500, parent.width - 32)
    height: Math.min(parent.height - 32, implicitHeight)

    Loader {
        anchors.fill: parent
        active: dialog.built

        sourceComponent: Component {
            ColumnLayout {
                spacing: 12

                KanadeText {
                    text: "Density"
                    font.pixelSize: Theme.titleMedium
                    typeRole: "titleMedium"
                }

                MSegmentedControl {
                    accessibleName: "View density"
                    options: [{
                        "key": -1,
                        "label": "Default",
                        "name": "viewDensityDefault"
                    }, {
                        "key": 0,
                        "label": "Comfortable",
                        "name": "viewDensityComfortable"
                    }, {
                        "key": 1,
                        "label": "Compact",
                        "name": "viewDensityCompact"
                    }]
                    value: app.viewDensity
                    onChosen: (value) => {
                        return app.viewDensity = value;
                    }
                }

                KanadeText {
                    visible: app.viewSupportsGrid
                    text: "Layout"
                    font.pixelSize: Theme.titleMedium
                    typeRole: "titleMedium"
                }

                MSegmentedControl {
                    visible: app.viewSupportsGrid
                    accessibleName: "Layout"
                    options: [{
                        "key": "grid",
                        "label": "Grid",
                        "name": "viewModeGrid"
                    }, {
                        "key": "list",
                        "label": "List",
                        "name": "viewModeList"
                    }]
                    value: app.viewMode
                    onChosen: (value) => {
                        return app.viewMode = value;
                    }
                }

            }

        }

    }

}
