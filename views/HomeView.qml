import QtQuick
import "../components"

// Home.
Column {
  id: view
  required property var app
  visible: app.page === null && app.tab === "home"
  width: parent.width

  Skeleton {
    visible: app.homeLoading && app.homeSections.length === 0
    topPadding: 18
    large: true
    rows: 6
  }
  Note {
    visible: !app.homeLoading && app.homeError !== ""
    text: app.homeError
  }
  Item { width: 1; height: 10 }
  Sections {
    app: view.app
    x: 8
    width: parent.width - 16
    sections: app.homeSections
  }
  Item { width: 1; height: 10 }
}
