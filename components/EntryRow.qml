import QtQuick
import "."

// One row: a song, video, album, artist, playlist or queue item.
Rectangle {
  id: row
  required property var app
  required property var modelData
  property var context: null
  property bool large: false
  readonly property bool playable: modelData.type === "song" || modelData.type === "video"
  readonly property bool timed: playable || modelData.type === "queue"
  readonly property bool current: modelData.type === "queue" ? modelData.current === true
    : playable && app.song !== null && app.song.videoId === modelData.id
  // Queued songs after the current one can be moved, sent up next or removed.
  readonly property bool editable: modelData.type === "queue" && !current
  readonly property bool showActions: editable && hover.hovered && app.dragFrom < 0
  width: parent ? parent.width : 0
  height: rowArt.height + 12
  radius: 12
  opacity: editable && app.dragFrom === modelData.index ? 0.4 : 1
  color: modelData.type === "queue" && current ? Theme.white(0.07)
    : (hover.hovered && app.dragFrom < 0 ? Theme.white(0.06) : "transparent")

  HoverHandler { id: hover }
  MouseArea {
    anchors.fill: parent
    preventStealing: true
    cursorShape: !row.editable ? (row.current ? Qt.ArrowCursor : Qt.PointingHandCursor)
      : (app.dragFrom >= 0 ? Qt.ClosedHandCursor : Qt.OpenHandCursor)
    property real pressY: 0
    property bool dragged: false
    onPressed: function(mouse) {
      pressY = mouse.y
      dragged = false
    }
    // Drag a queued song up or down; the amber line shows where it lands.
    onPositionChanged: function(mouse) {
      if (!row.editable || !pressed) return
      var dy = mouse.y - pressY
      if (!dragged && Math.abs(dy) < 6) return
      dragged = true
      var queue = app.player.queue
      var first = queue.length > 0 ? queue[0].index + 1 : 0
      var last = queue.length > 0 ? queue[queue.length - 1].index : 0
      app.dragFrom = row.modelData.index
      app.dragOver = Math.max(first, Math.min(last, row.modelData.index + Math.round(dy / (row.height + 1))))
    }
    onReleased: {
      if (dragged) {
        if (app.dragOver >= 0 && app.dragOver !== app.dragFrom)
          app.action("move", [String(app.dragFrom), String(app.dragOver)])
        app.dragFrom = -1
        app.dragOver = -1
      }
    }
    onCanceled: {
      app.dragFrom = -1
      app.dragOver = -1
    }
    onClicked: if (!dragged) app.activate(row.modelData, row.context)
  }
  Rectangle {
    visible: row.editable && app.dragOver === row.modelData.index && app.dragFrom !== row.modelData.index
    width: parent.width
    height: 2
    radius: 1
    color: Theme.accent
  }
  Art {
    id: rowArt
    anchors.left: parent.left
    anchors.leftMargin: 6
    anchors.verticalCenter: parent.verticalCenter
    width: row.large ? 56 : 40
    height: width
    radius: row.modelData.type === "artist" ? width / 2 : (row.large ? 10 : 8)
    source: row.modelData.image || ""
    seed: row.modelData.title
    liked: row.modelData.liked === true
  }
  Column {
    anchors.left: rowArt.right
    anchors.leftMargin: 12
    anchors.right: trailing.left
    anchors.rightMargin: 10
    anchors.verticalCenter: parent.verticalCenter
    spacing: 1

    Label {
      width: parent.width
      text: row.modelData.title
      font.pixelSize: row.large ? 15 : 13
      weight: row.large ? Font.DemiBold : Font.Medium
      color: row.current ? Theme.accent : Theme.white(0.92)
    }
    Label {
      width: parent.width
      visible: text !== ""
      text: row.modelData.subtitle || ""
      font.pixelSize: 12
      color: Theme.white(0.45)
    }
  }
  // Length (or "play next" while hovered) for songs; a chevron for things that open.
  Item {
    id: trailing
    anchors.right: parent.right
    anchors.rightMargin: 8
    anchors.verticalCenter: parent.verticalCenter
    width: Math.max(lengthText.implicitWidth, 28)
    height: 28

    Mono {
      id: lengthText
      anchors.right: parent.right
      anchors.rightMargin: 4
      anchors.verticalCenter: parent.verticalCenter
      visible: row.timed && !row.current && !nextButton.visible && !row.showActions
      text: row.modelData.length || ""
      color: Theme.white(0.4)
    }
    // The song playing: three bars bouncing in the accent, still when paused.
    Row {
      anchors.right: parent.right
      anchors.rightMargin: 8
      anchors.verticalCenter: parent.verticalCenter
      visible: row.timed && row.current && !nextButton.visible
      spacing: 2

      Repeater {
        model: [0, 350, 600]
        delegate: Rectangle {
          id: eqBar
          required property int modelData
          width: 3
          height: 14
          radius: 1
          color: Theme.accent
          property real level: 1
          transform: Scale { origin.y: eqBar.height / 2; yScale: eqBar.level }
          SequentialAnimation on level {
            running: eqBar.visible && row.app.opened
            paused: running && !row.app.playing
            loops: Animation.Infinite
            PauseAnimation { duration: 800 - eqBar.modelData }
            SequentialAnimation {
              loops: Animation.Infinite
              NumberAnimation { to: 0.3; duration: 400; easing.type: Easing.InOutSine }
              NumberAnimation { to: 1; duration: 400; easing.type: Easing.InOutSine }
            }
          }
        }
      }
    }
    Icon {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      visible: !row.timed
      name: "chevron"
      size: 14
      stroke: 2.2
      color: Theme.white(0.35)
    }
    IconButton {
      id: nextButton
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      width: 28
      height: 28
      radius: 8
      visible: row.playable && hover.hovered
      icon: "playNext"
      tip: "Play next"
      iconSize: 15
      iconColor: Theme.ink
      onClicked: app.action("add", [row.modelData.id])
    }
  }
  Row {
    anchors.right: parent.right
    anchors.rightMargin: 6
    anchors.verticalCenter: parent.verticalCenter
    visible: row.showActions
    spacing: 2

    IconButton {
      width: 28
      height: 28
      radius: 8
      color: hovered ? Theme.white(0.14) : Theme.white(0.06)
      readonly property bool hovered: upHover.hovered
      HoverHandler { id: upHover }
      icon: "up"
      tip: "Play next"
      iconSize: 13
      iconColor: upHover.hovered ? "#ffffff" : Theme.white(0.8)
      onClicked: app.action("playnext", [String(row.modelData.index)])
    }
    IconButton {
      width: 28
      height: 28
      radius: 8
      color: removeHover.hovered ? Qt.rgba(1, 90 / 255, 90 / 255, 0.22) : Theme.white(0.06)
      HoverHandler { id: removeHover }
      icon: "close"
      tip: "Remove from queue"
      iconSize: 13
      iconColor: removeHover.hovered ? "#ffffff" : Theme.white(0.8)
      onClicked: app.action("remove", [String(row.modelData.index)])
    }
  }
}
