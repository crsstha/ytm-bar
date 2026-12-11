import QtQuick
import "."
import qs.Ui

// Naming a new playlist: a field and a Create button.
Row {
  id: newField
  required property var app
  property bool withSong: false
  spacing: 8

  TextField {
    id: nameField
    width: newField.width - createPill.width - newField.spacing
    height: 32
    leftPadding: 12
    rightPadding: 12
    placeholderText: newField.withSong ? "New playlist with this song" : "New playlist name"
    placeholderTextColor: Theme.white(0.38)
    color: "#ffffff"
    foreground: "#ffffff"
    accent: Theme.accent
    font.family: Theme.sansFont
    font.pixelSize: 12
    background: Rectangle {
      radius: 10
      color: Theme.white(0.06)
      border.width: 1
      border.color: nameField.activeFocus ? Theme.white(0.18) : Theme.white(0.08)
    }
    onAccepted: createPill.clicked()
    // Saved's field opens empty and ready to type in.
    onVisibleChanged: if (visible && !newField.withSong) forceActiveFocus()
  }
  Pill {
    id: createPill
    text: "Create"
    primary: nameField.text.trim() !== ""
    onClicked: {
      if (nameField.text.trim() === "") return
      app.createPlaylist(nameField.text.trim(), newField.withSong, function(ok) { if (ok) nameField.text = "" })
    }
  }
}
