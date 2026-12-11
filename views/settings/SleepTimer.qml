import QtQuick
import qs.Ui
import "../../components"

// Sleep timer: the presets, or Custom for any length (45, 90m, 1h30, 1:30).
Column {
  id: view
  required property var app
  // A minutes timer that isn't one of the presets: Custom is lit, showing it.
  readonly property bool customActive: !!app.player.sleep && app.player.sleep.mode === "min"
    && !app.sleepOptions.some(function(o) { return o.value === String(app.player.sleep.minutes) })
  property bool editing: false
  width: parent ? parent.width : 0
  spacing: 10

  // "45", "45m", "1h", "1h30", "1h 30m", "1:30" -> minutes; 0 if it isn't one.
  function parseMinutes(text) {
    var t = text.trim().toLowerCase().replace(/\s+/g, "")
    var m = t.match(/^(\d+):(\d{1,2})$/)
    if (m) return parseInt(m[1]) * 60 + parseInt(m[2])
    m = t.match(/^(?:(\d+)h)?(?:(\d+)m?(?:in)?)?$/)
    if (!m || (m[1] === undefined && m[2] === undefined)) return 0
    return (m[1] ? parseInt(m[1]) * 60 : 0) + (m[2] ? parseInt(m[2]) : 0)
  }
  function label(minutes) {
    var h = Math.floor(minutes / 60), m = minutes % 60
    return h === 0 ? m + " min" : m === 0 ? h + " hr" : h + " hr " + m + " min"
  }
  function setCustom() {
    var minutes = parseMinutes(customField.text)
    if (minutes <= 0) return
    app.action("sleep", [String(minutes)])
    customField.text = ""
    view.editing = false
  }

  Item {
    width: parent.width
    height: sleepHeader.implicitHeight

    SectionHeader { id: sleepHeader; text: "Sleep timer" }
    Mono {
      anchors.right: parent.right
      anchors.baseline: sleepHeader.baseline
      text: !app.player.sleep ? "" : (app.player.sleep.mode === "end" ? "Stops after this song" : "Pauses in " + app.sleepLabel)
      color: Theme.accent
    }
  }
  Flow {
    width: parent.width
    spacing: 6

    Repeater {
      model: app.sleepOptions
      delegate: Rectangle {
        id: sleepOption
        required property var modelData
        readonly property bool active: app.sleepSelected(modelData.value)
        width: sleepOptionLabel.implicitWidth + 24
        height: 32
        radius: 16
        color: active ? Theme.accent : Theme.white(0.04)
        border.width: 1
        border.color: active ? Theme.accent : (sleepOptionArea.containsMouse ? Theme.white(0.3) : Theme.white(0.1))

        Label {
          id: sleepOptionLabel
          anchors.centerIn: parent
          text: sleepOption.modelData.label
          font.pixelSize: 12
          weight: Font.Medium
          color: sleepOption.active ? "#111111" : Theme.white(0.8)
        }
        MouseArea {
          id: sleepOptionArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: {
            view.editing = false
            app.action("sleep", [sleepOption.modelData.value])
          }
        }
      }
    }
    // Custom: opens the field below; lit with its length while one runs.
    Rectangle {
      id: customOption
      readonly property bool active: view.customActive
      width: customLabel.implicitWidth + 24
      height: 32
      radius: 16
      color: active ? Theme.accent : (view.editing ? Theme.white(0.1) : Theme.white(0.04))
      border.width: 1
      border.color: active ? Theme.accent : (customArea.containsMouse || view.editing ? Theme.white(0.3) : Theme.white(0.1))

      Label {
        id: customLabel
        anchors.centerIn: parent
        text: customOption.active ? view.label(app.player.sleep.minutes) : "Custom"
        font.pixelSize: 12
        weight: Font.Medium
        color: customOption.active ? "#111111" : Theme.white(0.8)
      }
      MouseArea {
        id: customArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: view.editing = !view.editing
      }
    }
  }
  Row {
    visible: view.editing
    width: parent.width
    spacing: 8

    TextField {
      id: customField
      readonly property int minutes: view.parseMinutes(text)
      width: parent.width - setPill.width - parent.spacing
      height: 32
      leftPadding: 12
      rightPadding: 12
      placeholderText: "Minutes, or 1h30"
      placeholderTextColor: Theme.white(0.38)
      color: "#ffffff"
      foreground: "#ffffff"
      accent: Theme.accent
      font.family: Theme.sansFont
      font.pixelSize: 12
      background: Rectangle {
        radius: 10
        color: Theme.white(0.06)
        border.width: 1
        border.color: customField.text !== "" && customField.minutes <= 0 ? Qt.rgba(1, 90 / 255, 90 / 255, 0.5)
          : customField.activeFocus ? Theme.white(0.18) : Theme.white(0.08)
      }
      onAccepted: view.setCustom()
      onVisibleChanged: if (visible) forceActiveFocus()
    }
    Pill {
      id: setPill
      text: customField.minutes > 0 ? "Set " + view.label(customField.minutes) : "Set"
      primary: customField.minutes > 0
      onClicked: view.setCustom()
    }
  }
}
