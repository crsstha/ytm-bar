import QtQuick
import "."

// The design's slim track: 4px rail, a fill, and (for progress) a knob.
// Click or drag; `picked` fires on release.
Item {
  id: track
  property real value: 0
  property real maximum: 1
  property bool knob: false
  property bool gradientFill: false
  property color fill: Theme.white(0.6)
  // Volume boost: where 100% sits on the track (0 = no marker); beyond it the fill is amber.
  property real unity: 0
  property real dragValue: 0
  readonly property bool dragging: trackArea.pressed
  readonly property real shown: dragging ? dragValue : value
  readonly property real fraction: maximum > 0 ? Math.max(0, Math.min(1, shown / maximum)) : 0
  signal picked(real value)
  height: 16

  Rectangle {
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width
    height: 4
    radius: 2
    color: Theme.white(0.12)
  }
  Rectangle {
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width * track.fraction
    height: 4
    radius: 2
    gradient: Gradient {
      orientation: Gradient.Horizontal
      GradientStop { position: 0; color: track.gradientFill ? Theme.white(0.75) : track.fill }
      GradientStop { position: 1; color: track.gradientFill ? "#ffffff" : track.fill }
    }
  }
  Rectangle {
    visible: track.unity > 0 && track.fraction > track.unity
    x: parent.width * track.unity
    anchors.verticalCenter: parent.verticalCenter
    width: parent.width * (track.fraction - track.unity)
    height: 4
    radius: 2
    color: Theme.accent
  }
  Rectangle {
    visible: track.unity > 0
    x: parent.width * track.unity - 1
    anchors.verticalCenter: parent.verticalCenter
    width: 2
    height: 10
    radius: 1
    color: Theme.white(0.35)
  }
  Rectangle {
    visible: track.knob
    x: parent.width * track.fraction - width / 2
    anchors.verticalCenter: parent.verticalCenter
    width: 20
    height: 20
    radius: 10
    color: Theme.white(0.12)

    Rectangle {
      anchors.centerIn: parent
      width: 12
      height: 12
      radius: 6
      color: "#ffffff"
    }
  }
  MouseArea {
    id: trackArea
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    function valueAt(x) { return Math.max(0, Math.min(1, x / width)) * track.maximum }
    onPressed: function(mouse) { track.dragValue = valueAt(mouse.x) }
    onPositionChanged: function(mouse) { if (pressed) track.dragValue = valueAt(mouse.x) }
    onReleased: track.picked(track.dragValue)
  }
}
