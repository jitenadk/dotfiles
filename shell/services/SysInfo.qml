pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property int users: 0   // only polls while a widget is using it
    property real cpu: 0
    property real ram: 0
    property var last: [0, 0]
    Timer {
        interval: 3000; repeat: true; triggeredOnStart: true; running: root.users > 0
        onTriggered: { stat.reload(); mem.reload(); }
    }
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = v.reduce((a, b) => a + b, 0), idle = v[3] + v[4];
            const dt = total - root.last[0];
            if (root.last[0] && dt > 0) root.cpu = 1 - (idle - root.last[1]) / dt;
            root.last = [total, idle];
        }
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: {
            const get = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))[1]);
            root.ram = 1 - get("MemAvailable") / get("MemTotal");
        }
    }
}
