import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: root
    Plasmoid.icon: "start-here-kde"
    switchWidth: 620
    switchHeight: 400
    preferredRepresentation: (Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical) ? compactRepresentation : fullRepresentation
    compactRepresentation: MouseArea {
        implicitWidth: 36; implicitHeight: 36
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded
        Kirigami.Icon { anchors.fill: parent; anchors.margins: 1; source: Qt.resolvedUrl("premium-logo.svg"); active: parent.containsMouse }
    }
    Kicker.RootModel {
        id: apps
        autoPopulate: false
        appletInterface: root
        appNameFormat: 0
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: true
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        Component.onCompleted: {
            favoritesModel.initForClient("org.cachyos.premium.launcher.favorites." + Plasmoid.id)
            refresh()
        }
    }
    fullRepresentation: Launcher {
        backend: apps
        applet: root
        onCloseRequested: root.expanded = false
    }
    Component.onCompleted: Plasmoid.activationTogglesExpanded = true
}
