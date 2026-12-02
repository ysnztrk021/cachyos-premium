import QtQuick
import QtQuick.Controls as QQC
import org.kde.kirigami as Kirigami

Item {
    id: tile
    property string appLabel
    property var appIcon
    signal launch()
    signal favorite()
    Rectangle { anchors.fill: parent; anchors.margins: 4; radius: 9; color: mouse.containsMouse ? "#554078" : "#1525344b"; Behavior on color { ColorAnimation { duration: 120 } } }
    Column {
        anchors.centerIn: parent; width: parent.width - 14; spacing: 4
        Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 32; height: 32; source: tile.appIcon || "application-x-executable" }
        Text { width: parent.width; text: tile.appLabel; color: "#eaeaf2"; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; font.pixelSize: 12 }
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: event => { if (event.button === Qt.RightButton) menu.popup(); else tile.launch() } }
    QQC.Menu { id: menu; QQC.MenuItem { text: "Ajouter / retirer des favoris"; onTriggered: tile.favorite() } }
}
