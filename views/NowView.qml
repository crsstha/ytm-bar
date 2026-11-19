import QtQuick
import "../components"
import "now"

// Playing: the player and the queue.
Column {
  id: view
  required property var app
  width: parent ? parent.width : 0

  Note {
    visible: !view.app.compact && view.app.page === null && view.app.tab === "now" && view.app.status === "idle"
    text: "Nothing playing — find something in Search or For you."
  }
  Column {
    visible: !view.app.compact && view.app.page === null && view.app.tab === "now" && view.app.status === "ok" && view.app.song !== null
    width: parent.width

    NowHeader { app: view.app }
    AddToPlaylist { app: view.app }
    Progress { app: view.app }
    Controls { app: view.app }
    VolumeRow { app: view.app }
    UpNext { app: view.app }
  }
}
