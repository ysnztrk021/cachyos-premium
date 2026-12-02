import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.sessions as Sessions

FocusScope {
    id: page
    required property var backend
    required property var applet
    Kicker.RunnerModel {
        id: runner
        appletInterface: page.applet
        mergeResults: true
        favoritesModel: page.backend.favoritesModel
        query: search.text
    }
    Sessions.SessionManagement { id: session }
    property var results: null
    Connections { target: runner; function onCountChanged() { page.results = runner.count > 0 ? runner.modelForRow(0) : null } }
    signal closeRequested()
    function resetSelection() {
        grid.currentIndex = grid.count > 0 ? 0 : -1
        if (grid.count > 0) grid.positionViewAtIndex(0, GridView.Beginning)
    }
    function focusSearch() {
        if (applet.expanded && page.visible) search.forceActiveFocus(Qt.PopupFocusReason)
    }
    function launchAt(row) {
        if (grid.model && row >= 0 && row < grid.count && grid.model.trigger(row, "", null))
            page.closeRequested()
    }
    function handleSearchKey(event) {
        if (search.inputMethodComposing || event.modifiers !== Qt.NoModifier) return
        if (event.key === Qt.Key_Escape) {
            event.accepted = true
            page.closeRequested()
            return
        }
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            event.accepted = true
            if (!event.isAutoRepeat) page.launchAt(grid.currentIndex >= 0 ? grid.currentIndex : 0)
            return
        }
        if (grid.count === 0) return
        const columns = Math.max(1, Math.floor(grid.width / Math.max(1, grid.cellWidth)))
        let row = grid.currentIndex
        switch (event.key) {
        case Qt.Key_Left: row = Math.max(0, row - 1); break
        case Qt.Key_Right: row = Math.min(grid.count - 1, row + 1); break
        case Qt.Key_Up: row = Math.max(0, row - columns); break
        case Qt.Key_Down: row = Math.min(grid.count - 1, row + columns); break
        default: return
        }
        grid.currentIndex = Math.max(0, row)
        grid.positionViewAtIndex(grid.currentIndex, GridView.Contain)
        event.accepted = true
    }
    Connections {
        target: page.applet
        function onExpandedChanged() {
            if (page.applet.expanded) {
                search.clear()
                page.resetSelection()
                Qt.callLater(page.focusSearch)
                focusRetry.restart()
            } else {
                focusRetry.stop()
            }
        }
    }
    Timer { id: focusRetry; interval: 80; repeat: false; onTriggered: page.focusSearch() }
    onVisibleChanged: if (visible && applet.expanded) Qt.callLater(page.focusSearch)
    Layout.minimumWidth: 620
    Layout.minimumHeight: 400
    Layout.preferredWidth: 720
    implicitWidth: 720
    Layout.preferredHeight: 530
    implicitHeight: 530
    property int category: -1
    property bool favorites: true
    property var categoryModel: null
    function updateCategory() { categoryModel = category >= 0 ? backend.modelForRow(category) : null }
    Component.onCompleted: { updateCategory(); Qt.callLater(page.focusSearch) }
    Connections { target: page.backend; function onRefreshed() { page.updateCategory() } }
    // Le fond et les coins sont dessinés par le style Plasma.
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 18; spacing: 12
        RowLayout {
            Layout.fillWidth: true
            Kirigami.Icon { source: Qt.resolvedUrl("premium-logo.svg"); Layout.preferredWidth: 30; Layout.preferredHeight: 30 }
            Text { text: "Applications"; color: "#eaeaf2"; font.pixelSize: 24; font.bold: true; Layout.fillWidth: true }
            Text { text: "CACHYOS / PREMIUM"; color: "#a9b1c6"; font.pixelSize: 11 }
        }
        QQC.TextField {
            id: search
            focus: true
            Keys.priority: Keys.BeforeItem
            Keys.onPressed: event => page.handleSearchKey(event)
            onTextChanged: Qt.callLater(page.resetSelection)
            Layout.fillWidth: true
            placeholderText: "Rechercher dans les applications…"
            color: "#eaeaf2"; placeholderTextColor: "#a9b1c6"
            leftPadding: 42; rightPadding: 42; implicitHeight: 42
            Kirigami.Icon { anchors.left: parent.left; anchors.leftMargin: 13; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: "edit-find" }
            QQC.ToolButton { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; width: 38; height: 38; visible: search.text.length > 0; icon.name: "edit-clear"; onClicked: { search.clear(); page.focusSearch() } }
            background: Rectangle { radius: 10; color: "#25304a"; border.color: search.activeFocus ? "#8b5cf6" : "#38435c" }
        }
        RowLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
            ColumnLayout {
                Layout.minimumWidth: 180; Layout.preferredWidth: 180; Layout.maximumWidth: 180; Layout.fillWidth: false; Layout.fillHeight: true; spacing: 4
                QQC.Button {
                    Layout.fillWidth: true; text: "★  Favoris"; checkable: true; checked: page.favorites
                    onClicked: { search.clear(); page.favorites = true; page.focusSearch() }
                }
                ListView {
                    Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 3
                    model: page.backend
                    delegate: QQC.ItemDelegate {
                        id: cat
                        width: ListView.view.width; height: visible ? 32 : 0
                        visible: text.trim().length > 0
                        text: model.display || ""; highlighted: !page.favorites && page.category === index
                        contentItem: Text { text: cat.text; color: "#eaeaf2"; elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter }
                        background: Rectangle { radius: 7; color: cat.highlighted ? "#66518b" : cat.hovered ? "#303952" : "transparent" }
                        onClicked: { search.clear(); page.favorites = false; page.category = index; page.updateCategory(); page.focusSearch() }
                    }
                }
            }
            Rectangle { Layout.fillHeight: true; width: 1; color: "#34405a" }
            GridView {
                id: grid
                Layout.minimumWidth: 300; Layout.preferredWidth: 480; Layout.fillWidth: true; Layout.fillHeight: true; clip: true
                cellWidth: Math.floor(width / Math.max(3, Math.floor(width / 110)))
                cellHeight: 76
                keyNavigationEnabled: false
                onModelChanged: Qt.callLater(page.resetSelection)
                onCountChanged: {
                    if (count === 0) currentIndex = -1
                    else if (currentIndex < 0 || currentIndex >= count) currentIndex = 0
                }
                model: search.text.length ? page.results : (page.favorites ? page.backend.favoritesModel : page.categoryModel)
                delegate: AppDelegate {
                    width: grid.cellWidth; height: grid.cellHeight
                    appLabel: model.display || ""
                    appIcon: model.decoration
                    keyboardSelected: index === grid.currentIndex && search.activeFocus
                    onLaunch: { grid.currentIndex = index; page.launchAt(index) }
                    onFavorite: { if (model.favoriteId) { if (page.backend.favoritesModel.isFavorite(model.favoriteId)) page.backend.favoritesModel.removeFavorite(model.favoriteId); else page.backend.favoritesModel.addFavorite(model.favoriteId) } }
                }
                QQC.ScrollBar.vertical: QQC.ScrollBar {}
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#34405a" }
        RowLayout {
            Layout.fillWidth: true
            Text { text: "CachyOS Premium"; color: "#a9b1c6"; Layout.fillWidth: true }
            QQC.ToolButton { icon.name: "system-lock-screen"; text: "Verrouiller"; display: QQC.AbstractButton.IconOnly; enabled: session.canLock; QQC.ToolTip.visible: hovered; QQC.ToolTip.text: text; onClicked: { page.closeRequested(); session.lock() } }
            QQC.ToolButton { icon.name: "system-suspend"; text: "Veille"; display: QQC.AbstractButton.IconOnly; enabled: session.canSuspend; QQC.ToolTip.visible: hovered; QQC.ToolTip.text: text; onClicked: { page.closeRequested(); session.suspend() } }
            QQC.ToolButton { icon.name: "system-shutdown"; text: "Options de session"; display: QQC.AbstractButton.IconOnly; QQC.ToolTip.visible: hovered; QQC.ToolTip.text: text; onClicked: { page.closeRequested(); session.requestLogoutPrompt() } }
        }
    }
}
