import QtQuick
import "../../components"

// Memory: the service and mpv (the popup itself lives in the shell).
Column {
  id: view
  required property var app
  width: parent ? parent.width : 0
  spacing: 10
  Item { width: 1; height: 10 }
  SectionHeader { text: "Memory" }
  Rectangle {
    width: parent.width
    height: 62
    radius: 12
    color: Theme.white(0.04)
    border.width: 1
    border.color: Theme.white(0.08)

    Row {
      anchors.fill: parent
      anchors.margins: 12

      Repeater {
        model: [
          { label: "Player service", value: app.stats ? app.stats.service : null },
          { label: "mpv", value: app.stats ? app.stats.mpv : null },
          { label: "Total", value: app.stats ? app.stats.total : null }
        ]
        delegate: Column {
          required property var modelData
          required property int index
          width: (parent.width) / 3
          spacing: 3

          Mono {
            text: modelData.value === null ? "—"
              : (modelData.value > 0 ? Math.round(modelData.value) + " MB" : "off")
            font.pixelSize: 15
            color: index === 2 ? Theme.accent : Theme.ink
          }
          Label {
            text: modelData.label
            font.pixelSize: 11
            color: Theme.white(0.45)
          }
        }
      }
    }
    Tip {
      visible: memoryHover.hovered
      text: "Resident memory. mpv starts with the first song and holds the audio buffers; the popup runs inside the Omarchy shell."
    }
    HoverHandler { id: memoryHover }
  }
}
