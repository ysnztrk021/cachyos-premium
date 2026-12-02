import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
ColumnLayout {
    id: view
    required property var controller
    signal back()
    spacing: 8
    RowLayout {
        Layout.fillWidth: true
        QQC.ToolButton { text: "‹ Retour"; onClicked: view.back() }
        QQC.Label { text: "Bluetooth"; font.bold: true; Layout.fillWidth: true }
        QQC.Switch { enabled: !!view.controller && view.controller.available; checked: enabled && view.controller.selected; onClicked: view.controller.toggle() }
    }
    QQC.Label { Layout.fillWidth: true; text: !view.controller || !view.controller.selected ? "Bluetooth désactivé ou indisponible" : "Appareils connus"; color: "#A9B1C6" }
    Repeater {
        model: view.controller && view.controller.selected ? view.controller.devices : []
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            visible: modelData.paired || modelData.connected
            ColumnLayout {
                Layout.fillWidth: true
                QQC.Label { Layout.fillWidth: true; text: modelData.name || "Appareil"; elide: Text.ElideRight; font.bold: true }
                QQC.Label { text: modelData.connected ? "Connecté" : "Non connecté"; color: "#A9B1C6"; font.pixelSize: 11 }
            }
            QQC.Button { text: modelData.connected ? "Déconnecter" : "Connecter"; onClicked: { if (modelData.connected) modelData.disconnectFromDevice(); else modelData.connectToDevice() } }
        }
    }
    QQC.Label { Layout.fillWidth: true; visible: !!view.controller && view.controller.selected; text: "Le jumelage de nouveaux appareils reste géré par KDE."; color: "#A9B1C6"; wrapMode: Text.Wrap; font.pixelSize: 11 }
}
