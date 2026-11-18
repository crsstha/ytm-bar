import QtQuick
import "../../components"

// Sleep timer.
Column {
  id: view
  required property var app
  width: parent ? parent.width : 0
  spacing: 10
  Item {
    width: parent.width
    height: sleepHeader.implicitHeight

    SectionHeader { id: sleepHeader; text: "Sleep timer" }
    Mono {
      anchors.right: parent.right
      anchors.baseline: sleepHeader.baseline
      text: !app.player.sleep ? "" : (app.player.sleep.mode === "end" ? "Stops after this song" : "Pauses in " + app.sleepLabel)
      color: Theme.accent
    }
  }
  Flow {
    width: parent.width
    spacing: 6

    Repeater {
      model: app.sleepOptions
      delegate: Rectangle {
        id: sleepOption
        required property var modelData
        readonly property bool active: app.sleepSelected(modelData.value)
        width: sleepOptionLabel.implicitWidth + 24
        height: 32
        radius: 16
        color: active ? Theme.accent : Theme.white(0.04)
        border.width: 1
        border.color: active ? Theme.accent : (sleepOptionArea.containsMouse ? Theme.white(0.3) : Theme.white(0.1))

        Label {
          id: sleepOptionLabel
          anchors.centerIn: parent
          text: sleepOption.modelData.label
          font.pixelSize: 12
          weight: Font.Medium
          color: sleepOption.active ? "#111111" : Theme.white(0.8)
        }
        MouseArea {
          id: sleepOptionArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: app.action("sleep", [sleepOption.modelData.value])
        }
      }
    }
  }
}
