import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.plasma.plasma5support as P5
ColumnLayout {
    id: panel
    signal closeRequested()
    property string profile: ""
    property string errorText: ""
    property bool busy: false
    spacing: 4
    function run(command) { engine.connectSource(command) }
    function refresh() { run("powerprofilesctl get") }
    P5.DataSource {
        id: engine
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === "powerprofilesctl get") {
                panel.profile = data["exit code"] === 0 ? String(data.stdout).trim() : ""
                panel.busy = false
            } else if (source.indexOf("powerprofilesctl set ") === 0) {
                panel.errorText = data["exit code"] === 0 ? "" : "Profil indisponible"
                panel.refresh()
            }
        }
    }
    Timer { interval: 5000; running: panel.visible && !panel.busy; repeat: true; triggeredOnStart: true; onTriggered: panel.refresh() }
    QQC.Label { text: "Profil énergétique"; color: "#EAEAF2"; font.bold: true }
    RowLayout {
        Layout.fillWidth: true; spacing: 6
        Repeater {
            model: [{label:"Économie",key:"power-saver",icon:"leaf"},{label:"Équilibré",key:"balanced",icon:"scale"},{label:"Performance",key:"performance",icon:"speed"}]
            delegate: PremiumAction {
                required property var modelData
                Layout.fillWidth: true; Layout.preferredWidth: 1
                text: modelData.label; symbol: modelData.icon; stacked: true
                selected: panel.profile === modelData.key
                enabled: panel.profile !== "" && !panel.busy
                onClicked: { panel.busy = true; panel.run("powerprofilesctl set " + modelData.key) }
            }
        }
    }
    QQC.Label { visible: panel.profile === "" || panel.errorText !== ""; text: panel.errorText || "Service de profils non disponible"; color: "#A9B1C6"; font.pixelSize: 11 }
    GridLayout {
        Layout.fillWidth: true; columns: 2; columnSpacing: 6; rowSpacing: 5
        Repeater {
            model: [
                {label:"Écrans",icon:"monitor",cmd:"systemsettings kcm_kscreen"},
                {label:"Lumière nocturne",icon:"moon",cmd:"systemsettings kcm_nightlight"},
                {label:"Capture",icon:"camera",cmd:"spectacle"},
                {label:"Paramètres",icon:"settings",cmd:"systemsettings"}
            ]
            delegate: PremiumAction {
                required property var modelData
                Layout.fillWidth: true; Layout.preferredWidth: 1
                text: modelData.label; symbol: modelData.icon
                onClicked: { panel.run(modelData.cmd); panel.closeRequested() }
            }
        }
    }
}
