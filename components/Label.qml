import QtQuick
import "."

Text {
  textFormat: Text.PlainText
  color: Theme.ink
  font.family: Theme.sansFont
  font.pixelSize: 13
  // Geist is a variable font: pass the weight as its axis too, or Qt draws
  // every weight as regular. Set `weight`, not font.weight.
  property int weight: Font.Normal
  font.weight: weight
  font.variableAxes: ({ "wght": weight })
  elide: Text.ElideRight
}
