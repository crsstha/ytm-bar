import QtQuick
import "."

// Text buttons: white for the main action, glass for the rest.
Rectangle {
  id: pill
  property string text: ""
  property string icon: ""
  property bool primary: false
  signal clicked()
  width: pillRow.implicitWidth + 26
  height: 32
  radius: height / 2
  color: pill.primary ? (pillArea.containsMouse ? "#ffffff" : Theme.white(0.92))
    : (pillArea.containsMouse ? Theme.white(0.12) : Theme.white(0.06))
  border.width: pill.primary ? 0 : 1
  border.color: Theme.white(0.08)
  scale: pillArea.pressed ? 0.96 : 1

  Row {
    id: pillRow
    anchors.centerIn: parent
    spacing: 7

    Icon {
      visible: pill.icon !== ""
      anchors.verticalCenter: parent.verticalCenter
      name: pill.icon
      size: 14
      color: pill.primary ? "#111111" : Theme.ink
    }
    Label {
      anchors.verticalCenter: parent.verticalCenter
      text: pill.text
      weight: Font.Medium
      color: pill.primary ? "#111111" : Theme.ink
    }
  }
  MouseArea {
    id: pillArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: pill.clicked()
  }
}
