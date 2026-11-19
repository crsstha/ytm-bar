import QtQuick
import QtQuick.Shapes
import "../../components"

// Lyrics for the current song, in Up next's place. Timed lyrics follow the song:
// the line being sung is lit and kept in the middle, and a click jumps to a line.
// Scrolling by hand holds the view for a few seconds before it follows again.
Item {
  id: view
  required property var app
  readonly property var lyrics: app.lyrics
  readonly property var lines: lyrics ? lyrics.lines : []
  readonly property bool synced: lyrics ? lyrics.synced : false
  // The line being sung: the last one that has started.
  readonly property int current: {
    if (!synced) return -1
    var at = app.elapsed + 0.15  // a hair early, so the line lights as it's sung
    var found = -1
    for (var i = 0; i < lines.length && lines[i].time <= at; i++) found = i
    return found
  }
  property bool held: false
  width: parent.width
  height: 176

  onCurrentChanged: if (!held) follow(true)
  // After the new lines are laid out.
  onLinesChanged: { held = false; Qt.callLater(follow, false) }
  onVisibleChanged: if (visible) { held = false; Qt.callLater(follow, false) }

  // Bring the current line to the middle (or the top, before the first line).
  function follow(animate) {
    var line = current >= 0 ? lineRepeater.itemAt(current) : null
    var target = line ? line.y + line.height / 2 - scroller.height / 2 : 0
    target = Math.max(0, Math.min(target, scroller.contentHeight - scroller.height))
    scrollAnimation.stop()
    if (animate) {
      scrollAnimation.to = target
      scrollAnimation.start()
    } else {
      scroller.contentY = target
    }
  }

  // A playful backdrop: soft glows in the song's colour drifting behind the
  // words, with a little bounce each time a new line starts. Still when paused.
  Item {
    id: backdrop
    anchors.fill: parent
    clip: true
    readonly property bool moving: view.visible && view.app.playing
    property real beat: 1

    Connections {
      target: view
      function onCurrentChanged() { if (view.current >= 0) bounce.restart() }
    }
    SequentialAnimation {
      id: bounce
      NumberAnimation { target: backdrop; property: "beat"; to: 1.18; duration: 140; easing.type: Easing.OutQuad }
      NumberAnimation { target: backdrop; property: "beat"; to: 1; duration: 700; easing.type: Easing.OutElastic }
    }

    Repeater {
      // Size, start, travel, period and strength for each glow.
      model: [
        { size: 190, x: 0.12, y: 0.25, dx: 0.30, dy: 0.35, period: 9000, alpha: 0.30 },
        { size: 150, x: 0.78, y: 0.65, dx: -0.35, dy: -0.40, period: 11000, alpha: 0.24 },
        { size: 120, x: 0.50, y: 0.10, dx: 0.20, dy: 0.55, period: 7000, alpha: 0.18 }
      ]
      delegate: Shape {
        id: glow
        required property var modelData
        required property int index
        property real phase: 0
        width: modelData.size
        height: modelData.size
        x: backdrop.width * (modelData.x + modelData.dx * Math.sin(phase)) - width / 2
        y: backdrop.height * (modelData.y + modelData.dy * Math.sin(phase * 1.3 + index)) - height / 2
        scale: index === 0 ? backdrop.beat : 1 + (backdrop.beat - 1) * 0.6
        preferredRendererType: Shape.CurveRenderer

        // Advances only while playing, so a pause freezes the glows in place.
        FrameAnimation {
          running: backdrop.moving
          onTriggered: glow.phase = (glow.phase + frameTime * 2 * Math.PI * 1000 / glow.modelData.period) % (2 * Math.PI * 10)
        }
        ShapePath {
          strokeWidth: 0
          strokeColor: "transparent"
          fillGradient: RadialGradient {
            centerX: glow.width / 2; centerY: glow.height / 2
            focalX: centerX; focalY: centerY
            centerRadius: glow.width / 2
            GradientStop { position: 0; color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, glow.modelData.alpha) }
            GradientStop { position: 1; color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0) }
          }
          PathAngleArc {
            centerX: glow.width / 2; centerY: glow.height / 2
            radiusX: glow.width / 2; radiusY: glow.height / 2
            startAngle: 0; sweepAngle: 360
          }
        }
      }
    }
  }

  Flickable {
    id: scroller
    visible: view.lines.length > 0
    x: 18
    width: parent.width - 36
    height: parent.height
    contentHeight: lyricColumn.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    // The lines have been laid out (new lyrics, or the box just shown): go
    // straight to the line being sung.
    onContentHeightChanged: if (!view.held) view.follow(false)
    onMovementStarted: { view.held = true; holdTimer.stop() }
    onMovementEnded: holdTimer.restart()

    NumberAnimation {
      id: scrollAnimation
      target: scroller
      property: "contentY"
      duration: 320
      easing.type: Easing.OutCubic
    }

    Column {
      id: lyricColumn
      width: parent.width
      topPadding: 4
      bottomPadding: 10
      spacing: 6

      Repeater {
        id: lineRepeater
        model: view.lines
        delegate: Label {
          id: lyricLine
          required property var modelData
          required property int index
          readonly property bool sung: index === view.current
          width: lyricColumn.width
          text: modelData.text === "" ? " " : modelData.text
          horizontalAlignment: Text.AlignHCenter
          wrapMode: Text.Wrap
          elide: Text.ElideNone
          font.pixelSize: view.synced ? 15 : 13
          weight: view.synced && sung ? Font.DemiBold : Font.Medium
          color: !view.synced ? Theme.white(0.92)
            : sung ? "#ffffff"
            : lineArea.containsMouse ? Theme.white(0.85)
            : index < view.current ? Theme.white(0.55) : Theme.white(0.78)

          Behavior on color { ColorAnimation { duration: 160 } }

          MouseArea {
            id: lineArea
            anchors.fill: parent
            enabled: view.synced
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              view.held = false
              view.app.seek(lyricLine.modelData.time)
            }
          }
        }
      }
      Label {
        visible: view.lyrics !== null && view.lyrics.source !== ""
        width: lyricColumn.width
        horizontalAlignment: Text.AlignHCenter
        topPadding: 8
        text: view.lyrics && view.lyrics.source ? "Lyrics: " + view.lyrics.source : ""
        font.pixelSize: 11
        color: Theme.white(0.3)
      }
    }
  }
  Timer {
    id: holdTimer
    interval: 4000
    onTriggered: {
      view.held = false
      view.follow(true)
    }
  }

  Note {
    visible: view.lines.length === 0
    anchors.verticalCenter: parent.verticalCenter
    text: view.app.lyricsLoading ? "Loading lyrics…"
      : view.app.lyricsError !== "" ? view.app.lyricsError
      : view.lyrics ? "No lyrics for this song."
      : ""
  }
}
