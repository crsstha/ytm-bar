import QtQuick
import "../../components"

// Equalizer.
Column {
  id: view
  required property var app
  width: parent ? parent.width : 0
  spacing: 10
  Item { width: 1; height: 10 }
  SectionHeader { text: "Equalizer" }
  Grid {
    id: eqGrid
    width: parent.width
    columns: 3
    spacing: 6

    Repeater {
      model: app.eqPresets
      delegate: Rectangle {
        id: preset
        required property var modelData
        readonly property bool active: app.player.eq === modelData.value
        width: (eqGrid.width - eqGrid.spacing * 2) / 3
        height: 10 + 24 + 8 + presetLabel.implicitHeight + 10
        radius: 12
        color: active ? Theme.white(0.1) : Theme.white(0.03)
        border.width: 1
        border.color: active ? Theme.accent : (presetArea.containsMouse ? Theme.white(0.3) : Theme.white(0.08))

        Row {
          id: presetBars
          x: 10
          y: 10
          width: parent.width - 20
          height: 24
          spacing: 3

          Repeater {
            model: preset.modelData.gains
            delegate: Rectangle {
              required property var modelData
              anchors.verticalCenter: parent.verticalCenter
              width: (presetBars.width - presetBars.spacing * 4) / 5
              height: presetBars.height * (30 + modelData * 10) / 100
              radius: 2
              color: preset.active ? Theme.accent : Theme.white(0.35)
            }
          }
        }
        Label {
          id: presetLabel
          x: 10
          anchors.top: presetBars.bottom
          anchors.topMargin: 8
          text: preset.modelData.label
          font.pixelSize: 12
          weight: Font.Medium
          color: preset.active ? "#ffffff" : Theme.white(0.75)
        }
        MouseArea {
          id: presetArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: app.action("eq", [preset.modelData.value])
        }
      }
    }
  }
}
