import QtQuick
import "../../components"

// Lyrics from LRCLIB: off by default, since it sends the song's title and
// artist to lrclib.net, a third party (bin/ytm-bar lrclib_).
Column {
  id: view
  required property var app
  width: parent ? parent.width : 0
  spacing: 10
  Rectangle {
    width: parent.width
    height: lrclibText.implicitHeight + 20
    radius: 12
    color: lrclibArea.containsMouse ? Theme.white(0.07) : Theme.white(0.04)
    border.width: 1
    border.color: Theme.white(0.08)

    Column {
      id: lrclibText
      x: 12
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width - 24 - 36 - 12
      spacing: 2

      Label { text: "Lyrics from LRCLIB"; weight: Font.Medium }
      Label {
        width: parent.width
        wrapMode: Text.Wrap
        elide: Text.ElideNone
        text: "When YouTube Music has no timed lyrics, look them up on lrclib.net. Sends the song's title and artist there."
        font.pixelSize: 12
        color: Theme.white(0.45)
      }
    }
    Rectangle {
      anchors.right: parent.right
      anchors.rightMargin: 12
      anchors.verticalCenter: parent.verticalCenter
      width: 36
      height: 20
      radius: 10
      color: app.player.lrclib === true ? Theme.accent : Theme.white(0.15)

      Rectangle {
        x: app.player.lrclib === true ? 18 : 2
        y: 2
        width: 16
        height: 16
        radius: 8
        color: "#ffffff"

        Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
      }
    }
    MouseArea {
      id: lrclibArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: app.action("lrclib")
    }
  }
}
