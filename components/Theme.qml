pragma Singleton
import QtQuick
import qs.Commons
import "../js/Icons.js" as Icons

// The design's look, shared by every part of the popup. The card is
// see-through; Hyprland blurs what shows through (omarchy/bindings.lua).
QtObject {
  // The accent (and the glow) take the colour of the cover; the service works
  // it out (bin/ytm-bar cover_color), amber until then or without a song.
  // Panel.qml sets it from the song.
  readonly property color defaultAccent: "#f3c98b"
  property color accent: defaultAccent
  Behavior on accent { ColorAnimation { duration: 700; easing.type: Easing.InOutQuad } }
  readonly property color ink: "#f2f2f0"
  // See-through over Hyprland's blur; solid when the blur is off (Omarchy's
  // default), so what's behind doesn't show through sharp. Panel.qml sets it.
  property bool blurOn: true
  readonly property color cardTint: Qt.rgba(18 / 255, 20 / 255, 24 / 255, blurOn ? 0.62 : 1)
  readonly property color glow: Qt.rgba(accent.r, accent.g, accent.b, 0.24)
  readonly property int cardRadius: 22

  readonly property var icons: Icons.paths

  readonly property FontLoader geist: FontLoader { source: Qt.resolvedUrl("../fonts/Geist.ttf") }
  readonly property FontLoader geistMono: FontLoader { source: Qt.resolvedUrl("../fonts/GeistMono.ttf") }
  readonly property string sansFont: geist.status === FontLoader.Ready ? geist.name : Style.fontFamily
  readonly property string monoFont: geistMono.status === FontLoader.Ready ? geistMono.name : Style.fontFamily

  function white(alpha) { return Qt.rgba(1, 1, 1, alpha) }
}
