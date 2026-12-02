import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
PlasmoidItem {
    id: root
    Plasmoid.icon: "preferences-system"
    switchWidth: 440
    switchHeight: 440
    preferredRepresentation: (Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical) ? compactRepresentation : fullRepresentation
    compactRepresentation: MouseArea {
        implicitWidth: 36; implicitHeight: 36
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded
        Kirigami.Icon { anchors.fill: parent; anchors.margins: 3; source: Qt.resolvedUrl("control.svg"); active: parent.containsMouse }
    }
    fullRepresentation: ControlCenter { onCloseRequested: root.expanded = false }
    Component.onCompleted: Plasmoid.activationTogglesExpanded = true
}
