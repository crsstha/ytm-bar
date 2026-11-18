import QtQuick
import "."

// Loading, empty and error lines, centred like the design's empty state.
// Placeholder rows while a list loads: the shape of the rows to come,
// gently pulsing, so nothing jumps when the results arrive.
Column {
  id: skeleton
  property int rows: 5
  property bool large: false
  x: 14
  width: parent ? parent.width - 28 : 0
  topPadding: 8
  spacing: 13

  SequentialAnimation on opacity {
    running: skeleton.visible
    loops: Animation.Infinite
    NumberAnimation { from: 0.45; to: 1; duration: 700; easing.type: Easing.InOutSine }
    NumberAnimation { from: 1; to: 0.45; duration: 700; easing.type: Easing.InOutSine }
  }
  Repeater {
    model: skeleton.rows
    delegate: Row {
      required property int index
      spacing: 12

      Rectangle {
        width: skeleton.large ? 56 : 40
        height: width
        radius: skeleton.large ? 10 : 8
        color: Theme.white(0.07)
      }
      Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7

        Rectangle {
          // Varied widths, like real titles.
          width: (skeleton.width - 60) * [0.62, 0.48, 0.71, 0.55, 0.66, 0.5, 0.6, 0.44][index % 8]
          height: 10
          radius: 5
          color: Theme.white(0.09)
        }
        Rectangle {
          width: (skeleton.width - 60) * [0.3, 0.38, 0.26, 0.34, 0.28, 0.36, 0.24, 0.32][index % 8]
          height: 8
          radius: 4
          color: Theme.white(0.05)
        }
      }
    }
  }
}
