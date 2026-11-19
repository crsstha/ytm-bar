import QtQuick
import "../../components"

// Interface: the popup's size (a mini player, or the full card), and the
// same player full-screen in a terminal (bin/ytm-tui).
Column {
  id: view
  required property var app
  width: parent ? parent.width : 0
  spacing: 10
  Item { width: 1; height: 10 }
  SectionHeader { text: "Interface" }
  // Compact view: the popup as a one-row mini player (Panel.qml, views/MiniView.qml).
  Rectangle {
    readonly property bool on: app.player.view === "compact"
    id: sizeRow
    width: parent.width
    height: sizeText.implicitHeight + 20
    radius: 12
    color: sizeArea.containsMouse ? Theme.white(0.07) : Theme.white(0.04)
    border.width: 1
    border.color: Theme.white(0.08)

    Column {
      id: sizeText
      x: 12
      anchors.verticalCenter: parent.verticalCenter
      width: parent.width - 24 - 36 - 12
      spacing: 2

      Label { text: "Compact view"; weight: Font.Medium }
      Label {
        width: parent.width
        wrapMode: Text.Wrap
        elide: Text.ElideNone
        text: sizeRow.on ? "A one-row mini player, from the next time it opens." : "Open as a one-row mini player instead of the full card."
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
      color: sizeRow.on ? Theme.accent : Theme.white(0.15)

      Rectangle {
        x: sizeRow.on ? 18 : 2
        y: 2
        width: 16
        height: 16
        radius: 8
        color: "#ffffff"

        Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
      }
    }
    MouseArea {
      id: sizeArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: app.setView(sizeRow.on ? "large" : "compact")
    }
  }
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
