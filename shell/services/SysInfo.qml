pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// CPU, memory, disk, temperature, network speed, uptime and the busiest programs.
// Reads /proc only while something on screen shows it (users > 0).
Singleton {
    id: root
    property int users: 0   // only polls while something shows it
    property real cpu: 0
    property real ram: 0
    property real disk: 0
    property real temp: 0   // CPU, °C
    property string uptime: ""
    property var last: [0, 0]
    // The last two minutes, for the little graphs
    property var cpuHistory: []
    property var ramHistory: []
    function remember(list, v) { return [...list, v].slice(-40); }
    // Network: bytes per second, all interfaces but loopback
    property real down: 0
    property real up: 0
    property var lastNet: null
    function speed(bytes: real): string {
        return bytes >= 1048576 ? (bytes / 1048576).toFixed(1) + " MB/s" : bytes >= 1024 ? Math.round(bytes / 1024) + " KB/s" : Math.round(bytes) + " B/s";
    }
    // Busiest programs, only while something shows them
    property int topUsers: 0
    property var top: []        // [{ name, cpu, mem }]
    property string kernel: ""
    property string host: ""
    Timer {
        interval: 3000; repeat: true; triggeredOnStart: true; running: root.users > 0 && !Config.gaming
        onTriggered: {
            stat.reload(); mem.reload(); up.reload(); net.reload(); if (heat.path) heat.reload(); df.running = true;
            if (root.topUsers > 0) ps.running = true;
        }
    }
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = v.reduce((a, b) => a + b, 0), idle = v[3] + v[4];
            const dt = total - root.last[0];
            if (root.last[0] && dt > 0) { root.cpu = 1 - (idle - root.last[1]) / dt; root.cpuHistory = root.remember(root.cpuHistory, root.cpu); }
            root.last = [total, idle];
        }
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: {
            const get = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))[1]);
            root.ram = 1 - get("MemAvailable") / get("MemTotal");
            root.ramHistory = root.remember(root.ramHistory, root.ram);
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
    FileView {
        id: net
        path: "/proc/net/dev"
        onLoaded: {
            let rx = 0, tx = 0;
            for (const line of text().split("\n").slice(2)) {
                const [name, rest] = line.split(":");
                if (!rest || name.trim() === "lo") continue;
                const v = rest.trim().split(/\s+/).map(Number);
                rx += v[0]; tx += v[8];
            }
            const now = Date.now();
            if (root.lastNet) {
                const dt = (now - root.lastNet.t) / 1000;
                if (dt > 0) { root.down = Math.max(0, (rx - root.lastNet.rx) / dt); root.up = Math.max(0, (tx - root.lastNet.tx) / dt); }
            }
            root.lastNet = { t: now, rx, tx };
        }
    }
    Process {
        id: ps
        command: ["ps", "-eo", "comm=,pcpu=,pmem=", "--sort=-pcpu"]
        stdout: StdioCollector {
            onStreamFinished: root.top = text.trim().split("\n").slice(0, 6).map(l => {
                const p = l.trim().split(/\s+/);
                return { name: p.slice(0, -2).join(" "), cpu: Number(p[p.length - 2]), mem: Number(p[p.length - 1]) };
            })
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "uname -r; cat /etc/hostname 2>/dev/null || uname -n"]
        stdout: StdioCollector { onStreamFinished: { const l = text.trim().split("\n"); root.kernel = l[0] ?? ""; root.host = l[1] ?? ""; } }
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
