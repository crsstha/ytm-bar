import QtQuick
import "."

Label {
  width: parent ? parent.width : 0
  topPadding: 22
  bottomPadding: 22
  horizontalAlignment: Text.AlignHCenter
  wrapMode: Text.Wrap
  elide: Text.ElideNone
  color: Theme.white(0.45)
}
