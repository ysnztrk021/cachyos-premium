import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    property date now: new Date()
    Plasmoid.icon: "preferences-system-time"
    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical ? compactRepresentation : fullRepresentation
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }
    compactRepresentation: Item {
        Layout.preferredWidth: 100
        Layout.minimumWidth: 76
        Column {
            anchors.centerIn: parent
            spacing: 0
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(root.now, "HH:mm"); color: "#EAEAF2"; font.pixelSize: Math.max(10, Math.min(19, parent.parent.height * 0.50)) }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(root.now, "dd/MM/yyyy"); color: "#A9B1C6"; font.pixelSize: Math.max(8, Math.min(12, parent.parent.height * 0.30)) }
        }
        MouseArea { anchors.fill: parent; onClicked: root.expanded = !root.expanded }
    }
    fullRepresentation: CalendarView { now: root.now; opened: root.expanded }
}
