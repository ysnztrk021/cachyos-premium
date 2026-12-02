import QtQuick
import QtQuick.Controls as QQC
import org.kde.kirigami as Kirigami

Item {
    id: tile
    property string appLabel
    property var appIcon
    property bool keyboardSelected: false
    signal launch()
    signal favorite()
    Rectangle { anchors.fill: parent; anchors.margins: 4; radius: 9; color: mouse.containsMouse || tile.keyboardSelected ? "#554078" : "#1525344b"; border.width: tile.keyboardSelected ? 1 : 0; border.color: "#8b5cf6"; Behavior on color { ColorAnimation { duration: 120 } } }
    Column {
        anchors.centerIn: parent; width: parent.width - 14; spacing: 4
        Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 32; height: 32; source: tile.appIcon || "application-x-executable" }
        Text { width: parent.width; text: tile.appLabel; color: "#eaeaf2"; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; font.pixelSize: 12 }
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: event => { if (event.button === Qt.RightButton) menu.popup(); else tile.launch() } }
    QQC.Menu { id: menu; QQC.MenuItem { text: "Ajouter / retirer des favoris"; onTriggered: tile.favorite() } }
}
