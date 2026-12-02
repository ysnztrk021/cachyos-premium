import QtQuick
import org.kde.bluezqt as BluezQt
Item {
    readonly property bool available: BluezQt.Manager.operational && BluezQt.Manager.adapters.length > 0
    readonly property bool selected: available && !BluezQt.Manager.bluetoothBlocked && BluezQt.Manager.adapters.some(function(a) { return a.powered })
    readonly property string connectedNames: {
        const names = []
        for (const adapter of BluezQt.Manager.adapters) {
            if (!adapter.devices) continue
            for (const device of adapter.devices) {
                if (device.connected) names.push(device.name || "Appareil")
            }
        }
        return names.join(", ")
    }
    readonly property var devices: BluezQt.Manager.devices
    function toggle() {
        if (!available) return
        const turnOn = !selected
        BluezQt.Manager.bluetoothBlocked = !turnOn
        if (turnOn) {
            for (const adapter of BluezQt.Manager.adapters) adapter.powered = true
        }
    }
}
