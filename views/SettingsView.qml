import QtQuick
import "settings"

// Settings: sleep timer, sound, interface, playback, memory and the YouTube Music account.
Column {
  id: view
  required property var app
  property alias headersField: account.headersField
  visible: app.page === null && app.tab === "settings"
  x: 18
  width: parent.width - 36
  topPadding: 18
  bottomPadding: 20
  spacing: 10

  SleepTimer { app: view.app }
  Equalizer { app: view.app }
  VolumeBoost { app: view.app }
  AutoPause { app: view.app }
  LyricsSource { app: view.app }
  TerminalInterface { app: view.app }
  Playback { app: view.app }
  MemoryUsage { app: view.app }
  Account {
    id: account
    app: view.app
  }
}
