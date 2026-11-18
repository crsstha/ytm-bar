import QtQuick
import "../components"

// Library.
Column {
  id: view
  required property var app
  visible: app.page === null && app.tab === "library"
  width: parent.width

  Note {
    visible: !app.player.loggedIn
    bottomPadding: 12
    text: "Log in to see your playlists, albums and artists."
  }
  Item {
    visible: !app.player.loggedIn
    width: parent.width
    height: 32 + 24

    Pill {
      anchors.horizontalCenter: parent.horizontalCenter
      text: "Log in"
      icon: "account"
      primary: true
      onClicked: app.setTab("settings")
    }
  }
  Skeleton {
    visible: app.player.loggedIn && app.libraryLoading && app.librarySections.length === 0
    topPadding: 18
    large: true
    rows: 4
  }
  Note {
    visible: app.player.loggedIn && !app.libraryLoading && app.libraryError !== ""
    text: app.libraryError
  }
  Item {
    visible: app.player.loggedIn
    x: 18
    width: parent.width - 36
    height: 14 + 32

    Pill {
      visible: !app.newPlaylistOpen
      y: 14
      text: "New playlist"
      icon: "playlistAdd"
      onClicked: app.newPlaylistOpen = true
    }
    NewPlaylistField {
      app: view.app
      visible: app.newPlaylistOpen
      y: 14
      width: parent.width
    }
  }
  Item { width: 1; height: 10 }
  Sections {
    app: view.app
    x: 8
    width: parent.width - 16
    visible: app.player.loggedIn
    sections: app.librarySections
  }
  Item { width: 1; height: 10 }
}
