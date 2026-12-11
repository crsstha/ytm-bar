import QtQuick
import qs.Ui
import "../components"
import "../js/Format.js" as Format

// Search.
Column {
  id: view
  required property var app
  // Panel.qml types into and focuses it (IPC search, a recent search).
  property alias field: searchField
  visible: app.page === null && app.tab === "search"
  width: parent.width

  Item {
    width: parent.width
    height: 14 + 40

    TextField {
      id: searchField
      x: 12
      y: 14
      width: parent.width - 24
      height: 40
      leftPadding: 36
      rightPadding: 12
      placeholderText: "Search YouTube Music"
      placeholderTextColor: Theme.white(0.38)
      color: "#ffffff"
      foreground: "#ffffff"
      accent: Theme.accent
      font.family: Theme.sansFont
      font.pixelSize: 13
      background: Rectangle {
        radius: 12
        color: Theme.white(0.06)
        border.width: 1
        border.color: searchField.activeFocus ? Theme.white(0.18) : Theme.white(0.08)
      }
      onTextEdited: {
        app.searchQuery = text
        if (!app.searchActive) app.clearSearch()
        else app.searchSoon()
      }
      onAccepted: {
        app.runSearch()
        app.rememberSearch()
      }
      Keys.onEscapePressed: function(event) {
        if (text !== "") app.clearSearch()
        else app.close()
        event.accepted = true
      }

      Icon {
        x: 13
        anchors.verticalCenter: parent.verticalCenter
        name: "search"
        size: 14
        stroke: 2.2
        color: Theme.white(0.45)
      }
    }
  }
  Flow {
    x: 12
    topPadding: 10
    width: parent.width - 24
    spacing: 6

    Repeater {
      model: app.filters
      delegate: Chip {
        required property var modelData
        text: modelData.label
        selected: app.searchFilter === modelData.value
        onClicked: app.setFilter(modelData.value)
      }
    }
  }
  Skeleton {
    visible: app.searchActive && app.searching && app.searchSections.length === 0
    topPadding: 18
  }
  Note {
    visible: app.searchActive && !app.searching && (app.searchError !== "" || app.searchSections.length === 0)
    text: app.searchError !== "" ? app.searchError : "No results for “" + app.searchQuery.trim() + "”"
  }
  Item { width: 1; height: 10 }
  Sections {
    app: view.app
    x: 8
    width: parent.width - 16
    visible: app.searchActive
    sections: app.searchSections
    opacity: app.searching ? 0.45 : 1
    Behavior on opacity { NumberAnimation { duration: 160 } }
  }

  // Nothing typed yet: recent searches, then moods and genres.
  Column {
    visible: !app.searchActive
    x: 18
    width: parent.width - 36
    topPadding: 10
    spacing: 10

    Item {
      visible: app.recentSearches.length > 0
      width: parent.width
      height: recentHeader.implicitHeight

      SectionHeader { id: recentHeader; text: "Recent" }
      Label {
        anchors.right: parent.right
        anchors.baseline: recentHeader.baseline
        text: "Clear"
        font.pixelSize: 11
        color: clearRecentArea.containsMouse ? "#ffffff" : Theme.white(0.4)

        MouseArea {
          id: clearRecentArea
          anchors.fill: parent
          anchors.margins: -6
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: app.call("recentclear", [], function(result) { app.recentSearches = [] })
        }
      }
    }
    Flow {
      visible: app.recentSearches.length > 0
      width: parent.width
      spacing: 6

      Repeater {
        model: app.recentSearches
        delegate: Chip {
          required property var modelData
          text: modelData
          onClicked: app.searchFor(modelData)
        }
      }
    }
    Item { visible: app.recentSearches.length > 0; width: 1; height: 4 }

    Repeater {
      model: app.browseSections
      delegate: Column {
        id: browseSection
        required property var modelData
        width: parent.width
        spacing: 10
        bottomPadding: 8

        SectionHeader { text: browseSection.modelData.title }
        Grid {
          columns: 2
          columnSpacing: 8
          rowSpacing: 8
          width: parent.width

          Repeater {
            model: browseSection.modelData.items
            // A glass tile like the rest of the card; the accent shows on hover.
            delegate: Rectangle {
              id: tile
              required property var modelData
              width: (browseSection.width - 8) / 2
              height: 44
              radius: 12
              scale: tileArea.pressed ? 0.97 : 1
              color: tileArea.containsMouse ? Theme.white(0.08) : Theme.white(0.04)
              border.width: 1
              border.color: tileArea.containsMouse ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.55)
                                                   : Theme.white(0.08)

              Behavior on color { ColorAnimation { duration: 120 } }
              Behavior on border.color { ColorAnimation { duration: 120 } }

              Icon {
                id: tileIcon
                anchors.left: parent.left
                anchors.leftMargin: 13
                anchors.verticalCenter: parent.verticalCenter
                name: Format.moodIcon(tile.modelData.title)
                size: 15
                stroke: 1.8
                color: tileArea.containsMouse ? Theme.accent : Theme.white(0.5)
              }
              Label {
                anchors.left: tileIcon.right
                anchors.leftMargin: 10
                anchors.right: tileChevron.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: tile.modelData.title
                weight: Font.Medium
                font.pixelSize: 13
                color: tileArea.containsMouse ? "#ffffff" : Theme.white(0.85)
              }
              Icon {
                id: tileChevron
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                name: "chevron"
                size: 12
                color: tileArea.containsMouse ? Theme.accent : Theme.white(0.3)
              }
              MouseArea {
                id: tileArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: app.openPage({ type: "mood", id: tile.modelData.id, title: tile.modelData.title,
                                           subtitle: "Playlists", image: "" })
              }
            }
          }
        }
      }
    }
    // Tiles still on their way.
    Grid {
      visible: app.browseLoading && app.browseSections.length === 0
      columns: 2
      columnSpacing: 8
      rowSpacing: 8
      width: parent.width

      SequentialAnimation on opacity {
        running: parent.visible
        loops: Animation.Infinite
        NumberAnimation { from: 0.45; to: 1; duration: 700; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1; to: 0.45; duration: 700; easing.type: Easing.InOutSine }
      }
      Repeater {
        model: 8
        delegate: Rectangle {
          width: (parent.width - 8) / 2
          height: 44
          radius: 12
          color: Theme.white(0.06)
        }
      }
    }
  }
  Item { width: 1; height: 10 }
}
