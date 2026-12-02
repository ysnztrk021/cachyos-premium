import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.plasma.plasma5support as P5
Item {
    implicitHeight: row.implicitHeight
    P5.DataSource { id: power; engine: "powermanagement"; connectedSources: ["Battery", "AC Adapter"]; interval: 5000 }
    readonly property var battery: power.data["Battery"] || ({})
    readonly property var ac: power.data["AC Adapter"] || ({})
    RowLayout {
        id: row; anchors.fill: parent
        Rectangle {
            Layout.preferredWidth: 42; Layout.preferredHeight: 15; radius: 4
            color: "transparent"; border.color: "#A9B1C6"
            visible: typeof battery["Percent"] === "number"
            Rectangle { x: 2; y: 2; height: parent.height - 4; width: (parent.width - 4) * Math.max(0, Math.min(100, Number(battery["Percent"]) || 0)) / 100; radius: 2; color: "#8B5CF6" }
        }
        QQC.Label { Layout.fillWidth: true; color: "#BEC5D8"; text: typeof battery["Percent"] === "number" ? "Batterie : " + battery["Percent"] + " %" + (ac["Plugged in"] === true ? " · Secteur" : "") : "Batterie : information indisponible" }
    }
}
