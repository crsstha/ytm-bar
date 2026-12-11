import QtQuick
import "../../components"

// Add to playlist: your playlists, or a new one with this song.
Column {
  id: view
  required property var app
  visible: app.addToOpen
  x: 18
  width: parent.width - 36
  topPadding: 14
  spacing: 6

  Rectangle {
    width: parent.width
    height: addToColumn.implicitHeight + 16
    radius: 12
    color: Theme.white(0.04)
    border.width: 1
    border.color: Theme.white(0.08)

    Column {
      id: addToColumn
      x: 8
      y: 8
      width: parent.width - 16
      spacing: 2

      Label {
        leftPadding: 4
        bottomPadding: 4
        text: app.playlistsLoading ? "Loading your playlists…"
          : (app.playlists.length ? "Add to playlist" : "No playlists yet — make one:")
        font.pixelSize: 11
        weight: Font.DemiBold
        color: Theme.white(0.45)
      }
      Flickable {
        width: parent.width
        height: Math.min(playlistColumn.implicitHeight, 4 * 34)
        contentHeight: playlistColumn.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
          id: playlistColumn
          width: parent.width

          Repeater {
            model: app.playlists
            delegate: Rectangle {
              id: playlistRow
              required property var modelData
              width: playlistColumn.width
              height: 34
              radius: 8
              color: playlistArea.containsMouse ? Theme.white(0.08) : "transparent"

              Art {
                x: 4
                anchors.verticalCenter: parent.verticalCenter
                width: 26
                height: 26
                radius: 6
                source: playlistRow.modelData.image || ""
                seed: playlistRow.modelData.title
              }
              Label {
                x: 40
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 48
                text: playlistRow.modelData.title
                font.pixelSize: 13
              }
              MouseArea {
                id: playlistArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: app.addTo(playlistRow.modelData)
              }
            }
          }
        }
      }
      Item { width: 1; height: 4 }
      NewPlaylistField {
        app: view.app
        width: parent.width
        withSong: true
      }
    }
  }
}
