pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.taskmanager as TM

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.icon: "preferences-system-windows"
    // Only the bottom panel hosting this instance is affected.
    property var hostContainment: Plasmoid.containment
    property var hostApplet: {
        if (Plasmoid.location !== PlasmaCore.Types.BottomEdge || !hostContainment)
            return null
        return hostContainment.Plasmoid
    }
    property bool customBackground: hostApplet !== null && hostApplet !== undefined
    Binding {
        target: root.hostApplet || null
        property: "backgroundHints"
        value: PlasmaCore.Types.NoBackground
        when: root.customBackground
        restoreMode: Binding.RestoreBindingOrValue
    }
    TM.TasksModel {
        id: tasks
        groupMode: TM.TasksModel.GroupApplications
        groupInline: false
        groupingWindowTasksThreshold: -1
        hideActivatedLaunchers: true
        launchInPlace: true
        separateLaunchers: false
        sortMode: TM.TasksModel.SortManual
        launcherList: Plasmoid.configuration.launchers
        onLauncherListChanged: {
            if (JSON.stringify(Plasmoid.configuration.launchers) !== JSON.stringify(launcherList))
                Plasmoid.configuration.launchers = launcherList
        }
    }
    fullRepresentation: Item {
        id: dock
        property int hovered: -1
        property int dragFrom: -1
        property int dragTo: -1
        readonly property real baseSize: Math.max(16, Math.min(58, (height - 10) / 1.20, (Screen.width - 80) / Math.max(1, tasks.count) / 1.19))
        readonly property real slot: Math.max(24, Math.ceil(baseSize * 1.16) + 2)
        readonly property real desiredWidth: Math.max(48, tasks.count * slot + 8)
        readonly property real targetWidth: Math.min(desiredWidth, Math.max(100, Screen.width - 80))
        implicitWidth: targetWidth
        implicitHeight: 76
        Layout.minimumWidth: targetWidth
        Layout.preferredWidth: targetWidth
        Layout.maximumWidth: targetWidth
        Layout.preferredHeight: 76
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: Math.min(20, height / 2)
            color: "#C212192B"
            border.color: "#66C4B5FD"
            border.width: 1
            visible: root.customBackground
        }
        ListView {
            id: strip
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            orientation: ListView.Horizontal
            model: tasks
            interactive: false
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            delegate: Item {
                id: tile
                required property int index
                required property var model
                width: dock.slot
                height: strip.height
                readonly property bool launcher: !!model.IsLauncher
                readonly property bool windowTask: !!model.IsWindow
                readonly property bool grouped: !!model.IsGroupParent
                readonly property bool active: !!model.IsActive
                readonly property bool starting: !!model.IsStartup
                readonly property url launchUrl: model.LauncherUrlWithoutIcon || model.LauncherUrl || ""
                readonly property string label: model.AppName || model.display || "Application"
                readonly property int distance: dock.hovered < 0 ? 99 : Math.abs(index - dock.hovered)
                function taskIndex() { return tasks.makeModelIndex(index) }
                function activate() {
                    if (grouped) { windows.popup(); return }
                    if (windowTask && active && model.IsMinimizable)
                        tasks.requestToggleMinimized(taskIndex())
                    else tasks.requestActivate(taskIndex())
                }
                Kirigami.Icon {
                    id: glyph
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: indicator.top
                    anchors.bottomMargin: 2
                    width: dock.baseSize; height: width
                    source: tile.model.decoration || "application-x-executable"
                    transformOrigin: Item.Bottom
                    SequentialAnimation on rotation {
                        running: tile.starting
                        loops: Animation.Infinite
                        NumberAnimation { to: -5; duration: 180; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 5; duration: 360; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 0; duration: 180; easing.type: Easing.InOutSine }
                        onStopped: glyph.rotation = 0
                    }
                    scale: dock.dragFrom >= 0 ? 1 : tile.distance === 0 ? 1.20 : tile.distance === 1 ? 1.08 : tile.distance === 2 ? 1.02 : 1
                    Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                }
                Rectangle {
                    id: indicator
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 4
                    width: tile.active ? 9 : 4
                    height: 4; radius: 2
                    color: tile.active ? "#8B5CF6" : "#C4B5FD"
                    opacity: tile.launcher ? 0 : (tile.model.IsMinimized ? 0.45 : 1)
                    Behavior on width { NumberAnimation { duration: 150 } }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 3
                    radius: 10
                    color: "transparent"
                    border.color: "#8B5CF6"
                    border.width: dock.dragFrom >= 0 && dock.dragTo === tile.index ? 1 : 0
                    visible: border.width > 0
                }
                PlasmaCore.ToolTipArea {
                    id: previewTip
                    anchors.fill: parent
                    mainText: tile.label
                    subText: tile.grouped ? "Plusieurs fenêtres" : tile.windowTask ? String(tile.model.display || "") : ""
                    interactive: tile.windowTask || tile.grouped
                    location: Plasmoid.location
                    active: dock.dragFrom < 0 && !actions.visible && !windows.visible
                    property bool showing: false
                    onAboutToShow: showing = true
                    onToolTipVisibleChanged: visible => showing = visible
                    mainItem: (tile.windowTask || tile.grouped) ? previewContent : null
                }
                Item {
                    id: previewContent
                    visible: previewTip.showing
                    width: 246
                    height: previewLoader.item ? previewLoader.item.implicitHeight : 48
                    Loader {
                        id: previewLoader
                        anchors.fill: parent
                        active: previewTip.showing && (tile.windowTask || tile.grouped)
                        sourceComponent: Component {
                            WindowPreviews {
                                taskModel: tasks
                                taskRow: tile.index
                                grouped: tile.grouped
                                windowCount: tile.grouped ? Number(tile.model.ChildCount || 0) : 1
                                appLabel: tile.label
                            }
                        }
                    }
                }
                MouseArea {
                    id: pointer
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onEntered: dock.hovered = tile.index
                    onExited: { if (dock.hovered === tile.index) dock.hovered = -1 }
                    property real startX: 0
                    property bool moved: false
                    onPressed: mouse => {
                        startX = mouse.x; moved = false
                    }
                    onPositionChanged: mouse => {
                        if (!(pressedButtons & Qt.LeftButton)) return
                        if (!moved && Math.abs(mouse.x - startX) < 8) return
                        moved = true
                        dock.dragFrom = tile.index
                        const pos = mapToItem(strip.contentItem, mouse.x, mouse.y)
                        dock.dragTo = Math.max(0, Math.min(tasks.count - 1, Math.floor(pos.x / dock.slot)))
                    }
                    onReleased: mouse => {
                        if (moved && mouse.button === Qt.LeftButton) {
                            const from = dock.dragFrom, to = dock.dragTo
                            dock.dragFrom = -1; dock.dragTo = -1
                            if (from >= 0 && to >= 0 && from !== to) {
                                Qt.callLater(function() { tasks.move(from, to); tasks.syncLaunchers() })
                            }
                        }
                    }
                    onCanceled: { dock.dragFrom = -1; dock.dragTo = -1; moved = false }
                    onClicked: mouse => {
                        if (moved) { moved = false; return }
                        if (mouse.button === Qt.RightButton) actions.popup()
                        else if (mouse.button === Qt.MiddleButton) tasks.requestNewInstance(tile.taskIndex())
                        else tile.activate()
                    }
                }
                QQC2.Menu {
                    id: windows
                    title: tile.label
                    Instantiator {
                        model: windows.visible && tile.grouped ? tasks.rowCount(tile.taskIndex()) : 0
                        delegate: QQC2.MenuItem {
                            required property int index
                            text: String(tasks.data(tasks.makeModelIndex(tile.index, index), 0) || "Fenêtre " + (index + 1))
                            onTriggered: tasks.requestActivate(tasks.makeModelIndex(tile.index, index))
                        }
                        onObjectAdded: (index, object) => windows.insertItem(index, object)
                        onObjectRemoved: (index, object) => windows.removeItem(object)
                    }
                }
                QQC2.Menu {
                    id: actions
                    QQC2.MenuItem { text: tile.grouped ? "Choisir une fenêtre" : tile.launcher ? "Lancer" : "Activer / réduire"; onTriggered: tile.activate() }
                    QQC2.MenuItem { text: "Nouvelle fenêtre"; onTriggered: tasks.requestNewInstance(tile.taskIndex()) }
                    QQC2.MenuItem {
                        text: tile.launchUrl.toString() !== "" && tasks.launcherPosition(tile.launchUrl) >= 0 ? "Désépingler" : "Épingler au dock"
                        enabled: tile.launchUrl.toString() !== ""
                        onTriggered: {
                            if (tasks.launcherPosition(tile.launchUrl) >= 0) tasks.requestRemoveLauncher(tile.launchUrl)
                            else tasks.requestAddLauncher(tile.launchUrl)
                        }
                    }
                    QQC2.MenuItem { text: "Déplacer à gauche"; enabled: tile.index > 0; onTriggered: { tasks.move(tile.index, tile.index - 1); tasks.syncLaunchers() } }
                    QQC2.MenuItem { text: "Déplacer à droite"; enabled: tile.index < tasks.count - 1; onTriggered: { tasks.move(tile.index, tile.index + 1); tasks.syncLaunchers() } }
                    QQC2.MenuItem { text: tile.launchUrl.toString() || String(tile.model.AppId || "Identifiant inconnu"); enabled: false }
                    QQC2.MenuItem { text: "Fermer la fenêtre"; enabled: tile.windowTask && !tile.grouped && !!tile.model.IsClosable; onTriggered: tasks.requestClose(tile.taskIndex()) }
                }
            }
        }
    }
}
