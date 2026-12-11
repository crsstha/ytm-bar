import QtQuick
import QtQuick.Effects
import Qt5Compat.GraphicalEffects
import "../../components"
import "../../js/Format.js" as Format

// Lyrics, in the player's place on Playing (the lyrics button by the title).
// Back, the song and a Synced badge along the top; big lines over a wash of
// the cover's colour; play / pause and the progress along the bottom.
// Timed lyrics follow the song: the line being sung is lit and kept a third of
// the way down, and a click jumps to a line. Scrolling by hand holds the view
// for a few seconds before it follows again.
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
  readonly property real duration: app.song ? app.song.songDuration : 0
  property bool held: false
  width: parent ? parent.width : 0
  height: 560

  onCurrentChanged: if (!held) follow(true)
  // After the new lines are laid out.
  onLinesChanged: { held = false; Qt.callLater(follow, false) }
  onVisibleChanged: if (visible) { held = false; Qt.callLater(follow, false) }

  // Bring the current line a third of the way down (the top, before the first).
  function follow(animate) {
    var line = current >= 0 ? lineRepeater.itemAt(current) : null
    var target = line ? line.y - scroller.height * 0.32 : 0
    target = Math.max(0, Math.min(target, scroller.contentHeight - scroller.height))
    scrollAnimation.stop()
    if (animate) {
      scrollAnimation.to = target
      scrollAnimation.start()
    } else {
      scroller.contentY = target
    }
  }

  // The wash: the cover itself, blown up, blurred and saturated, two copies
  // turning slowly against each other so its colours drift like ink in water
  // (held still while paused). A wash of the cover's colour sits under it
  // until the image arrives, and a dark fall over it keeps the words legible.
  // All of it rounded with the card's bottom corners, and faded in at the top.
  Item {
    id: wash
    anchors.fill: parent
    readonly property string source: view.app.song && view.app.song.imageSrc ? view.app.song.imageSrc : ""
    readonly property bool moving: view.visible && view.app.opened && view.app.playing
    layer.enabled: true
    // OpacityMask passes the mask's alpha straight through (MultiEffect's
    // mask only cuts), so the top fades rather than stopping on a line.
    layer.effect: OpacityMask { maskSource: washMask }

    Rectangle {
      anchors.fill: parent
      gradient: Gradient {
        GradientStop { position: 0; color: Qt.darker(Theme.accent, 2.2) }
        GradientStop { position: 1; color: "#08090b" }
      }
    }
    Item {
      id: drift
      anchors.fill: parent
      visible: false
      layer.enabled: true
      // Drawn tiny and stretched back up: no shapes survive, only colour.
      layer.textureSize: Qt.size(40, 56)
      layer.smooth: true

      Image {
        id: coverA
        width: view.width * 1.5
        height: width
        x: -view.width * 0.45
        y: -width * 0.3
        source: wash.source
        sourceSize: Qt.size(256, 256)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        RotationAnimation on rotation {
          from: 0; to: 360; duration: 70000
          loops: Animation.Infinite
          running: view.visible && view.app.opened
          paused: running && !wash.moving
        }
      }
      Image {
        width: view.width * 1.3
        height: width
        x: view.width * 0.25
        y: view.height - width * 0.55
        source: wash.source
        sourceSize: Qt.size(256, 256)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        opacity: 0.85
        mirror: true
        RotationAnimation on rotation {
          from: 360; to: 0; duration: 50000
          loops: Animation.Infinite
          running: view.visible && view.app.opened
          paused: running && !wash.moving
        }
      }
    }
    MultiEffect {
      anchors.fill: parent
      source: drift
      opacity: coverA.status === Image.Ready ? 1 : 0
      Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
      blurEnabled: true
      blurMax: 64
      blur: 1.0
      saturation: 0.5
      brightness: -0.22
    }
    // Darker toward the bottom and the edges, so the lines and controls read.
    Rectangle {
      anchors.fill: parent
      gradient: Gradient {
        GradientStop { position: 0; color: Qt.rgba(8 / 255, 9 / 255, 11 / 255, 0.35) }
        GradientStop { position: 0.4; color: Qt.rgba(8 / 255, 9 / 255, 11 / 255, 0.3) }
        GradientStop { position: 1; color: Qt.rgba(8 / 255, 9 / 255, 11 / 255, 0.75) }
      }
    }
  }
  Rectangle {
    id: washMask
    anchors.fill: parent
    visible: false
    layer.enabled: true
    // Fades in over the top 80px, so the wash melts into the card's glass
    // under the tabs instead of starting on a hard line.
    gradient: Gradient {
      GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0) }
      GradientStop { position: 80 / view.height; color: "#ffffff" }
      GradientStop { position: 1; color: "#ffffff" }
    }
    bottomLeftRadius: Theme.cardRadius - 1
    bottomRightRadius: Theme.cardRadius - 1
  }

  // Back, the song, and whether the lyrics are timed.
  Item {
    id: top
    width: parent.width
    height: 10 + 36 + 6

    Rectangle {
      id: backButton
      x: 16
      anchors.verticalCenter: songCover.verticalCenter
      width: 30
      height: 30
      radius: 10
      color: backArea.containsMouse ? Theme.white(0.18) : Theme.white(0.1)

      Icon {
        anchors.centerIn: parent
        name: "back"
        size: 14
        stroke: 2.4
        color: "#ffffff"
      }
      MouseArea {
        id: backArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: view.app.lyricsShown = false
      }
      Tip {
        visible: backArea.containsMouse
        text: "Back to the player"
      }
    }
    Art {
      id: songCover
      anchors.left: backButton.right
      anchors.leftMargin: 12
      y: 10
      width: 36
      height: 36
      radius: 8
      source: view.app.song && view.app.song.imageSrc ? view.app.song.imageSrc : ""
      seed: view.app.song ? view.app.song.title : ""
    }
    Column {
      anchors.left: songCover.right
      anchors.leftMargin: 12
      anchors.right: syncedPill.visible ? syncedPill.left : parent.right
      anchors.rightMargin: syncedPill.visible ? 12 : 16
      anchors.verticalCenter: songCover.verticalCenter

      Label {
        width: parent.width
        text: view.app.song ? view.app.song.title : ""
        font.pixelSize: 13
        weight: Font.DemiBold
      }
      Label {
        width: parent.width
        text: view.app.song ? view.app.song.artist : ""
        font.pixelSize: 12
        color: Theme.white(0.65)
      }
    }
    Rectangle {
      id: syncedPill
      visible: view.synced
      anchors.right: parent.right
      anchors.rightMargin: 16
      anchors.verticalCenter: songCover.verticalCenter
      width: syncedText.implicitWidth + 16
      height: 20
      radius: 10
      color: Theme.white(0.1)

      Mono {
        id: syncedText
        anchors.centerIn: parent
        text: "SYNCED"
        font.pixelSize: 10
        font.letterSpacing: 0.6
        color: Theme.white(0.75)
      }
    }
  }

  Flickable {
    id: scroller
    visible: view.lines.length > 0
    anchors.top: top.bottom
    anchors.bottom: bottom.top
    x: 22
    width: parent.width - 44
    contentHeight: lyricColumn.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    // The lines have been laid out (new lyrics, or the view just shown): go
    // straight to the line being sung.
    onContentHeightChanged: if (!view.held) view.follow(false)
    onMovementStarted: { view.held = true; holdTimer.stop() }
    onMovementEnded: holdTimer.restart()

    NumberAnimation {
      id: scrollAnimation
      target: scroller
      property: "contentY"
      duration: 450
      easing.type: Easing.OutCubic
    }

    Column {
      id: lyricColumn
      width: parent.width
      topPadding: 160
      bottomPadding: 240
      spacing: 14

      Repeater {
        id: lineRepeater
        model: view.lines
        delegate: Label {
          id: lyricLine
          required property var modelData
          required property int index
          readonly property bool sung: index === view.current
          // Fade in at the top and out at the bottom of the view.
          readonly property real where: (y + height / 2 - scroller.contentY) / scroller.height
          width: lyricColumn.width
          text: modelData.text === "" ? "♪" : modelData.text
          wrapMode: Text.Wrap
          elide: Text.ElideNone
          lineHeight: 1.25
          font.pixelSize: 24
          font.letterSpacing: -0.36
          weight: Font.DemiBold
          opacity: Math.max(0, Math.min(1, where / 0.18, (1 - where) / 0.28))
          transformOrigin: Item.Left
          scale: sung ? 1.02 : 1
          color: lineArea.containsMouse || sung ? "#ffffff"
            : !view.synced ? Theme.white(0.85)
            : index < view.current ? Theme.white(0.38) : Theme.white(0.55)

          Behavior on color { ColorAnimation { duration: 350 } }
          Behavior on scale { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }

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
        topPadding: 10
        text: view.lyrics && view.lyrics.source ? "Lyrics: " + view.lyrics.source : ""
        font.pixelSize: 11
        color: Theme.white(0.35)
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
    anchors.centerIn: parent
    width: parent.width - 44
    text: view.app.lyricsLoading ? "Loading lyrics…"
      : view.app.lyricsError !== "" ? view.app.lyricsError
      : view.lyrics ? "No lyrics for this song."
      : ""
    color: Theme.white(0.6)
  }

  // Play / pause and the progress.
  Item {
    id: bottom
    anchors.bottom: parent.bottom
    width: parent.width
    height: 10 + 46 + 14

    Rectangle {
      id: playButton
      x: 16
      y: 10
      width: 38
      height: 38
      radius: 19
      color: "#ffffff"
      scale: playArea.pressed ? 0.95 : 1

      Behavior on scale { NumberAnimation { duration: 90 } }

      Icon {
        anchors.centerIn: parent
        name: view.app.playing ? "pauseFill" : "playFill"
        size: 15
        color: "#111111"
      }
      MouseArea {
        id: playArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: view.app.action("toggle")
      }
      Tip {
        visible: playArea.containsMouse
        text: view.app.playing ? "Pause" : "Play"
      }
    }
    Column {
      anchors.left: playButton.right
      anchors.leftMargin: 12
      anchors.right: parent.right
      anchors.rightMargin: 16
      anchors.verticalCenter: playButton.verticalCenter
      spacing: 5

      // The same waveform seek bar as the player's.
      WaveTrack {
        id: seekBar
        width: parent.width
        height: 24
        maximum: Math.max(1, view.duration)
        value: view.app.elapsed
        seed: view.app.song ? view.app.song.videoId : ""
        playing: view.app.playing && view.app.opened
        onPicked: function(value) { view.held = false; view.app.seek(value) }
      }
      Item {
        width: parent.width
        height: elapsedText.implicitHeight

        Mono {
          id: elapsedText
          text: Format.clock(seekBar.shown)
          font.pixelSize: 10
          color: Theme.white(0.65)
        }
        Mono {
          anchors.right: parent.right
          text: "-" + Format.clock(view.duration - seekBar.shown)
          font.pixelSize: 10
          color: Theme.white(0.65)
        }
      }
    }
  }
}
