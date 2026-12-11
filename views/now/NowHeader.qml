import QtQuick
import "../../components"

// Cover, title, add to playlist, lyrics, like / dislike.
Item {
  id: view
  required property var app
  width: parent.width
  height: 18 + 76

  Art {
    id: cover
    x: 18
    y: 18
    width: 76
    height: 76
    radius: 14
    source: app.song && app.song.imageSrc ? app.song.imageSrc : ""
    seed: app.song ? app.song.title : ""

    // Click the cover for the mini player.
    MouseArea {
      id: coverArea
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: app.enterMini()
    }
    Tip {
      visible: coverArea.containsMouse
      text: "Mini player"
    }
  }
  Column {
    anchors.left: cover.right
    anchors.leftMargin: 14
    anchors.right: rating.left
    anchors.rightMargin: 6
    anchors.verticalCenter: cover.verticalCenter
    spacing: 3

    Label {
      width: parent.width
      text: app.song ? app.song.title : ""
      font.pixelSize: 17
      weight: Font.DemiBold
      font.letterSpacing: -0.17
    }
    Label {
      width: parent.width
      text: app.song ? app.song.artist : ""
      color: Theme.white(0.7)
    }
    Label {
      width: parent.width
      visible: text !== ""
      text: app.song && app.song.album ? app.song.album : ""
      font.pixelSize: 12
      color: Theme.white(0.45)
    }
  }
  Row {
    id: rating
    anchors.right: parent.right
    anchors.rightMargin: 18
    anchors.verticalCenter: cover.verticalCenter
    spacing: 2

    IconButton {
      icon: "playlistAdd"
      tip: "Add to playlist"
      iconColor: app.addToOpen ? "#ffffff" : Theme.white(0.55)
      color: app.addToOpen ? Theme.white(0.12) : (addToHover.hovered ? Theme.white(0.08) : "transparent")
      HoverHandler { id: addToHover }
      onClicked: app.toggleAddTo()
    }
    IconButton {
      icon: "lyrics"
      tip: "Lyrics"
      onClicked: app.lyricsShown = true
    }
    IconButton {
      icon: "dislike"
      tip: app.player.like === "DISLIKE" ? "Disliked" : "Dislike and skip"
      iconColor: app.player.like === "DISLIKE" ? Theme.accent : Theme.white(0.55)
      busy: app.rating === "dislike"
      onClicked: app.action("dislike")
    }
    IconButton {
      icon: app.player.like === "LIKE" ? "likeFill" : "like"
      tip: app.player.like === "LIKE" ? "Liked — click to undo" : "Like"
      iconColor: app.player.like === "LIKE" ? Theme.accent : Theme.white(0.55)
      busy: app.rating === "like"
      onClicked: app.action("like")
    }
  }
}
