import QtQuick
import "../components"
import "../js/Format.js" as Format

// Compact (Settings → Compact view): the mini player, one row — cover, title,
// previous / play / next, like and ⤢ (back to the full card) — over a short
// waveform seek bar.
Column {
  id: view
  required property var app
  visible: app.compact
  width: parent ? parent.width : 0

  Item {
    width: parent.width
    height: 12 + 44 + 10

    Art {
      id: cover
      x: 12
      y: 12
      width: 44
      height: 44
      radius: 10
      source: app.song && app.song.imageSrc ? app.song.imageSrc : ""
      seed: app.song ? app.song.title : ""
    }
    Column {
      anchors.left: cover.right
      anchors.leftMargin: 10
      anchors.right: buttons.left
      anchors.rightMargin: 8
      anchors.verticalCenter: cover.verticalCenter
      spacing: 2

      Label {
        width: parent.width
        text: app.song ? app.song.title : ""
        weight: Font.DemiBold
      }
      Label {
        width: parent.width
        text: app.song ? app.song.artist : ""
        font.pixelSize: 12
        color: Theme.white(0.6)
      }
    }
    Row {
      id: buttons
      anchors.right: parent.right
      anchors.rightMargin: 10
      anchors.verticalCenter: cover.verticalCenter
      spacing: 2

      IconButton {
        anchors.verticalCenter: parent.verticalCenter
        radius: 16
        icon: "previousFill"
        tip: "Previous"
        iconColor: "#ffffff"
        onClicked: app.action("previous")
      }
      Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 36
        height: 36
        radius: 18
        color: "#ffffff"
        scale: playArea.pressed ? 0.95 : 1

        Behavior on scale { NumberAnimation { duration: 90 } }

        Icon {
          anchors.centerIn: parent
          name: app.playing ? "pauseFill" : "playFill"
          size: 15
          color: "#111111"
        }
        MouseArea {
          id: playArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: app.action("toggle")
        }
        Tip {
          visible: playArea.containsMouse
          text: app.playing ? "Pause" : "Play"
        }
      }
      IconButton {
        anchors.verticalCenter: parent.verticalCenter
        radius: 16
        icon: "nextFill"
        tip: "Next"
        iconColor: "#ffffff"
        onClicked: app.action("next")
      }
      IconButton {
        anchors.verticalCenter: parent.verticalCenter
        icon: app.player.like === "LIKE" ? "likeFill" : "like"
        tip: app.player.like === "LIKE" ? "Liked — click to undo" : "Like"
        iconColor: app.player.like === "LIKE" ? Theme.accent : Theme.white(0.55)
        onClicked: app.action("like")
      }
      IconButton {
        anchors.verticalCenter: parent.verticalCenter
        icon: "expand"
        tip: "Full player"
        onClicked: app.expand()
      }
    }
  }
  // The seek bar: the full card's waveform, shorter, with the times beside it.
  Item {
    x: 14
    width: parent.width - 28
    height: 16 + 12

    Mono {
      id: elapsedText
      anchors.left: parent.left
      anchors.verticalCenter: seek.verticalCenter
      text: Format.clock(seek.shown)
      font.pixelSize: 10
      color: Theme.white(0.5)
    }
    WaveTrack {
      id: seek
      anchors.left: elapsedText.right
      anchors.leftMargin: 8
      anchors.right: leftText.left
      anchors.rightMargin: 8
      height: 16
      maximum: Math.max(1, app.song ? app.song.songDuration : 1)
      value: app.elapsed
      seed: app.song ? app.song.videoId : ""
      onPicked: function(value) { app.seek(value) }
    }
    Mono {
      id: leftText
      anchors.right: parent.right
      anchors.verticalCenter: seek.verticalCenter
      text: "-" + Format.clock((app.song ? app.song.songDuration : 0) - seek.shown)
      font.pixelSize: 10
      color: Theme.white(0.5)
    }
  }
  Label {
    visible: app.message !== ""
    x: 12
    width: parent.width - 24
    topPadding: 8
    bottomPadding: 10
    wrapMode: Text.Wrap
    elide: Text.ElideNone
    text: app.message
    font.pixelSize: 12
    color: Theme.accent
  }
}
