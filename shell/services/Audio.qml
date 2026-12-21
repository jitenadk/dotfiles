pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

// Speakers and microphone: volume, mute, and the steps the keys and scrolling use.
Singleton {
    id: root
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0
    function setMicVolume(v: real) {
        if (!source?.audio) return;
        source.audio.muted = false;
        source.audio.volume = Math.max(0, Math.min(1, v));
    }
    readonly property string icon: muted || volume <= 0 ? "volume_off" : volume < 0.5 ? "volume_down" : "volume_up"
    function setVolume(v: real) {
        if (!sink?.audio) return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }
    // One step, as set in Settings > System
    readonly property real step: (Config.controls.volumeStep || 5) / 100
    function up() { setVolume(volume + step); }
    function down() { setVolume(volume - step); }
    function toggleMute() { if (sink?.audio) sink.audio.muted = !sink.audio.muted; }
    function toggleMic() { if (source?.audio) source.audio.muted = !source.audio.muted; }
    PwObjectTracker { objects: [root.sink, root.source] }
}
