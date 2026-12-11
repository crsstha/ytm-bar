import QtQuick
import "."

// Search filters.
Rectangle {
  id: chip
  property string text: ""
  property bool selected: false
  signal clicked()
  width: chipLabel.implicitWidth + 22
  height: 26
  radius: 13
  color: chip.selected ? Theme.white(0.12) : (chipArea.containsMouse ? Theme.white(0.06) : "transparent")
  border.width: 1
  border.color: chip.selected ? Theme.white(0.1) : Theme.white(0.07)

  Label {
    id: chipLabel
    anchors.centerIn: parent
    text: chip.text
    font.pixelSize: 12
    weight: Font.Medium
    color: chip.selected || chipArea.containsMouse ? "#ffffff" : Theme.white(0.6)
  }
  MouseArea {
    id: chipArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: chip.clicked()
  }
}
