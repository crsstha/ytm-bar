import QtQuick
import "../../components"

// The YouTube Music account.
Column {
  id: view
  required property var app
  // Panel.qml reads the pasted headers when logging in.
  property alias headersField: headersEdit
  width: parent ? parent.width : 0
  spacing: 10
  Item { width: 1; height: 10 }
  SectionHeader { text: "Account" }

  // Logged in.
  Item {
    visible: app.account.loggedIn
    width: parent.width
    height: 44

    Art {
      id: accountPhoto
      width: 44
      height: 44
      radius: 22
      source: app.account.photo || ""
      seed: app.account.name || ""
    }
    Column {
      anchors.left: accountPhoto.right
      anchors.leftMargin: 12
      anchors.right: logoutButton.left
      anchors.rightMargin: 10
      anchors.verticalCenter: parent.verticalCenter
      spacing: 1

      Label {
        width: parent.width
        text: app.account.name || "Logged in"
        weight: Font.Medium
      }
      Label {
        width: parent.width
        visible: text !== ""
        text: app.account.handle || ""
        font.pixelSize: 12
        color: Theme.white(0.45)
      }
    }
    Pill {
      id: logoutButton
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      text: "Log out"
      icon: "logout"
      onClicked: app.logout()
    }
  }

  // Not logged in: sign in to Google in a browser window, or paste
  // request headers from the browser.
  Label {
    visible: !app.account.loggedIn
    width: parent.width
    wrapMode: Text.Wrap
    elide: Text.ElideNone
    lineHeight: 1.2
    font.pixelSize: 12
    color: Theme.white(0.7)
    text: app.signinFinishing
      ? "Finishing sign-in… the window closes in a moment."
      : app.signingIn
      ? "Sign in to Google in the small window that opened. It closes by itself once you're in."
      : "Log in to like songs and see Saved and a personal For you. Search and playback work without it."
  }
  Row {
    visible: !app.account.loggedIn
    spacing: 8
    Pill {
      text: app.signinFinishing ? "Finishing sign-in…" : (app.signingIn ? "Waiting for Google…" : "Sign in with Google")
      icon: "account"
      primary: true
      onClicked: if (!app.signingIn) app.signin()
    }
    Pill {
      text: app.showHeaderLogin ? "Hide headers" : "Paste headers"
      onClicked: app.showHeaderLogin = !app.showHeaderLogin
    }
  }
  Label {
    visible: !app.account.loggedIn && app.showHeaderLogin
    width: parent.width
    wrapMode: Text.Wrap
    elide: Text.ElideNone
    lineHeight: 1.2
    font.pixelSize: 12
    color: Theme.white(0.7)
    text: "1. Open music.youtube.com in your browser, signed in.\n"
      + "2. Open the developer tools (F12) → Network, and reload the page.\n"
      + "3. Find a POST request to “browse”, right-click → Copy → Copy request headers.\n"
      + "4. Paste them below and press Log in."
  }
  Rectangle {
    visible: !app.account.loggedIn && app.showHeaderLogin
    width: parent.width
    height: 110
    radius: 12
    color: Theme.white(0.06)
    border.width: 1
    border.color: headersEdit.activeFocus ? Theme.white(0.18) : Theme.white(0.08)

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.IBeamCursor
      onClicked: headersEdit.forceActiveFocus()
    }
    Flickable {
      id: headersScroll
      anchors.fill: parent
      anchors.margins: 10
      contentWidth: width
      contentHeight: headersEdit.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds

      TextEdit {
        id: headersEdit
        width: headersScroll.width
        wrapMode: TextEdit.WrapAnywhere
        selectByMouse: true
        textFormat: TextEdit.PlainText
        color: "#ffffff"
        selectionColor: Theme.white(0.25)
        font.family: Theme.monoFont
        font.pixelSize: 11
        Keys.onEscapePressed: function(event) {
          app.close()
          event.accepted = true
        }
      }
    }
    Label {
      anchors.fill: headersScroll
      visible: headersEdit.text === ""
      text: "Paste request headers here"
      color: Theme.white(0.38)
    }
  }
  Pill {
    visible: !app.account.loggedIn && app.showHeaderLogin
    text: app.loginBusy ? "Checking…" : "Log in"
    icon: "account"
    primary: true
    onClicked: app.login()
  }
  Label {
    visible: !app.account.loggedIn && app.loginError !== ""
    width: parent.width
    wrapMode: Text.Wrap
    elide: Text.ElideNone
    text: app.loginError
    font.pixelSize: 12
    color: Theme.accent
  }
  Label {
    visible: !app.account.loggedIn
    width: parent.width
    wrapMode: Text.Wrap
    elide: Text.ElideNone
    font.pixelSize: 11
    color: Theme.white(0.4)
    text: "Your login cookie is saved only on this computer, in ~/.config/ytm-bar, readable by you alone. Signing out of Google in the sign-in window ends it."
  }
}
