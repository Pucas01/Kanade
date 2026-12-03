
import QtQuick

Item {
    id: shade

    property int level: 0
    property real radius: 0
    readonly property int steps: 5
    readonly property int step: Math.max(0, Math.min(5, level))
    readonly property var rings: {
        if (shade.step <= 0)
            return [];

        const layers = [[Theme.elevationKey[shade.step], Theme.elevationKeyOpacity], [Theme.elevationAmbient[shade.step], Theme.elevationAmbientOpacity]];
        const out = [];
        for (let l = 0; l < layers.length; ++l) {
            const drop = layers[l][0][0], blur = layers[l][0][1], spread = layers[l][0][2];
            for (let i = 1; i <= shade.steps; ++i) out.push({
                "reach": spread + blur * i / shade.steps,
                "drop": drop,
                "alpha": layers[l][1] / shade.steps
            })
        }
        return out;
    }

    objectName: "elevation"
    visible: step > 0
    z: -1

    Loader {
        anchors.fill: parent
        active: shade.step > 0

        sourceComponent: Repeater {
            model: shade.rings

            delegate: Rectangle {
                required property var modelData

                objectName: "elevationRing"
                x: -modelData.reach
                y: -modelData.reach + modelData.drop
                width: shade.width + modelData.reach * 2
                height: shade.height + modelData.reach * 2
                radius: shade.radius + modelData.reach
                color: Qt.rgba(0, 0, 0, modelData.alpha)
            }

        }

    }

}
