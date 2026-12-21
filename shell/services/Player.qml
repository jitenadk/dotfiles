pragma Singleton
import Quickshell
import Quickshell.Services.Mpris

// The music or video app playing now (any app that supports MPRIS), with its title and artist.
Singleton {
    readonly property var active: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property string title: active?.trackTitle || "Nothing playing"
    readonly property string artist: active?.trackArtist || active?.identity || ""
}
