import QtQuick
import "../../components"

// Up next (or the lyrics, with the mic on), in a darker well along the bottom of the card.
Rectangle {
  id: view
  required property var app
  width: parent.width
  height: queueColumn.implicitHeight
  color: Qt.rgba(0, 0, 0, 0.18)
  bottomLeftRadius: Theme.cardRadius - 1
  bottomRightRadius: Theme.cardRadius - 1

  Rectangle {
    width: parent.width
    height: 1
    color: Theme.white(0.07)
  }
  Column {
    id: queueColumn
    width: parent.width
    topPadding: 14
    bottomPadding: 8

    Item {
      x: 18
      width: parent.width - 36
      height: upNext.implicitHeight + 8

      SectionHeader { id: upNext; text: app.lyricsShown ? "Lyrics" : "Up next" }
      Mono {
        visible: !app.lyricsShown
        anchors.right: lyricsToggle.left
        anchors.rightMargin: 6
        anchors.baseline: upNext.baseline
        text: app.player.queueCount + (app.player.queueCount === 1 ? " track" : " tracks")
        color: Theme.white(0.35)
      }
      // Lyrics in place of Up next.
      IconButton {
        id: lyricsToggle
        anchors.right: queueMode.visible ? queueMode.left : parent.right
        anchors.rightMargin: queueMode.visible ? 2 : -8
        anchors.verticalCenter: upNext.verticalCenter
        width: 26
        height: 26
        iconSize: 14
        icon: "lyrics"
        tip: app.lyricsShown ? "Back to Up next" : "Lyrics"
        iconColor: app.lyricsShown ? Theme.accent : (lyricsHover.hovered ? "#ffffff" : Theme.white(0.45))
        HoverHandler { id: lyricsHover }
        onClicked: app.lyricsShown = !app.lyricsShown
      }
      // Covers or the list (where songs can be moved and removed).
      IconButton {
        id: queueMode
        visible: !app.lyricsShown
        anchors.right: parent.right
        anchors.rightMargin: -8
        anchors.verticalCenter: upNext.verticalCenter
        width: 26
        height: 26
        iconSize: 14
        icon: app.queueAsList ? "grid" : "list"
        tip: app.queueAsList ? "Show as covers" : "Show as a list (reorder, remove)"
        iconColor: queueModeHover.hovered ? "#ffffff" : Theme.white(0.45)
        HoverHandler { id: queueModeHover }
        onClicked: app.queueAsList = !app.queueAsList
      }
    }
    ListView {
      id: coverRow
      visible: !app.lyricsShown && !app.queueAsList && count > 0
      x: 18
      width: parent.width - 18
      height: visible ? 136 : 0
      orientation: ListView.Horizontal
      spacing: 12
      clip: true
      rightMargin: 18
      boundsBehavior: Flickable.StopAtBounds
      model: app.player.queue.filter(function(item) { return !item.current })
      delegate: Item {
        id: coverCard
        required property var modelData
        width: 92
        height: 136
        scale: coverCardArea.pressed ? 0.96 : 1

        Art {
          width: 92
          height: 92
          radius: 14
          source: coverCard.modelData.image || ""
          seed: coverCard.modelData.title
          opacity: coverCardArea.containsMouse ? 1 : 0.9
        }
        Label {
          y: 100
          width: parent.width
          text: coverCard.modelData.title
          font.pixelSize: 12
          weight: Font.Medium
          color: coverCardArea.containsMouse ? "#ffffff" : Theme.white(0.9)
        }
        Label {
          y: 117
          width: parent.width
          text: coverCard.modelData.artist || ""
          font.pixelSize: 11
          color: Theme.white(0.45)
        }
        MouseArea {
          id: coverCardArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: app.action("jump", [coverCard.modelData.index])
        }
        Tip {
          visible: coverCardArea.containsMouse
          text: coverCard.modelData.title + (coverCard.modelData.artist ? " — " + coverCard.modelData.artist : "")
        }
      }
    }
    Flickable {
      visible: !app.lyricsShown && app.queueAsList
      x: 8
      width: parent.width - 16
      height: visible ? Math.min(queueList.implicitHeight, app.queueRows * 53) : 0
      contentHeight: queueList.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      interactive: contentHeight > height && app.dragFrom < 0

      Column {
        id: queueList
        width: parent.width
        spacing: 1

        Repeater {
          model: app.player.queue.map(function(item) {
            return { type: "queue", id: String(item.index), index: item.index, title: item.title,
                     subtitle: item.artist, length: item.length, image: item.image || "", current: item.current }
          })
          delegate: EntryRow { app: view.app }
        }
      }
    }
    Note {
      visible: !app.lyricsShown && app.player.queue.length === 0
      text: "Queue is empty"
    }
    Lyrics {
      visible: app.lyricsShown
      app: view.app
    }
  }
}
