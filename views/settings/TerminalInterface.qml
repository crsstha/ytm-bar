import QtQuick
import "../../components"

// Interface: the same player full-screen in a terminal (bin/ytm-tui).
Column {
  id: view
  required property var app
  width: parent ? parent.width : 0
  spacing: 10
  Item { width: 1; height: 10 }
  SectionHeader { text: "Interface" }
  Rectangle {
    width: parent.width
    height: 52
    radius: 12
    color: tuiArea.containsMouse ? Theme.white(0.08) : Theme.white(0.04)
    border.width: 1
    border.color: Theme.white(0.08)

    Rectangle {
      id: tuiBadge
      x: 12
      anchors.verticalCenter: parent.verticalCenter
      width: 30
      height: 30
      radius: 8
      color: Qt.rgba(0, 0, 0, 0.4)
      border.width: 1
      border.color: Theme.white(0.1)

      Label {
        anchors.centerIn: parent
        text: ">_"
        font.family: Theme.monoFont
        font.pixelSize: 12
        color: Theme.accent
      }
    }
    Column {
      anchors.left: tuiBadge.right
      anchors.leftMargin: 12
      anchors.right: tuiChevron.left
      anchors.rightMargin: 12
      anchors.verticalCenter: parent.verticalCenter
      spacing: 2

      Label { text: "Open in TUI"; weight: Font.Medium }
      Label {
        text: "Keyboard-driven terminal view"
        font.pixelSize: 12
        color: Theme.white(0.45)
      }
    }
    Icon {
      id: tuiChevron
      anchors.right: parent.right
      anchors.rightMargin: 12
      anchors.verticalCenter: parent.verticalCenter
      name: "chevron"
      size: 14
      color: Theme.white(0.4)
    }
    MouseArea {
      id: tuiArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: app.openTui()
    }
  }
}
