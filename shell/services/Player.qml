pragma Singleton
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    readonly property var active: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property string title: active?.trackTitle || "Nothing playing"
    readonly property string artist: active?.trackArtist || active?.identity || ""
}
