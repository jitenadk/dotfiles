pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property int users: 0   // only polls while something shows it
    property real cpu: 0
    property real ram: 0
    property real disk: 0
    property real temp: 0   // CPU, °C
    property string uptime: ""
    property var last: [0, 0]
    Timer {
        interval: 3000; repeat: true; triggeredOnStart: true; running: root.users > 0
        onTriggered: { stat.reload(); mem.reload(); up.reload(); if (heat.path) heat.reload(); df.running = true; }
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
    FileView {
        id: up
        path: "/proc/uptime"
        onLoaded: {
            const m = Math.floor(Number(text().split(" ")[0]) / 60);
            root.uptime = (m >= 1440 ? Math.floor(m / 1440) + "d " : "") + Math.floor(m / 60) % 24 + "h " + m % 60 + "m";
        }
    }
    FileView { id: heat; onLoaded: root.temp = Number(text()) / 1000 }
    Process {
        running: true   // find the CPU sensor once: AMD k10temp or Intel coretemp
        command: ["sh", "-c", "for d in /sys/class/hwmon/*; do case $(cat $d/name) in k10temp|coretemp) echo $d/temp1_input; exit;; esac; done"]
        stdout: StdioCollector { onStreamFinished: heat.path = text.trim() }
    }
    Process {
        id: df
        command: ["df", "--output=pcent", "/"]
        stdout: StdioCollector { onStreamFinished: root.disk = parseInt(text.split("\n")[1]) / 100 || 0 }
    }
}
