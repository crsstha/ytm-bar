import QtQuick
import "../../components"

// Volume.
Item {
  id: view
  required property var app
  width: parent.width
  height: 12 + 16 + 16

  IconButton {
    id: muteButton
    x: 14
    y: 12 + (16 - height) / 2
    width: 28
    height: 28
    radius: 8
    icon: app.player.muted ? "muted" : "volume"
    tip: app.player.muted ? "Unmute" : "Mute"
    iconSize: 15
    iconColor: app.player.muted ? Theme.accent : Theme.white(0.55)
    onClicked: app.action("mute")
  }
  Track {
    anchors.left: muteButton.right
    anchors.leftMargin: 6
    anchors.right: volumeText.left
    anchors.rightMargin: 12
    y: 12
    opacity: app.player.muted ? 0.4 : 1
    maximum: app.player.maxVolume || 100
    unity: app.player.boost ? 100 / (app.player.maxVolume || 150) : 0
    value: app.volume
    onPicked: function(value) { app.setVolume(value) }
  }
  Mono {
    id: volumeText
    anchors.right: parent.right
    anchors.rightMargin: 20
    y: 12 + (16 - height) / 2
    width: 44
    horizontalAlignment: Text.AlignRight
    text: app.player.muted ? "Muted" : Math.round(app.volume) + "%"
    color: app.volume > 100 && !app.player.muted ? Theme.accent : Theme.white(0.5)
  }
}
