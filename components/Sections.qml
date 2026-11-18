import QtQuick

// Titled sections of rows (search results, home, library, a page).
Column {
  id: list
  required property var app
  property var sections: []
  property var context: null
  width: parent ? parent.width : 0
  spacing: 8

  Repeater {
    model: list.sections
    delegate: Column {
      id: section
      required property var modelData
      width: list.width
      spacing: 1

      SectionHeader {
        leftPadding: 10
        topPadding: 8
        bottomPadding: 6
        text: section.modelData.title
      }
      Repeater {
        model: section.modelData.items
        delegate: EntryRow {
          app: list.app
          context: list.context
          large: section.modelData.title === "Top result"
        }
      }
    }
  }
}
