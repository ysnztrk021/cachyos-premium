import QtQuick
import QtQuick.Controls as QQC
QQC.Slider {
    id: control
    implicitHeight: 22
    leftPadding: 4; rightPadding: 4
    background: Rectangle {
        x: control.leftPadding; y: control.topPadding + (control.availableHeight-height)/2
        width: control.availableWidth; height: 8; radius: 4; color: "#45516A"
        Rectangle { width: parent.width * control.visualPosition; height: parent.height; radius: 4; color: "#8B5CF6" }
    }
    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth-width)
        y: control.topPadding + (control.availableHeight-height)/2
        implicitWidth: 16; implicitHeight: 16; radius: 8
        color: control.pressed ? "#FFFFFF" : "#C4B5FD"
        border.color: "#8B5CF6"; border.width: 1
    }
}
