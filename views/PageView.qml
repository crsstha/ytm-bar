import QtQuick
import "../components"
import "../js/Format.js" as Format

// An album, artist or playlist page.
Column {
  id: view
  required property var app
  visible: app.page !== null
  width: parent.width

  Row {
    x: 18
    topPadding: 18
    width: parent.width - 36
    spacing: 14

    Art {
      id: pageArt
      width: 88
      height: 88
      radius: app.page && app.page.type === "artist" ? 44 : 14
      source: app.page ? app.page.image || "" : ""
      seed: app.page ? app.page.title : ""
      liked: app.page !== null && app.page.liked === true
      glyph: app.page && app.page.type === "mood" ? Format.moodIcon(app.page.title) : ""
    }
    Column {
      width: parent.width - pageArt.width - parent.spacing
      anchors.verticalCenter: parent.verticalCenter
      spacing: 4

      Label {
        width: parent.width
        wrapMode: Text.Wrap
        maximumLineCount: 2
        text: app.page ? app.page.title : ""
        font.pixelSize: 17
        weight: Font.DemiBold
        font.letterSpacing: -0.17
      }
      Label {
        width: parent.width
        text: app.page ? app.page.subtitle || "" : ""
        font.pixelSize: 12
        color: Theme.white(0.45)
      }
      Row {
        topPadding: 4
        spacing: 8

        Pill {
          text: "Back"
          icon: "back"
          onClicked: app.back()
        }
        Pill {
          visible: app.page !== null && !app.page.loading && !app.page.error && app.page.type !== "mood"
          text: "Play"
          icon: "playFill"
          primary: true
          onClicked: app.action("playall", [app.page.type, app.page.id])
        }
        // Someone else's playlist: save it to (or remove it from) your library.
        Pill {
          visible: app.page !== null && app.page.type === "playlist" && !app.page.loading
            && !app.page.error && !app.page.owned && app.player.loggedIn
          text: app.page && app.page.saved ? "Saved" : "Save"
          icon: app.page && app.page.saved ? "check" : "plus"
          onClicked: app.toggleSaved()
        }
      }
    }
  }
  Skeleton {
    visible: app.page !== null && app.page.loading
    rows: 6
  }
  Note {
    visible: app.page !== null && !app.page.loading && app.page.error !== ""
    text: app.page ? app.page.error : ""
  }
  Item { width: 1; height: 10 }
  Sections {
    app: view.app
    x: 8
    width: parent.width - 16
    sections: app.page ? app.page.sections : []
    context: app.page
  }
  Item { width: 1; height: 10 }
}
