pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.taskmanager as TM
import org.kde.pipewire as PW
import org.kde.kirigami as Kirigami

Item {
    id: view
    required property var taskModel
    required property int taskRow
    required property bool grouped
    required property int windowCount
    required property string appLabel
    implicitWidth: 246
    implicitHeight: body.implicitHeight + 16
    ColumnLayout {
        id: body
        anchors.fill: parent
        anchors.margins: 8
        spacing: 6
        Text {
            Layout.fillWidth: true
            text: view.appLabel
            color: "#EAEAF2"
            font.bold: true
            elide: Text.ElideRight
        }
        Repeater {
            model: Math.min(3, Math.max(0, view.windowCount))
            delegate: Rectangle {
                id: card
                required property int index
                readonly property var taskIndex: view.grouped ? view.taskModel.makeModelIndex(view.taskRow, index) : view.taskModel.makeModelIndex(view.taskRow)
                readonly property var ids: view.taskModel.data(taskIndex, TM.AbstractTasksModel.WinIdList)
                readonly property string uuid: ids && ids.length ? String(ids[0]) : ""
                readonly property bool mapped: !!view.taskModel.data(taskIndex, TM.AbstractTasksModel.IsMapped)
                readonly property bool excluded: !!view.taskModel.data(taskIndex, TM.AbstractTasksModel.IsExcludedFromCapture)
                Layout.fillWidth: true
                implicitHeight: 140
                radius: 10
                color: "#253047"
                border.color: pointer.containsMouse ? "#8B5CF6" : "#40506B"
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 4
                    Text {
                        Layout.fillWidth: true
                        text: String(view.taskModel.data(card.taskIndex, 0) || view.appLabel)
                        color: "#EAEAF2"
                        elide: Text.ElideRight
                        font.pixelSize: 12
                    }
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        Column {
                            anchors.centerIn: parent
                            spacing: 4
                            visible: !capture.item || !capture.item.ready
                            Kirigami.Icon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 30; height: 30
                                source: view.taskModel.data(card.taskIndex, 1) || "application-x-executable"
                            }
                            Text { text: "Aperçu indisponible"; color: "#A9B1C6"; font.pixelSize: 11 }
                        }
                        Loader {
                            id: capture
                            anchors.fill: parent
                            active: card.mapped && !card.excluded && card.uuid.length > 0
                            sourceComponent: Component {
                                PW.PipeWireSourceItem {
                                    id: stream
                                    visible: ready
                                    nodeId: request.nodeId
                                    objectSerial: request.objectSerial
                                    TM.ScreencastingRequest { id: request; uuid: card.uuid }
                                }
                            }
                        }
                    }
                }
                MouseArea {
                    id: pointer
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: view.taskModel.requestActivate(card.taskIndex)
                }
            }
        }
        Text {
            Layout.fillWidth: true
            visible: view.windowCount > 3
            text: "Autres fenêtres : clique sur l’application dans le dock."
            color: "#A9B1C6"
            wrapMode: Text.WordWrap
            font.pixelSize: 11
        }
    }
}
