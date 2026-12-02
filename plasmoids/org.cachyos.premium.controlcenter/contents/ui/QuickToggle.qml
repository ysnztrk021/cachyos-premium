import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
QQC.AbstractButton {
    id: tile
    property string symbol: "preferences-system"
    property string subtitle: ""
    property bool selected: false
    implicitWidth: 180; implicitHeight: 55
    padding: 7
    background: Rectangle {
        radius: 12
        color: tile.selected ? (tile.hovered ? "#6950a5" : "#57408b") : (tile.hovered ? "#38435c" : "#253047")
        border.color: tile.activeFocus ? "#C4B5FD" : "transparent"
        opacity: tile.enabled ? 0.9 : 0.45
        Behavior on color { ColorAnimation { duration: 120 } }
    }
    contentItem: RowLayout {
        spacing: 7
        Rectangle {
            Layout.preferredWidth: 30; Layout.preferredHeight: 30; radius: 15
            color: tile.selected ? "#8B5CF6" : "#39445d"
            Kirigami.Icon { anchors.fill: parent; anchors.margins: 6; source: tile.symbol }
        }
        ColumnLayout {
            Layout.fillWidth: true; spacing: 2
            QQC.Label { Layout.fillWidth: true; text: tile.text; color: "#EAEAF2"; font.bold: true; elide: Text.ElideRight }
            QQC.Label { Layout.fillWidth: true; text: tile.subtitle; color: "#BEC5D8"; font.pixelSize: 11; elide: Text.ElideRight }
        }
    }
}
