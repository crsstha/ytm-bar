import QtQuick
import "../../components"

// Volume boost.
Column {
  id: view
  required property var app
  width: parent ? parent.width : 0
  spacing: 10
  Item { width: 1; height: 10 }
  SectionHeader { text: "Volume" }
  Rectangle {
    width: parent.width
    height: boostText.implicitHeight + 20
    radius: 12
    color: boostArea.containsMouse ? Theme.white(0.07) : Theme.white(0.04)
    border.width: 1
    border.color: Theme.white(0.08)

    Column {
      id: boostText
      x: 12
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width - 24 - 36 - 12
      spacing: 2

      Label { text: "Volume boost"; weight: Font.Medium }
      Label {
        width: parent.width
        text: "Allow up to 150%. May distort loud tracks."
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
      color: app.player.boost ? Theme.accent : Theme.white(0.15)

      Rectangle {
        x: app.player.boost ? 18 : 2
        y: 2
        width: 16
        height: 16
        radius: 8
        color: "#ffffff"

        Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
      }
    }
    MouseArea {
      id: boostArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: app.action("boost")
    }
  }
}
