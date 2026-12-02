import QtQuick
import QtQuick.Window
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as NM
import org.kde.plasma.private.volume as Audio
import org.kde.plasma.private.brightnesscontrolplugin as Brightness
import org.kde.notificationmanager as Notifications
import org.kde.plasma.private.sessions as Sessions
Item {
    id: page
    property string section: "home"
    readonly property real heightLimit: Math.max(200, Screen.height - 100)
    implicitWidth: 440
    implicitHeight: section === "home" ? content.implicitHeight + 24 : Math.min(heightLimit, content.implicitHeight + 24)
    Layout.minimumWidth: 440; Layout.preferredWidth: 440; Layout.maximumWidth: 440
    Layout.minimumHeight: implicitHeight; Layout.preferredHeight: implicitHeight; Layout.maximumHeight: implicitHeight
    onVisibleChanged: if (!visible) section = "home"
    onSectionChanged: viewport.contentY = 0
    signal closeRequested()
    readonly property var sink: Audio.Server.defaultSink
    property double now: Date.now()
    readonly property bool manualDnd: new Date(notificationSettings.notificationsInhibitedUntil).getTime() > now
    NM.EnabledConnections { id: network }
    NM.Handler { id: networkHandler }
    NM.WirelessStatus { id: wirelessStatus }
    Audio.SinkModel { id: sinks }
    Brightness.ScreenBrightnessControl { id: screen }
    Notifications.Settings { id: notificationSettings }
    Sessions.SessionManagement { id: session }
    Timer { interval: 1000; repeat: true; running: page.visible; onTriggered: page.now = Date.now() }
    Loader { id: bluetooth; source: "BluetoothControl.qml"; visible: false; active: true }
    Flickable {
        id: viewport
        anchors.fill: parent; anchors.margins: 12
        contentWidth: width; contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: page.section !== "home" && contentHeight > height
        QQC.ScrollBar.vertical: QQC.ScrollBar { policy: page.section === "home" ? QQC.ScrollBar.AlwaysOff : QQC.ScrollBar.AsNeeded }
    ColumnLayout {
        id: content
        width: viewport.width; spacing: 8
        RowLayout {
            Layout.fillWidth: true
            Kirigami.Icon { source: Qt.resolvedUrl("control.svg"); Layout.preferredWidth: 24; Layout.preferredHeight: 24 }
            QQC.Label { text: "Centre de contrôle"; font.pixelSize: 22; font.bold: true; color: "#EAEAF2"; Layout.fillWidth: true }
            QQC.Label { text: "PREMIUM"; font.pixelSize: 10; color: "#A9B1C6" }
        }
        ColumnLayout {
            visible: page.section === "home"
            Layout.fillWidth: true; spacing: 8
        GridLayout {
            Layout.fillWidth: true; columns: 2; columnSpacing: 7; rowSpacing: 6
            QuickToggle { Layout.fillWidth: true; text: "Wi-Fi"; symbol: "network-wireless"; selected: network.wirelessEnabled; enabled: network.wirelessHwEnabled; subtitle: !enabled ? "Indisponible" : selected ? (wirelessStatus.wifiSSID || "Activé") : "Désactivé"; onClicked: { page.section = "wifi"; viewport.contentY = 0 } }
            QuickToggle { Layout.fillWidth: true; text: "Silence"; symbol: "notifications-disabled"; selected: page.manualDnd; subtitle: selected ? "Ne pas déranger" : "Pause 1 heure"; onClicked: { notificationSettings.notificationsInhibitedUntil = selected ? new Date(0) : new Date(Date.now() + 3600000); notificationSettings.save(); page.now = Date.now() } }
            QuickToggle { Layout.fillWidth: true; text: "Audio"; symbol: selected ? "audio-volume-muted" : "audio-volume-high"; selected: page.sink ? page.sink.muted : false; enabled: !!page.sink; subtitle: !enabled ? "Indisponible" : selected ? "Muet" : (page.sink.description || "Son actif"); onClicked: { page.section = "audio"; viewport.contentY = 0 } }
            QuickToggle { Layout.fillWidth: true; text: "Bluetooth"; symbol: "preferences-system-bluetooth"; enabled: bluetooth.status === Loader.Ready && bluetooth.item.available; selected: bluetooth.status === Loader.Ready && bluetooth.item.selected; subtitle: !enabled ? "Indisponible" : selected ? (bluetooth.item.connectedNames || "Activé") : "Désactivé"; onClicked: { page.section = "bluetooth"; viewport.contentY = 0 } }
            QuickToggle { Layout.fillWidth: true; text: "Mode avion"; symbol: "network-flightmode-on"; selected: NM.Configuration.airplaneModeEnabled; subtitle: selected ? "Activé" : "Désactivé"; onClicked: networkHandler.enableAirplaneMode(!selected) }
            QuickToggle { Layout.fillWidth: true; text: "Verrouiller"; symbol: "system-lock-screen"; subtitle: "Session"; enabled: session.canLock; onClicked: { page.closeRequested(); session.lock() } }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 59; radius: 12; color: "#99253047"
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 8; spacing: 2
                RowLayout {
                    QQC.Label { text: "Volume"; color: "#EAEAF2"; font.bold: true; Layout.fillWidth: true }
                    QQC.Label { text: page.sink ? Math.round(page.sink.volume / 65536 * 100) + " %" : "—"; color: "#C4B5FD" }
                }
                PremiumSlider { id: volume; Layout.fillWidth: true; from: 0; to: 100; stepSize: 1; enabled: !!page.sink && page.sink.volumeWritable; value: page.sink ? Math.min(100, page.sink.volume / 65536 * 100) : 0; onMoved: { if (page.sink) page.sink.volume = Math.round(value * 65536 / 100) } }
            }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: brightnessColumn.implicitHeight + 16; radius: 12; color: "#99253047"
            ColumnLayout {
                    id: brightnessColumn
                    anchors.fill: parent; anchors.margins: 8; spacing: 2
                    QQC.Label { text: "Luminosité"; font.bold: true; color: "#EAEAF2" }
                    Repeater {
                        id: displayRepeater
                        model: screen.displays
                        delegate: ColumnLayout {
                            id: displayRow
                            Layout.fillWidth: true
                            property var displayKey: model.displayName
                            property real currentLevel: Number(model.brightness !== undefined ? model.brightness : model.value)
                            property real maximumLevel: Number(model.maxBrightness)
                            property bool usable: typeof displayKey === "string" && isFinite(currentLevel) && isFinite(maximumLevel) && maximumLevel > 0
                            visible: usable
                            RowLayout {
                                Layout.fillWidth: true
                                QQC.Label { Layout.fillWidth: true; text: model.label || displayRow.displayKey || "Écran"; elide: Text.ElideRight; color: "#BEC5D8"; font.pixelSize: 11 }
                                QQC.Label { text: displayRow.usable ? Math.round(displayRow.currentLevel / displayRow.maximumLevel * 100) + " %" : "—"; color: "#C4B5FD" }
                            }
                            PremiumSlider { Layout.fillWidth: true; enabled: displayRow.usable; from: 1; to: 100; stepSize: 1; value: displayRow.usable ? Math.max(1, displayRow.currentLevel / displayRow.maximumLevel * 100) : 1; onMoved: if (displayRow.usable) screen.setBrightness(displayRow.displayKey, Math.max(1, Math.round(value * displayRow.maximumLevel / 100))) }
                        }
                    }
                    RowLayout {
                        visible: displayRepeater.count === 0
                        Layout.fillWidth: true
                        QQC.Label { Layout.fillWidth: true; text: screen.isBrightnessAvailable ? "Réglage par pas" : "Aucun écran réglable"; color: "#A9B1C6"; font.pixelSize: 11 }
                        QQC.Button { text: "−"; enabled: screen.isBrightnessAvailable; onClicked: screen.adjustBrightnessStep(Brightness.ScreenBrightnessControl.StepAction.Decrease) }
                        QQC.Button { text: "+"; enabled: screen.isBrightnessAvailable; onClicked: screen.adjustBrightnessStep(Brightness.ScreenBrightnessControl.StepAction.Increase) }
                    }
                }
        }
        Loader { id: energy; Layout.fillWidth: true; source: "EnergyInfo.qml"; visible: status === Loader.Ready; active: true }
        SystemShortcuts { Layout.fillWidth: true; onCloseRequested: page.closeRequested() }
        }
        Loader {
            Layout.fillWidth: true
            active: page.section === "wifi"
            visible: active
            sourceComponent: Component {
                WifiPage { radio: network; handler: networkHandler; onBack: { page.section = "home"; viewport.contentY = 0 } }
            }
        }
        Loader {
            Layout.fillWidth: true
            active: page.section === "bluetooth"
            visible: active
            sourceComponent: Component {
                BluetoothPage { controller: bluetooth.item; onBack: { page.section = "home"; viewport.contentY = 0 } }
            }
        }
        Loader {
            Layout.fillWidth: true
            active: page.section === "audio"
            visible: active
            sourceComponent: Component {
                AudioPage { onBack: { page.section = "home"; viewport.contentY = 0 } }
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#34405A" }
        RowLayout {
            Layout.fillWidth: true
            QQC.Label { text: "CachyOS Premium"; color: "#A9B1C6"; Layout.fillWidth: true }
            QQC.ToolButton { text: "Veille"; icon.name: "system-suspend"; display: QQC.AbstractButton.IconOnly; enabled: session.canSuspend; QQC.ToolTip.visible: hovered; QQC.ToolTip.text: text; onClicked: { page.closeRequested(); session.suspend() } }
            QQC.ToolButton { text: "Options de session"; icon.name: "system-shutdown"; display: QQC.AbstractButton.IconOnly; QQC.ToolTip.visible: hovered; QQC.ToolTip.text: text; onClicked: { page.closeRequested(); session.requestLogoutPrompt() } }
        }
    }
}
}
