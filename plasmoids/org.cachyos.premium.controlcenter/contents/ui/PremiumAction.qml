import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
QQC.AbstractButton {
    id: control
    property string symbol: "settings"
    property bool selected: false
    property bool stacked: false
    implicitWidth: 90; implicitHeight: stacked ? 49 : 33
    padding: 4
    background: Rectangle {
        radius: 11
        color: control.selected ? (control.hovered ? "#7449BF" : "#6040A5") : (control.hovered ? "#39435D" : "#99253047")
        border.width: 1
        border.color: control.selected || control.activeFocus ? "#A78BFA" : "#35405B"
        opacity: control.enabled ? 1 : 0.45
        Behavior on color { ColorAnimation { duration: 120 } }
    }
    contentItem: ColumnLayout {
        spacing: 2
        LineIcon { symbol: control.symbol; Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 18; Layout.preferredHeight: 18; visible: control.stacked }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 5
            LineIcon { symbol: control.symbol; Layout.preferredWidth: 16; Layout.preferredHeight: 16; visible: !control.stacked }
            QQC.Label { text: control.text; color: "#EAEAF2"; font.pixelSize: 11; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
        }
    }
    QQC.ToolTip.visible: hovered
    QQC.ToolTip.text: text
}
