import QtQuick
import "../components"

// The mini player (Settings → Compact view, the collapse button, or the
// cover): title and artist with ⤢ back to the full card, over the song's
// waveform. The whole waveform pulses while playing; click it to play or
// pause, and it dims while paused.
Column {
  id: view
  required property var app
  visible: app.compact
  width: parent ? parent.width : 0

  // Rise in when the mini player appears.
  opacity: 0
  transform: Translate { id: rise; y: 6 }
  ParallelAnimation {
    id: riseIn
    NumberAnimation { target: view; property: "opacity"; from: 0; to: 1; duration: 250; easing.type: Easing.OutCubic }
    NumberAnimation { target: rise; property: "y"; from: 6; to: 0; duration: 250; easing.type: Easing.OutCubic }
  }
  onVisibleChanged: if (visible) riseIn.restart()
  Component.onCompleted: if (visible) riseIn.restart()

  Item {
    width: parent.width
    height: 12 + Math.max(titles.implicitHeight, 28)

    Column {
      id: titles
      anchors.left: parent.left
      anchors.leftMargin: 14
      y: 12
      anchors.right: expandButton.left
      anchors.rightMargin: 10
      spacing: 1

      Label {
        width: parent.width
        text: app.song ? app.song.title : ""
        font.pixelSize: 14
        weight: Font.DemiBold
      }
      Label {
        width: parent.width
        text: app.song ? app.song.artist : ""
        font.pixelSize: 12
        color: Theme.white(0.6)
      }
    }
    IconButton {
      id: expandButton
      anchors.right: parent.right
      anchors.rightMargin: 10
      anchors.verticalCenter: titles.verticalCenter
      width: 28
      height: 28
      radius: 8
      icon: "expand"
      tip: "Full player"
      onClicked: app.expand()
    }
  }
  Item {
    width: parent.width
    height: 10 + 30 + 14

    WaveTrack {
      id: wave
      x: 14
      y: 10
      width: parent.width - 28
      height: 30
      maximum: Math.max(1, app.song ? app.song.songDuration : 1)
      value: app.elapsed
      seed: app.song ? app.song.videoId : ""
      playing: app.playing && app.opened
      live: true
      seekable: false
      opacity: app.playing ? 1 : 0.45
      onClicked: app.action("toggle")

      Behavior on opacity { NumberAnimation { duration: 300 } }

      Tip {
        visible: wave.hovered
        text: app.playing ? "Pause" : "Play"
      }
    }
  }
  Label {
    visible: app.message !== ""
    x: 14
    width: parent.width - 28
    bottomPadding: 12
    wrapMode: Text.Wrap
    elide: Text.ElideNone
    text: app.message
    font.pixelSize: 12
    color: Theme.accent
  }
}
