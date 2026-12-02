import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.notificationmanager as NM

PlasmoidItem {
    id: root
    Plasmoid.icon: "notifications"
    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical ? compactRepresentation : fullRepresentation
    NM.Notifications {
        id: notificationHistory
        showNotifications: true
        showJobs: false
        showExpired: true
        showDismissed: true
        showAddedDuringInhibition: true
        groupMode: NM.Notifications.GroupApplicationsFlat
        groupLimit: 0
        sortMode: NM.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
    }
    NM.Notifications {
        id: countHistory
        showNotifications: true
        showJobs: false
        showExpired: true
        showDismissed: true
        showAddedDuringInhibition: true
        groupMode: NM.Notifications.GroupDisabled
        sortMode: NM.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
    }
    NM.Settings { id: settings; live: true }
    property double now: Date.now()
    readonly property bool quiet: new Date(settings.notificationsInhibitedUntil).getTime() > now
    Timer { interval: 1000; repeat: true; running: true; onTriggered: root.now = Date.now() }
    onExpandedChanged: if (!expanded) notificationHistory.lastRead = new Date()
    compactRepresentation: Item {
        Layout.preferredWidth: 36
        Layout.minimumWidth: 28
        Image { anchors.centerIn: parent; width: Math.min(parent.width, parent.height) * 0.65; height: width; source: root.quiet ? "moon.svg" : "bell.svg" }
        Rectangle {
            visible: notificationHistory.unreadNotificationsCount > 0
            anchors.right: parent.right; anchors.top: parent.top
            radius: height / 2; height: 15; width: Math.max(15, badgeText.implicitWidth + 7); color: "#8B5CF6"
            Text { id: badgeText; anchors.centerIn: parent; text: notificationHistory.unreadNotificationsCount > 99 ? "99+" : String(notificationHistory.unreadNotificationsCount); color: "white"; font.pixelSize: 10 }
        }
        MouseArea { anchors.fill: parent; onClicked: root.expanded = !root.expanded }
    }
    fullRepresentation: NotificationView {
        history: notificationHistory
        actualCount: countHistory.count
        quiet: root.quiet
        onToggleQuiet: { settings.notificationsInhibitedUntil = root.quiet ? new Date(0) : new Date(Date.now() + 3600000); settings.save(); root.now = Date.now() }
    }
}
