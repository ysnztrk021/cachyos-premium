import QtQuick
Image {
    property string symbol: "settings"
    source: Qt.resolvedUrl("icons/" + symbol + ".svg")
    sourceSize.width: 48; sourceSize.height: 48
    fillMode: Image.PreserveAspectFit
    smooth: true
    width: 24; height: 24
}
