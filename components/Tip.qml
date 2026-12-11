import QtQuick
import "."
import qs.Ui

// The shell's tooltip, in the card's dark glass and Geist.
PanelToolTip {
  panelBackground: Qt.rgba(14 / 255, 16 / 255, 20 / 255, 0.94)
  panelBorder: Theme.white(0.12)
  panelForeground: Theme.ink
  fontFamily: Theme.sansFont
  fontSize: 12
}
