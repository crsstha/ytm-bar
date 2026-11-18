import QtQuick
import "."
import QtQuick.Effects
import "../js/Format.js" as Format

// Cover art with rounded corners; a gradient in the song's own hue until
// (or instead of) the image.
Item {
  id: art
  property string source: ""
  property string seed: ""
  property real radius: 8
  // Liked Music: a heart on the accent instead of YouTube's thumbs-up art;
  // `glyph` puts any icon on that tile (mood and genre pages).
  property bool liked: false
  property string glyph: ""
  readonly property string tileIcon: liked ? "likeFill" : glyph
  readonly property real hue: Format.hueOf(seed)

  Rectangle {
    anchors.fill: parent
    radius: art.radius
    gradient: Gradient {
      GradientStop { position: 0; color: Qt.hsla(art.hue, 0.35, 0.42, 1) }
      GradientStop { position: 1; color: Qt.hsla(art.hue, 0.3, 0.14, 1) }
    }
  }
  Image {
    id: artImage
    anchors.fill: parent
    visible: false
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
    sourceSize.width: art.width * 2
    sourceSize.height: art.height * 2
    source: art.tileIcon !== "" ? "" : art.source
  }
  Rectangle {
    visible: art.tileIcon !== ""
    anchors.fill: parent
    radius: art.radius
    gradient: Gradient {
      orientation: Gradient.Vertical
      GradientStop { position: 0; color: Qt.lighter(Theme.accent, 1.05) }
      GradientStop { position: 1; color: Qt.darker(Theme.accent, 2.4) }
    }

    Icon {
      anchors.centerIn: parent
      name: art.tileIcon
      size: parent.width * 0.42
      stroke: art.liked ? 2 : 1.6
      color: "#ffffff"
    }
  }
  Item {
    id: artMask
    anchors.fill: parent
    layer.enabled: true
    visible: false
    Rectangle { anchors.fill: parent; radius: art.radius }
  }
  MultiEffect {
    anchors.fill: parent
    opacity: artImage.status === Image.Ready ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    source: artImage
    maskEnabled: true
    maskSource: artMask
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1.0
  }
  Rectangle {
    anchors.fill: parent
    radius: art.radius
    color: "transparent"
    border.width: 1
    border.color: Theme.white(0.1)
  }
}
