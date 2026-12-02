import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
QQC.AbstractButton {
    id: control
    property string symbol: ""
    property string accessibleName: ""
    Accessible.name: accessibleName
    Layout.preferredWidth: 30
    Layout.preferredHeight: 30
    hoverEnabled: true
    background: Rectangle { radius: 7; color: control.hovered ? "#514078" : "#253047" }
    contentItem: Item {
        Canvas {
            anchors.centerIn: parent; width: 16; height: 16
            onPaint: {
                let c = getContext("2d"); c.clearRect(0,0,width,height); c.strokeStyle = "#EAEAF2"; c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"; c.beginPath();
                let left = control.symbol === "‹"; c.moveTo(left ? 10 : 6, 3); c.lineTo(left ? 5 : 11, 8); c.lineTo(left ? 10 : 6, 13); c.stroke();
            }
        }
    }
}
