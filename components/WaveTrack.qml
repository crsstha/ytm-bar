import QtQuick
import "."

// The seek bar as a waveform: one bar per slice of the song, played bars in
// the accent. Heights are seeded from the song, so every song has its own.
Item {
  id: wave
  property real value: 0
  property real maximum: 1
  property string seed: ""
  property real dragValue: 0
  readonly property bool dragging: waveArea.pressed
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
  height: 28

  Repeater {
    model: wave.bars
    delegate: Rectangle {
      required property int index
      readonly property bool played: (index + 0.5) / wave.bars <= wave.fraction
      x: index * wave.width / wave.bars
      anchors.verticalCenter: parent.verticalCenter
      width: Math.max(2, wave.width / wave.bars - 2)
      height: Math.max(3, wave.height * wave.levels[index])
      radius: width / 2
      color: played ? Theme.accent : Theme.white(waveArea.containsMouse ? 0.26 : 0.18)
    }
  }
  MouseArea {
    id: waveArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    function valueAt(x) { return Math.max(0, Math.min(1, x / width)) * wave.maximum }
    onPressed: function(mouse) { wave.dragValue = valueAt(mouse.x) }
    onPositionChanged: function(mouse) { if (pressed) wave.dragValue = valueAt(mouse.x) }
    onReleased: wave.picked(wave.dragValue)
  }
}
