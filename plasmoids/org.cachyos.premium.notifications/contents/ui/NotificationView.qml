import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import QtQuick.Window
import org.kde.notificationmanager as NM

Item {
    id: page
    required property var history
    required property int actualCount
    required property bool quiet
    property var collapsedGroups: ({})
    function isCollapsed(name) { return collapsedGroups[name] === true }
    function toggleGroup(name) {
        let next = Object.assign({}, collapsedGroups)
        next[name] = !isCollapsed(name)
        collapsedGroups = next
    }
    signal toggleQuiet()
    implicitWidth: 410
    implicitHeight: Math.min(Math.max(240, Screen.desktopAvailableHeight - 100), body.implicitHeight + 32)
    Layout.minimumWidth: 350
    Layout.preferredWidth: implicitWidth
    Layout.maximumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredHeight: implicitHeight
    Layout.maximumHeight: implicitHeight
    ColumnLayout {
        id: body
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10
        RowLayout {
            Layout.fillWidth: true
            Image { source: "bell.svg"; Layout.preferredWidth: 24; Layout.preferredHeight: 24 }
            Text { text: "Notifications"; color: "#EAEAF2"; font.pixelSize: 22; font.bold: true; Layout.fillWidth: true }
            Text { text: "PREMIUM"; color: "#A9B1C6"; font.pixelSize: 10 }
        }
        Rectangle {
            Layout.fillWidth: true; implicitHeight: 60; radius: 12; color: page.quiet ? "#59418C" : "#253047"
            RowLayout {
                anchors.fill: parent; anchors.margins: 12
                Image { source: "moon.svg"; Layout.preferredWidth: 24; Layout.preferredHeight: 24 }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 2
                    Text { text: "Ne pas déranger"; color: "#EAEAF2"; font.bold: true }
                    Text { text: page.quiet ? "Activé" : "Pause 1 heure"; color: "#A9B1C6"; font.pixelSize: 12 }
                }
                QQC.Switch {
                    id: quietSwitch
                    checked: page.quiet
                    onClicked: page.toggleQuiet()
                    implicitWidth: 46; implicitHeight: 28
                    indicator: Rectangle {
                        width: 44; height: 24; radius: 12
                        x: 1; y: (quietSwitch.height - height) / 2
                        color: quietSwitch.checked ? "#8B5CF6" : "#39445D"
                        border.color: quietSwitch.activeFocus ? "#C4B5FD" : "transparent"
                        Rectangle {
                            width: 18; height: 18; radius: 9; y: 3
                            x: quietSwitch.checked ? 23 : 3
                            color: "#EAEAF2"
                            Behavior on x { NumberAnimation { duration: 120 } }
                        }
                    }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Text { text: "Historique · " + page.actualCount; color: "#A9B1C6"; Layout.fillWidth: true }
            QQC.Button { text: "Effacer l’historique"; icon.source: "trash.svg"; enabled: page.history.expiredNotificationsCount > 0; onClicked: page.history.clear(NM.Notifications.ClearExpired) }
        }
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: page.actualCount === 0 ? 145 : Math.min(list.contentHeight, Math.max(100, Screen.desktopAvailableHeight - 330))
            Layout.fillHeight: true
            Column {
                visible: page.actualCount === 0; anchors.centerIn: parent; spacing: 8
                Image { source: "bell.svg"; width: 30; height: 30; anchors.horizontalCenter: parent.horizontalCenter; opacity: 0.65 }
                Text { text: "Tout est à jour"; color: "#EAEAF2"; font.bold: true; anchors.horizontalCenter: parent.horizontalCenter }
                Text { text: "Aucune notification pour le moment"; color: "#A9B1C6"; font.pixelSize: 12; anchors.horizontalCenter: parent.horizontalCenter }
            }
            ListView {
                id: list
                anchors.fill: parent; visible: page.actualCount > 0; clip: true; spacing: 0
                model: page.history
                section.property: "applicationName"
                section.criteria: ViewSection.FullString
                section.delegate: QQC.AbstractButton {
                    id: groupHeader
                    required property string section
                    width: list.width - (list.contentHeight > list.height ? 12 : 0)
                    height: 32
                    onClicked: page.toggleGroup(section)
                    background: Rectangle { radius: 7; color: groupHeader.hovered ? "#253047" : "transparent" }
                    contentItem: RowLayout {
                        spacing: 7
                        Image { source: "bell.svg"; Layout.preferredWidth: 15; Layout.preferredHeight: 15 }
                        Text { text: groupHeader.section || "Système"; color: "#C4B5FD"; font.bold: true; elide: Text.ElideRight; Layout.fillWidth: true }
                        Image { source: "chevron.svg"; rotation: page.isCollapsed(groupHeader.section) ? -90 : 0; Layout.preferredWidth: 18; Layout.preferredHeight: 18; Behavior on rotation { NumberAnimation { duration: 100 } } }
                    }
                }
                QQC.ScrollBar.vertical: QQC.ScrollBar { policy: QQC.ScrollBar.AsNeeded }
                delegate: Item {
                    id: entry
                    readonly property bool hiddenEntry: !!model.isGroup || page.isCollapsed(model.applicationName || "")
                    width: Math.max(1, list.width - (list.contentHeight > list.height ? 12 : 0))
                    height: hiddenEntry ? 0 : details.implicitHeight + 20 + 6
                    visible: !hiddenEntry
                    Rectangle {
                    id: card
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                    height: details.implicitHeight + 20
                    radius: 12; color: "#253047"; border.color: "#39445D"; border.width: 1
                    ColumnLayout {
                        id: details
                        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 10; spacing: 4
                        RowLayout {
                            Layout.fillWidth: true
                            Text { Layout.fillWidth: true; text: model.summary || ""; color: "#EAEAF2"; font.bold: true; wrapMode: Text.Wrap; textFormat: Text.PlainText }
                            Text { text: model.created ? Qt.formatTime(model.created, "HH:mm") : ""; color: "#A9B1C6"; font.pixelSize: 11 }
                            QQC.AbstractButton {
                                id: closeButton
                                Layout.preferredWidth: 26; Layout.preferredHeight: 26
                                enabled: model.closable !== false
                                opacity: enabled ? 1 : 0.4
                                onClicked: page.history.close(page.history.index(index, 0))
                                background: Rectangle { radius: 6; color: closeButton.hovered ? "#59418C" : "transparent" }
                                contentItem: Item { Image { anchors.centerIn: parent; width: 18; height: 18; source: "close.svg" } }
                                QQC.ToolTip.visible: hovered
                                QQC.ToolTip.text: "Fermer"
                                Accessible.name: "Fermer la notification"
                            }
                        }
                        Text { Layout.fillWidth: true; visible: text.length > 0; text: model.body || ""; color: "#A9B1C6"; wrapMode: Text.Wrap; textFormat: Text.StyledText; maximumLineCount: 6; elide: Text.ElideRight }
                        QQC.Button { visible: !!model.hasDefaultAction; text: model.defaultActionLabel || "Ouvrir"; onClicked: page.history.invokeDefaultAction(page.history.index(index, 0)) }
                    }
                    }
                }
            }
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#34405A" }
        Text { text: "CachyOS Premium"; color: "#A9B1C6"; font.pixelSize: 12 }
    }
}
