import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.plasma.networkmanagement as NM
ColumnLayout {
    id: view
    required property var radio
    required property var handler
    signal back()
    spacing: 8
    property string message: ""
    NM.NetworkModel { id: networks }
    RowLayout {
        Layout.fillWidth: true
        QQC.ToolButton { text: "‹ Retour"; onClicked: view.back() }
        QQC.Label { text: "Wi-Fi"; font.bold: true; Layout.fillWidth: true }
        QQC.Switch { checked: view.radio.wirelessEnabled; enabled: view.radio.wirelessHwEnabled; onClicked: view.handler.enableWireless(checked) }
    }
    QQC.Button { Layout.fillWidth: true; text: "Actualiser les réseaux"; enabled: view.radio.wirelessEnabled; onClicked: view.handler.requestScan() }
    QQC.Label { Layout.fillWidth: true; visible: !view.radio.wirelessEnabled; text: "Wi-Fi désactivé" }
    QQC.Label { Layout.fillWidth: true; visible: view.message !== ""; text: view.message; wrapMode: Text.Wrap }
    Repeater {
        model: networks
        delegate: ColumnLayout {
            id: entry
            Layout.fillWidth: true
            visible: view.radio.wirelessEnabled && model.Type === NM.Enums.Wireless && !!model.DevicePath && (!!model.SpecificPath || model.ConnectionState === NM.Enums.Activated)
            property bool connected: model.ConnectionState === NM.Enums.Activated
            property bool saved: !!model.ConnectionPath
            property bool openNetwork: model.SecurityType === NM.Enums.NoneSecurity
            property bool personal: [NM.Enums.WpaPsk, NM.Enums.Wpa2Psk, NM.Enums.SAE].indexOf(model.SecurityType) >= 0
            property bool editing: false
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 2
                    QQC.Label { Layout.fillWidth: true; text: model.Name || model.Ssid || "Réseau"; elide: Text.ElideRight; font.bold: true }
                    QQC.Label { Layout.fillWidth: true; text: (entry.connected ? "Connecté · " : "") + (model.Signal || 0) + " % · " + (entry.openNetwork ? "Ouvert" : "Sécurisé"); color: "#A9B1C6"; font.pixelSize: 11 }
                }
                QQC.Button {
                    text: entry.connected ? "Déconnecter" : "Connecter"
                    onClicked: {
                        if (entry.connected) view.handler.deactivateConnection(model.ConnectionPath, model.DevicePath)
                        else if (entry.saved) view.handler.activateConnection(model.ConnectionPath, model.DevicePath, model.SpecificPath)
                        else if (entry.openNetwork) view.handler.addAndActivateConnection(model.DevicePath, model.SpecificPath)
                        else if (entry.personal) entry.editing = !entry.editing
                        else view.message = "Ce type de sécurité nécessite la configuration réseau avancée de KDE."
                    }
                }
            }
            RowLayout {
                visible: entry.editing
                Layout.fillWidth: true
                QQC.TextField { id: password; Layout.fillWidth: true; placeholderText: "Mot de passe Wi-Fi"; echoMode: TextInput.Password; onVisibleChanged: if (!visible) clear() }
                QQC.Button { text: "Valider"; enabled: password.text.length >= 8; onClicked: { view.handler.addAndActivateConnection(model.DevicePath, model.SpecificPath, password.text); password.clear(); entry.editing = false } }
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#34405A" }
        }
    }
    Component.onCompleted: if (radio.wirelessEnabled) handler.requestScan()
}
