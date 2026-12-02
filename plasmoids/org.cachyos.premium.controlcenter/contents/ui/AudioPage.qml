import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.plasma.private.volume as Audio
ColumnLayout {
    id: view
    signal back()
    readonly property var currentSink: Audio.Server.defaultSink
    spacing: 10
    Audio.SinkModel { id: outputs }
    RowLayout {
        Layout.fillWidth: true
        QQC.ToolButton { text: "‹ Retour"; onClicked: view.back() }
        QQC.Label { text: "Audio"; font.bold: true; color: "#EAEAF2"; Layout.fillWidth: true }
        PremiumAction { text: view.currentSink && view.currentSink.muted ? "Muet" : "Son actif"; symbol: view.currentSink && view.currentSink.muted ? "mute" : "audio"; selected: !!view.currentSink && view.currentSink.muted; enabled: !!view.currentSink; Layout.preferredWidth: 108; onClicked: view.currentSink.muted = !view.currentSink.muted }
    }
    QQC.Label { text: "Sorties audio"; font.bold: true; color: "#C4B5FD" }
    QQC.Label { text: "Choisis où diffuser le son."; color: "#A9B1C6"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
    Repeater {
        id: devices
        model: outputs
        delegate: QQC.AbstractButton {
            id: output
            required property var model
            readonly property var device: model.PulseObject
            readonly property bool chosen: !!device && !!view.currentSink && device.index === view.currentSink.index
            Layout.fillWidth: true
            implicitHeight: 60
            padding: 10
            enabled: !!device
            background: Rectangle { radius: 11; color: output.chosen ? "#57408B" : output.hovered ? "#39435D" : "#99253047"; border.color: output.chosen || output.activeFocus ? "#A78BFA" : "#35405B" }
            contentItem: RowLayout {
                spacing: 10
                LineIcon { symbol: output.device && /headphone|headset/i.test(output.device.formFactor + " " + output.device.description) ? "headphones" : output.device && /hdmi|displayport/i.test(output.device.description) ? "monitor" : "audio"; Layout.preferredWidth: 24; Layout.preferredHeight: 24 }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 3
                    QQC.Label { Layout.fillWidth: true; text: output.device ? output.device.description || output.device.name : "Sortie audio"; color: "#EAEAF2"; elide: Text.ElideRight; font.bold: true }
                    QQC.Label { text: output.chosen ? "Sortie actuelle" : "Sélectionner"; color: "#BEC5D8"; font.pixelSize: 11 }
                }
                LineIcon { symbol: output.chosen ? "check" : "circle"; Layout.preferredWidth: 18; Layout.preferredHeight: 18 }
            }
            onClicked: {
                if (!device) return
                device["default"] = true
                device.switchStreams()
            }
        }
    }
    QQC.Label { visible: devices.count === 0; text: "Aucune sortie audio disponible"; color: "#A9B1C6"; Layout.fillWidth: true; wrapMode: Text.WordWrap }
    Rectangle {
        Layout.fillWidth: true; Layout.preferredHeight: 78; radius: 12; color: "#99253047"
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 10
            RowLayout {
                LineIcon { symbol: "audio"; Layout.preferredWidth: 20; Layout.preferredHeight: 20 }
                QQC.Label { text: "Volume de la sortie"; color: "#EAEAF2"; Layout.fillWidth: true }
                QQC.Label { text: view.currentSink ? Math.round(view.currentSink.volume / 65536 * 100) + " %" : "—"; color: "#C4B5FD" }
            }
            PremiumSlider { Layout.fillWidth: true; from: 0; to: 100; stepSize: 1; enabled: !!view.currentSink && view.currentSink.volumeWritable; value: view.currentSink ? Math.min(100, view.currentSink.volume / 65536 * 100) : 0; onMoved: if (view.currentSink) view.currentSink.volume = Math.round(value * 65536 / 100) }
        }
    }
}
