import QtQuick
import "../../components"
import "../../js/Format.js" as Format

// Progress — drag or click to seek.
Column {
  id: view
  required property var app
  x: 18
  topPadding: 18
  width: parent.width - 36
  spacing: 6

  WaveTrack {
    id: progress
    width: parent.width
    maximum: Math.max(1, app.song ? app.song.songDuration : 1)
    value: app.elapsed
    seed: app.song ? app.song.videoId : ""
    playing: app.playing && app.opened
    onPicked: function(value) { app.seek(value) }
  }
  Item {
    width: parent.width
    height: Math.max(elapsedText.implicitHeight, sleepPill.visible ? sleepPill.height : 0)

    Mono {
      id: elapsedText
      anchors.verticalCenter: parent.verticalCenter
      text: Format.clock(progress.shown)
    }
    // The sleep timer, when one is set; click to cancel it.
    Rectangle {
      id: sleepPill
      visible: app.player.sleep !== null && app.player.sleep !== undefined
      anchors.centerIn: parent
      width: sleepRow.implicitWidth + 16
      height: 18
      radius: 9
      color: sleepArea.containsMouse ? Theme.white(0.12) : Theme.white(0.06)
      border.width: 1
      border.color: Theme.white(0.12)

      Row {
        id: sleepRow
        anchors.centerIn: parent
        spacing: 5

        Icon {
          anchors.verticalCenter: parent.verticalCenter
          name: "moon"
          size: 10
          stroke: 2.4
          color: Theme.accent
        }
        Mono {
          anchors.verticalCenter: parent.verticalCenter
          text: app.sleepLabel
          font.pixelSize: 10
          color: Theme.accent
        }
        Mono {
          anchors.verticalCenter: parent.verticalCenter
          text: "✕"
          font.pixelSize: 10
          color: Theme.white(0.4)
        }
      }
      MouseArea {
        id: sleepArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: app.action("sleep", ["off"])
      }
      Tip {
        visible: sleepArea.containsMouse
        text: "Cancel the sleep timer"
      }
    }
    Mono {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      text: "-" + Format.clock((app.song ? app.song.songDuration : 0) - progress.shown)
    }
  }
}
