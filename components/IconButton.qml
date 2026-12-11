import QtQuick
import "."

// A borderless icon button that lights up on hover; `tip` names it on hover.
// While `busy`, the icon breathes (fades and eases smaller) and clicks are ignored.
Rectangle {
  id: iconButton
  property string icon: ""
  property bool busy: false
  property string tip: ""
  property real iconSize: 16
  property color iconColor: Theme.white(0.55)
  signal clicked()
  width: 32
  height: 32
  radius: 10
  color: iconArea.containsMouse ? Theme.white(0.08) : "transparent"

  Icon {
    id: buttonIcon
    anchors.centerIn: parent
    name: iconButton.icon
    size: iconButton.iconSize
    color: iconButton.iconColor
  }
  SequentialAnimation {
    running: iconButton.busy && iconButton.visible
    loops: Animation.Infinite
    onStopped: { buttonIcon.opacity = 1; buttonIcon.scale = 1 }
    ParallelAnimation {
      NumberAnimation { target: buttonIcon; property: "opacity"; to: 0.35; duration: 550; easing.type: Easing.InOutSine }
      NumberAnimation { target: buttonIcon; property: "scale"; to: 0.86; duration: 550; easing.type: Easing.InOutSine }
    }
    ParallelAnimation {
      NumberAnimation { target: buttonIcon; property: "opacity"; to: 1; duration: 550; easing.type: Easing.InOutSine }
      NumberAnimation { target: buttonIcon; property: "scale"; to: 1; duration: 550; easing.type: Easing.InOutSine }
    }
  }
  MouseArea {
    id: iconArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: if (!iconButton.busy) iconButton.clicked()
  }
  Tip {
    visible: iconButton.tip !== "" && iconArea.containsMouse
    text: iconButton.tip
  }
}
