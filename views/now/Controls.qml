import QtQuick
import "../../components"

// Controls.
Item {
  id: view
  required property var app
  width: parent.width
  height: 10 + 56

  Row {
    x: 26
    y: 10
    readonly property real gaps: (parent.width - 52 - 36 * 2 - 44 * 2 - 56) / 4
    spacing: gaps

    IconButton {
      anchors.verticalCenter: parent.verticalCenter
      width: 36
      height: 36
      radius: 18
      icon: "shuffle"
      tip: app.player.shuffle ? "Shuffle: on" : "Shuffle"
      iconSize: 17
      iconColor: app.player.shuffle ? Theme.accent : Theme.white(0.55)
      onClicked: app.action("shuffle")
    }
    IconButton {
      anchors.verticalCenter: parent.verticalCenter
      width: 44
      height: 44
      radius: 22
      icon: "previousFill"
      tip: "Previous"
      iconSize: 20
      iconColor: "#ffffff"
      onClicked: app.action("previous")
    }
    Rectangle {
      id: playButton
      width: 56
      height: 56
      radius: 28
      color: "#ffffff"
      scale: playArea.pressed ? 0.95 : 1

      Behavior on scale { NumberAnimation { duration: 90 } }

      Icon {
        anchors.centerIn: parent
        name: app.playing ? "pauseFill" : "playFill"
        size: 22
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
      width: 44
      height: 44
      radius: 22
      icon: "nextFill"
      tip: "Next"
      iconSize: 20
      iconColor: "#ffffff"
      onClicked: app.action("next")
    }
    IconButton {
      anchors.verticalCenter: parent.verticalCenter
      width: 36
      height: 36
      radius: 18
      icon: app.player.repeat === "ONE" ? "repeatOne" : "repeat"
      tip: ({ NONE: "Repeat", ALL: "Repeat: all", ONE: "Repeat: this song" })[app.player.repeat] || "Repeat"
      iconSize: 17
      iconColor: app.player.repeat !== "NONE" ? Theme.accent : Theme.white(0.55)
      onClicked: app.action("repeat")
    }
  }
}
