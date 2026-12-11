import QtQuick
import "."

// The seek bar as a waveform: one bar per slice of the song, played bars in
// the accent. Heights are seeded from the song, so every song has its own.
// While `playing`, the bars by the playhead pulse (every bar, with `live`).
// With `seekable` off a click is just `clicked` (the mini player: play/pause).
Item {
  id: wave
  property real value: 0
  property real maximum: 1
  property string seed: ""
  property real dragValue: 0
  property bool playing: false
  property bool live: false
  property bool seekable: true
  readonly property bool hovered: waveArea.containsMouse
  readonly property bool dragging: seekable && waveArea.pressed
  readonly property real shown: dragging ? dragValue : value
  readonly property real fraction: maximum > 0 ? Math.max(0, Math.min(1, shown / maximum)) : 0
  readonly property int bars: Math.max(8, Math.floor((width + 2) / 5))
  readonly property var levels: {
    var h = 2166136261
    for (var i = 0; i < seed.length; i++) h = Math.imul(h ^ seed.charCodeAt(i), 16777619) >>> 0
    var out = []
    for (var b = 0; b < bars; b++) {
      h = Math.imul(h ^ (h >>> 15), 2246822507) >>> 0
      var noise = (h % 1000) / 1000
      // Smooth swells with a little grain, quieter at the very ends.
      var shape = 0.55 + 0.45 * Math.sin(b * 0.37 + (seed.length % 7)) * Math.sin(b * 0.11 + 1.3)
      var ends = Math.min(1, Math.min(b, bars - 1 - b) / 4 + 0.35)
      out.push(Math.max(0.12, Math.min(1, (shape * 0.7 + noise * 0.3) * ends)))
    }
    return out
  }
  signal picked(real value)
  signal clicked()
  height: 28

  Repeater {
    model: wave.bars
    delegate: Rectangle {
      required property int index
      readonly property bool played: (index + 0.5) / wave.bars <= wave.fraction
      readonly property bool pulsing: wave.playing && wave.visible
        && (wave.live || Math.abs((index + 0.5) / wave.bars - wave.fraction) < 3 / wave.bars)
      property real pulse: 1
      x: index * wave.width / wave.bars
      anchors.verticalCenter: parent.verticalCenter
      width: Math.max(2, wave.width / wave.bars - 2)
      height: Math.max(3, wave.height * wave.levels[index])
      radius: width / 2
      color: played ? Theme.accent : Theme.white(waveArea.containsMouse ? 0.26 : 0.18)
      transform: Scale { origin.y: height / 2; yScale: pulse }

      Behavior on color { ColorAnimation { duration: 300 } }
      onPulsingChanged: if (!pulsing) pulse = 1
      // Bars out of step with each other, like the design's eq bounce.
      SequentialAnimation on pulse {
        running: pulsing
        loops: Animation.Infinite
        PauseAnimation { duration: (index % 7) * 70 }
        SequentialAnimation {
          loops: Animation.Infinite
          NumberAnimation { to: 0.3; duration: 300 + (index % 5) * 60; easing.type: Easing.InOutSine }
          NumberAnimation { to: 1; duration: 300 + (index % 5) * 60; easing.type: Easing.InOutSine }
        }
      }
    }
  }
  MouseArea {
    id: waveArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    function valueAt(x) { return Math.max(0, Math.min(1, x / width)) * wave.maximum }
    onPressed: function(mouse) { if (wave.seekable) wave.dragValue = valueAt(mouse.x) }
    onPositionChanged: function(mouse) { if (pressed && wave.seekable) wave.dragValue = valueAt(mouse.x) }
    onReleased: wave.seekable ? wave.picked(wave.dragValue) : wave.clicked()
  }
}
