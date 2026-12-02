import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import "Holidays.js" as Holidays

Item {
    id: view
    required property date now
    property bool opened: false
    property date selected: new Date()
    property int month: now.getMonth()
    property int year: now.getFullYear()
    property int offset: (new Date(year, month, 1).getDay() + 6) % 7
    property int days: new Date(year, month + 1, 0).getDate()
    property int weeks: Math.ceil((offset + days) / 7)
    readonly property var french: Qt.locale("fr_BE")
    readonly property string monthTitle: {
        let name = french.monthName(month); return name.charAt(0).toUpperCase() + name.slice(1) + " " + year
    }
    readonly property string selectedHoliday: Holidays.name(selected)
    implicitWidth: 350
    implicitHeight: body.implicitHeight + 24
    Layout.minimumWidth: 320
    Layout.preferredWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredHeight: implicitHeight
    Layout.maximumHeight: implicitHeight
    onOpenedChanged: if (opened) resetToday()
    function resetToday() { selected = new Date(now.getTime()); month = now.getMonth(); year = now.getFullYear() }
    function moveMonth(delta) { let d = new Date(year, month + delta, 1); year = d.getFullYear(); month = d.getMonth(); selected = d }
    function sameDate(a,b) { return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate() }
    ColumnLayout {
        id: body
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        anchors.margins: 12
        spacing: 10
        Text { Layout.alignment: Qt.AlignHCenter; text: Qt.formatTime(view.now,"HH:mm:ss"); color: "#EAEAF2"; font.pixelSize: 36; font.weight: Font.DemiBold }
        Text { Layout.alignment: Qt.AlignHCenter; text: view.french.toString(view.now,"dddd d MMMM yyyy"); color: "#C4B5FD"; font.pixelSize: 14 }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#35405C" }
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: view.monthTitle; color: "#EAEAF2"; font.pixelSize: 17; font.weight: Font.DemiBold }
            NavButton { symbol: "‹"; accessibleName: "Mois précédent"; onClicked: view.moveMonth(-1) }
            NavButton { symbol: "›"; accessibleName: "Mois suivant"; onClicked: view.moveMonth(1) }
        }
        GridLayout {
            Layout.fillWidth: true; columns: 7; columnSpacing: 4; rowSpacing: 4
            Repeater {
                model: ["Lun","Mar","Mer","Jeu","Ven","Sam","Dim"]
                delegate: Text { required property string modelData; Layout.fillWidth: true; Layout.preferredWidth: 1; horizontalAlignment: Text.AlignHCenter; text: modelData; color: modelData === "Sam" || modelData === "Dim" ? "#C4B5FD" : "#A9B1C6"; font.pixelSize: 11 }
            }
            Repeater {
                model: view.weeks * 7
                delegate: QQC.AbstractButton {
                    id: cell
                    required property int index
                    readonly property date dayDate: new Date(view.year, view.month, index-view.offset+1)
                    readonly property bool inMonth: dayDate.getMonth() === view.month
                    readonly property bool chosen: view.sameDate(dayDate,view.selected)
                    readonly property bool today: view.sameDate(dayDate,view.now)
                    readonly property bool holiday: inMonth && Holidays.name(dayDate) !== ""
                    readonly property bool weekend: index % 7 >= 5
                    Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: 32
                    enabled: inMonth
                    text: String(dayDate.getDate())
                    hoverEnabled: true
                    onClicked: view.selected = dayDate
                    background: Rectangle { radius: 8; color: cell.today ? "#7950CF" : cell.hovered ? "#303952" : "transparent"; border.width: cell.chosen && !cell.today ? 1 : 0; border.color: "#C4B5FD" }
                    Rectangle { visible: cell.holiday; width: 4; height: 4; radius: 2; color: "#4CC9F0"; anchors.bottom: parent.bottom; anchors.bottomMargin: 2; anchors.horizontalCenter: parent.horizontalCenter; z: 2 }
                    contentItem: Text { text: cell.text; color: !cell.inMonth ? "#626D85" : cell.today ? "white" : cell.weekend || cell.holiday ? "#C4B5FD" : "#EAEAF2"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; font.pixelSize: 14 }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: view.french.toString(view.selected,"d MMMM yyyy"); color: "#A9B1C6"; font.pixelSize: 12 }
            QQC.Button { text: "Aujourd’hui"; onClicked: view.resetToday() }
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#35405C" }
        Text { Layout.fillWidth: true; text: "Jour férié · Belgique"; color: "#A9B1C6"; font.pixelSize: 11 }
        Text { Layout.fillWidth: true; text: view.selectedHoliday || "Aucun jour férié légal à cette date"; wrapMode: Text.WordWrap; color: view.selectedHoliday ? "#4CC9F0" : "#A9B1C6"; font.pixelSize: 13 }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#35405C" }
        Text { Layout.fillWidth: true; text: "Heure locale · UTC" + (view.now.getTimezoneOffset() <= 0 ? "+" : "−") + String(Math.floor(Math.abs(view.now.getTimezoneOffset())/60)).padStart(2,"0") + ":" + String(Math.abs(view.now.getTimezoneOffset())%60).padStart(2,"0"); color: "#A9B1C6"; font.pixelSize: 12 }
    }
}
