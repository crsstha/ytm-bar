import QtQuick
import "../../components"

// Playback: the codec, live bitrate and sample rate mpv is decoding (ytm-bar stats).
Column {
  id: view
  required property var app
  readonly property var audio: app.stats ? app.stats.audio : null
  width: parent ? parent.width : 0
  spacing: 10
  Item { width: 1; height: 10 }
  SectionHeader { text: "Playback" }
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
          { label: "Codec", value: view.audio ? view.audio.codec.charAt(0).toUpperCase() + view.audio.codec.slice(1) : null },
          { label: "Bitrate", value: view.audio && view.audio.kbps ? view.audio.kbps + " kbps" : null },
          { label: "Sample rate", value: view.audio && view.audio.khz ? view.audio.khz + " kHz" : null }
        ]
        delegate: Column {
          required property var modelData
          required property int index
          width: (parent.width) / 3
          spacing: 3

          Mono {
            text: modelData.value === null ? "—" : modelData.value
            font.pixelSize: 15
            color: index === 1 ? Theme.accent : Theme.ink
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
      visible: playbackHover.hovered
      text: "The live rate mpv is decoding. Opus is variable, so it moves. YouTube picks the stream: the best audio it offers."
    }
    HoverHandler { id: playbackHover }
  }
}
