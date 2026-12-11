import QtQuick
import "../components"

// Tabs, the mini player (with a song loaded) and Settings.
Item {
  id: header
  required property var app
  width: parent.width
  height: 12 + 36

  Rectangle {
    id: segments
    x: 12
    y: 12
    width: parent.width - 24 - settingsButton.width - 10 - (miniButton.visible ? miniButton.width + 4 : 0)
    height: 36
    radius: 12
    color: Theme.white(0.05)
    border.width: 1
    border.color: Theme.white(0.07)

    Row {
      x: 3
      y: 3
      spacing: 2

      Repeater {
        model: app.tabs
        delegate: Rectangle {
          id: tabButton
          required property var modelData
          readonly property bool active: app.tab === modelData.value && app.pages.length === 0
          width: (segments.width - 6 - 2 * 3) / 4
          height: 30
          radius: 9
          color: active ? Theme.white(0.12) : "transparent"

          Label {
            anchors.centerIn: parent
            text: tabButton.modelData.label
            weight: Font.Medium
            color: tabButton.active || tabArea.containsMouse ? "#ffffff" : Theme.white(0.6)
          }
          MouseArea {
            id: tabArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: app.setTab(tabButton.modelData.value)
          }
        }
      }
    }
  }
  IconButton {
    id: miniButton
    visible: app.status === "ok" && app.song !== null
    x: settingsButton.x - 4 - width
    y: 12
    width: 36
    height: 36
    icon: "collapse"
    tip: "Mini player"
    color: hovered ? Theme.white(0.08) : "transparent"
    iconColor: hovered ? "#ffffff" : Theme.white(0.6)
    readonly property bool hovered: miniHover.hovered
    HoverHandler { id: miniHover }
    onClicked: app.enterMini()
  }
  IconButton {
    id: settingsButton
    x: parent.width - 12 - width
    y: 12
    width: 36
    height: 36
    icon: "settings"
    tip: "Settings"
    color: app.tab === "settings" ? Theme.white(0.12) : (hovered ? Theme.white(0.08) : "transparent")
    iconColor: app.tab === "settings" || hovered ? "#ffffff" : Theme.white(0.6)
    readonly property bool hovered: settingsHover.hovered
    HoverHandler { id: settingsHover }
    onClicked: app.setTab("settings")
  }
}
