import QtQuick
import "."

// A borderless icon button that lights up on hover; `tip` names it on hover.
Rectangle {
  id: iconButton
  property string icon: ""
  property string tip: ""
  property real iconSize: 16
  property color iconColor: Theme.white(0.55)
  signal clicked()
  width: 32
  height: 32
  radius: 10
  color: iconArea.containsMouse ? Theme.white(0.08) : "transparent"

  Icon {
    anchors.centerIn: parent
    name: iconButton.icon
    size: iconButton.iconSize
    color: iconButton.iconColor
  }
  MouseArea {
    id: iconArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: iconButton.clicked()
  }
  Tip {
    visible: iconButton.tip !== "" && iconArea.containsMouse
    text: iconButton.tip
  }
}
