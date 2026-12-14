import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Ui
import "components"
import "views"
import "js/Format.js" as Format

// Player popup plus the pill label, styled after the "Mini Player" design:
// dark glass with a warm glow, a segmented tab bar (Now, Search, Library, Home)
// and Settings (the YouTube Music login). Albums, artists and playlists open as
// a page on top of the tab. Everything talks to the ytm-bar service
// (bin/ytm-bar daemon) over HTTP; now-playing is polled from GET /song.
Panel {
  id: root
  moduleName: "crsstha.ytmusic"
  ipcTarget: "crsstha.ytmusic"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  readonly property string cli: decodeURIComponent(String(Qt.resolvedUrl("bin/ytm-bar")).replace(/^file:\/\//, ""))
  readonly property string tuiCli: decodeURIComponent(String(Qt.resolvedUrl("bin/ytm-tui")).replace(/^file:\/\//, ""))
  // The service is started once if it isn't running when the bar loads, so a
  // plain `omarchy plugin add` works without install.sh's systemd unit.
  property bool autoStartTried: false
  readonly property string api: "http://127.0.0.1:26539"
  readonly property int maxTitleLength: 30

  // The look lives in components/Theme.qml. The accent follows the song's
  // cover colour (bin/ytm-bar cover_color); BarWidget reads it from here.
  readonly property color accent: Theme.accent
  readonly property color songAccent: song && song.color ? song.color : Theme.defaultAccent
  onSongAccentChanged: Theme.accent = songAccent
  // Up next as a row of covers, or the editable list.
  property bool queueAsList: false
  // Lyrics in place of the player on Playing (ytm-bar lyrics), for the current song.
  property bool lyricsShown: false
  property var lyrics: null  // { videoId, synced, lines: [{ time?, text }], source }
  property bool lyricsLoading: false
  property string lyricsError: ""
  // Fetched only while the lyrics are shown, so playing songs sends nothing anywhere.
  readonly property string lyricsFor: song && lyricsShown ? song.videoId : ""
  onLyricsForChanged: loadLyrics()
  // Settings → Lyrics from LRCLIB (off by default): look the song up again when it changes.
  readonly property bool lyricsFromLrclib: player.lrclib === true
  onLyricsFromLrclibChanged: { root.lyrics = null; loadLyrics() }
  // Memory in use and the audio playing (ytm-bar stats), refreshed while Settings is open.
  property var stats: null
  // Your playlists, for "Add to playlist" (Playing) and "New playlist" (Saved).
  property bool addToOpen: false
  property bool playlistsLoading: false
  property var playlists: []
  property bool newPlaylistOpen: false
  readonly property int queueRows: 5

  // "offline" (service stopped), "idle" (nothing loaded), "ok".
  property string status: "offline"
  property var song: null
  property var player: ({ like: "INDIFFERENT", shuffle: false, repeat: "NONE", volume: 0, maxVolume: 100, boost: false,
                          eq: "flat", sleep: null, muted: false, loggedIn: false, queue: [], queueCount: 0 })
  // When `player` last arrived, so the sleep countdown can tick between updates.
  property double playerAt: 0
  readonly property real sleepLeft: player.sleep && player.sleep.mode === "min"
    ? Math.max(0, player.sleep.left - (playing ? (clockMs - playerAt) / 1000 : 0)) : 0
  readonly property string sleepLabel: !player.sleep ? "" : (player.sleep.mode === "end" ? "End of song" : Format.clock(sleepLeft))

  // Dragging a queue row: its playlist index, and where it would land (-1: none).
  property int dragFrom: -1
  property int dragOver: -1
  property string message: ""

  // "now", "search", "library", "home" or "settings".
  property string tab: "now"
  // The mini player in place of the full card (Settings → Compact view, the
  // collapse button in the header, or a click on the cover).
  // Decided when the popup opens, so changing the setting doesn't resize the
  // open card; a tab shortcut, ⤢ or the song going away bring the full card.
  property bool compact: false
  onSongChanged: if (!song) compact = false
  // The service's settings (view size among them), read once it's reachable.
  onStatusChanged: if (status !== "offline") refreshPlayer()
  // Open album/artist/playlist pages, newest last; Back pops one.
  property var pages: []
  readonly property var page: pages.length > 0 ? pages[pages.length - 1] : null

  property string searchQuery: ""
  property string searchFilter: "all"
  property string searchedKey: ""
  property var searchSections: []
  property string searchError: ""
  property int searchSeq: 0
  readonly property bool searchActive: searchQuery.trim() !== ""
  // Before you type: recent searches, and moods and genres to browse.
  property var recentSearches: []
  property var browseSections: []
  property bool browseLoading: false
  readonly property bool searching: searchActive && searchedKey !== searchKey()

  property var homeSections: []
  property string homeError: ""
  property bool homeLoading: false
  property var librarySections: []
  property string libraryError: ""
  property bool libraryLoading: false
  property bool libraryLoaded: false

  property var account: ({ loggedIn: false, name: "", handle: "", photo: "" })
  property bool loginBusy: false
  property string loginError: ""
  property bool showHeaderLogin: false
  // "Sign in with Google" runs in the service; its state comes with the player's.
  readonly property bool signingIn: root.player.signingIn === true
  // "signing" while you're at Google, "finishing" once YouTube Music is reached.
  readonly property bool signinFinishing: root.signingIn && root.player.signinStage === "finishing"
  onSigningInChanged: {
    if (root.signingIn) return
    if (root.player.loggedIn) root.reloadAccount()
    else root.loginError = root.player.signinError || ""
  }

  // Sliders: after a seek/volume change, hold the new value until the service reports
  // it, so the knob doesn't snap back to the stale value and jump forward again.
  property real pendingSeek: -1
  property real pendingVolume: -1
  // Progress glides between polls: elapsedBase as of elapsedAt, advanced locally while playing.
  property real elapsedBase: 0
  property double elapsedAt: 0
  property double clockMs: 0
  // Set while mpv lags behind the displayed position (e.g. buffering after a
  // seek): the knob waits for it instead of stepping backwards.
  property bool elapsedHeld: false
  readonly property real elapsed: song
    ? Math.min(song.songDuration || 0, elapsedBase + (playing && !elapsedHeld ? Math.max(0, (clockMs - elapsedAt) / 1000) : 0))
    : 0
  readonly property real volume: pendingVolume >= 0 ? pendingVolume : player.volume

  readonly property bool playing: status === "ok" && song !== null && !song.isPaused
  readonly property string label: buildLabel()
  // The pill draws a wave instead of the play/pause icon while a song is loaded.
  readonly property bool showWave: status === "ok" && song !== null
  // The pill's title, whole: BarWidget scrolls it when it's wider than maxTitleLength.
  readonly property string waveTitle: song ? song.title : ""
  readonly property bool dimmed: status !== "ok" || !playing
  readonly property string tooltip: status === "offline" ? "Start the YouTube Music player" : (song ? song.title + " — " + song.artist : "")

  // The pill's label still uses the bar's icon font.
  readonly property string iconMusic: String.fromCodePoint(0xF075A)
  readonly property string iconPlayGlyph: String.fromCodePoint(0xF040A)
  readonly property string iconPauseGlyph: String.fromCodePoint(0xF03E4)


  readonly property var sleepOptions: [
    { label: "Off", value: "off" },
    { label: "15 min", value: "15" },
    { label: "30 min", value: "30" },
    { label: "1 hr", value: "60" },
    { label: "End of song", value: "end" }
  ]
  // The design's equalizer presets: gains (dB) for five bands, drawn as bars.
  readonly property var eqPresets: [
    { value: "flat", label: "Flat", gains: [0, 0, 0, 0, 0] },
    { value: "bass", label: "Bass", gains: [5, 4, 1, 0, 0] },
    { value: "vocal", label: "Vocal", gains: [-1, 0, 4, 3, 0] },
    { value: "treble", label: "Treble", gains: [0, 0, 1, 4, 5] },
    { value: "loudness", label: "Loudness", gains: [5, 2, 0, 2, 5] },
    { value: "night", label: "Night", gains: [-1, 0, 2, 1, -1] }
  ]

  function sleepSelected(value) {
    var sleep = root.player.sleep
    if (!sleep) return value === "off"
    if (sleep.mode === "end") return value === "end"
    return String(sleep.minutes) === value
  }

  readonly property var tabs: [
    { value: "now", label: "Playing" },
    { value: "search", label: "Search" },
    { value: "library", label: "Saved" },
    { value: "home", label: "For you" }
  ]
  readonly property var filters: [
    { value: "all", label: "All" },
    { value: "songs", label: "Songs" },
    { value: "albums", label: "Albums" },
    { value: "artists", label: "Artists" },
    { value: "playlists", label: "Playlists" },
    { value: "videos", label: "Videos" }
  ]

  function open() {
    blurCheck.running = true
    // With a song loaded, always reopen on Playing; otherwise where we left off.
    if (root.song) root.setTab("now")
    else if (root.tab === "now" && root.pages.length === 0) root.setTab("search")
    root.compact = root.player.view === "compact" && root.status === "ok" && root.song !== null
    root.controller.show()
    root.refreshPlayer()
    Qt.callLater(root.preload)
  }

  // Fetch the tabs' content before they're opened, so switching is instant.
  function preload() {
    if (root.homeSections.length === 0 && !root.homeLoading) root.loadHome()
    if (root.player.loggedIn && !root.libraryLoaded && !root.libraryLoading) root.loadLibrary()
    root.loadSearchStart()
  }
  function openFromHotkey() {
    root.open()
    root.compact = false
    root.setTab("search")
  }
  function close() {
    root.controller.hide()
    root.message = ""
  }
  function toggle() {
    if (root.status === "offline" && !root.opened) { root.startApp(); return }
    root.opened ? root.close() : root.open()
  }

  // ⤢ on the mini player: the full card, now and from then on.
  function expand() {
    root.compact = false
    if (root.player.view === "compact") root.setView("large")
    tabFade.restart()
  }
  // The collapse button and the cover on Playing: the mini player, now and
  // from then on (the mirror of ⤢).
  function enterMini() {
    if (root.status !== "ok" || root.song === null) return
    root.compact = true
    root.setTab("now")
    if (root.player.view !== "compact") root.setView("compact")
    tabFade.restart()
  }
  function setView(name) {
    root.player = Object.assign({}, root.player, { view: name })
    root.action("view", [name])
  }

  function switchPanel(direction) {
    if (root.bar && typeof root.bar.switchPanelFrom === "function")
      return root.bar.switchPanelFrom(root.barIdentity, direction)
    return false
  }

  function truncate(text) {
    return text.length > maxTitleLength ? text.slice(0, maxTitleLength - 1).trim() + "…" : text
  }

  function buildLabel() {
    if (status !== "ok" || !song) return iconMusic
    return (playing ? iconPauseGlyph : iconPlayGlyph) + " " + truncate(song.title)
  }

  // ---- The service. Every command answers one JSON object with "ok".
  function call(command, args, done) {
    var owner = root.serviceOwner()
    if (owner !== "me") {
      if (done) done({ ok: false, code: owner ? "taken" : "offline",
                       error: owner ? "Another account's program is using the player's port — ytm-bar won't talk to it"
                                    : "The player service isn't running" })
      return
    }
    var xhr = new XMLHttpRequest()
    xhr.onreadystatechange = function() {
      if (xhr.readyState !== XMLHttpRequest.DONE) return
      var result
      try {
        result = JSON.parse(xhr.responseText)
      } catch (e) {
        result = { ok: false, error: xhr.status === 0 ? "The player service isn't running" : "The player service sent a bad reply" }
      }
      if (done) done(result)
    }
    xhr.open("POST", root.api + "/" + command)
    xhr.setRequestHeader("X-Ytm-Bar", root.token())
    xhr.setRequestHeader("Content-Type", "application/json")
    xhr.send(JSON.stringify({ args: args || [] }))
  }

  // ---- Live now-playing: poll the service directly (cheap, localhost).
  function poll() {
    if (pollRequest) {
      pollRequest.abort()
      pollRequest = null
    }
    if (root.serviceOwner() !== "me") {
      root.song = null
      root.status = "offline"
      if (!root.autoStartTried) {
        root.autoStartTried = true
        root.startApp()
      }
      return
    }
    var xhr = new XMLHttpRequest()
    pollRequest = xhr
    xhr.onreadystatechange = function() {
      if (xhr.readyState !== XMLHttpRequest.DONE || pollRequest !== xhr) return
      pollRequest = null
      if (xhr.status === 200) {
        try {
          var next = JSON.parse(xhr.responseText)
          var sameSong = root.song && next.videoId === root.song.videoId
          root.song = next
          root.status = "ok"
          root.syncElapsed(next.elapsedSeconds || 0, sameSong)
        } catch (e) {
          root.song = null
          root.status = "idle"
        }
      } else if (xhr.status === 204) {
        root.song = null
        root.status = "idle"
      } else if (xhr.status === 403) {
        // The service restarted with a new secret: read it for the next poll.
        tokenFile.reload()
      } else {
        root.song = null
        root.status = "offline"
        if (!root.autoStartTried) {
          root.autoStartTried = true
          root.startApp()
        }
      }
    }
    xhr.open("GET", root.api + "/song")
    xhr.setRequestHeader("X-Ytm-Bar", root.token())
    xhr.send()
  }
  property var pollRequest: null

  // Is Hyprland's blur on? Asked when the bar loads and each time the card
  // opens, since `hyprctl reload` or install.sh can change it.
  Process {
    id: blurCheck
    running: true
    command: ["hyprctl", "-j", "getoption", "decoration:blur:enabled"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          Theme.blurOn = JSON.parse(text).bool !== false
        } catch (e) {}
      }
    }
  }

  // The service's secret (bin/ytm-bar make_token), sent with every request.
  FileView {
    id: tokenFile
    path: (Quickshell.env("XDG_RUNTIME_DIR") ? Quickshell.env("XDG_RUNTIME_DIR") + "/ytm-bar"
                                             : Quickshell.env("HOME") + "/.config/ytm-bar") + "/token"
    printErrors: false
  }
  function token() { return tokenFile.loaded ? tokenFile.text().trim() : "" }

  // Whose program listens on the service's port: "me", "other" or "" (none).
  // Other accounts can listen on 127.0.0.1 too; theirs is never sent the
  // secret or a request (bin/ytm-bar port_owner).
  FileView { id: tcp4; path: "/proc/net/tcp"; blockLoading: true; printErrors: false }
  FileView { id: tcp6; path: "/proc/net/tcp6"; blockLoading: true; printErrors: false }
  FileView { id: selfStatus; path: "/proc/self/status"; blockLoading: true; printErrors: false }
  readonly property int myUid: {
    var m = /^Uid:\s+(\d+)/m.exec(selfStatus.text())
    return m ? parseInt(m[1]) : -1
  }
  readonly property int port: parseInt(root.api.split(":").pop())
  function serviceOwner() {
    tcp4.reload()
    tcp6.reload()
    var owner = ""
    var lines = (tcp4.text() + "\n" + tcp6.text()).split("\n")
    for (var i = 0; i < lines.length; i++) {
      var f = lines[i].trim().split(/\s+/)
      if (f.length < 8 || f[3] !== "0A") continue
      if (parseInt(f[1].split(":").pop(), 16) !== root.port) continue
      if (parseInt(f[7]) !== root.myUid) return "other"
      owner = "me"
    }
    return owner
  }

  function syncElapsed(reported, sameSong) {
    var now = Date.now()
    if (root.pendingSeek >= 0) {
      // Ignore stale positions until mpv has actually moved to the seek target.
      if (sameSong && Math.abs(reported - root.pendingSeek) > 2.5) return
      root.pendingSeek = -1
    }
    var shown = root.elapsed
    // mpv stalls while buffering; if it's slightly behind, hold the knob where
    // it is until it catches up.
    var behind = shown - reported
    root.elapsedHeld = sameSong && root.playing && behind > 0.25 && behind < 3
    root.elapsedBase = root.elapsedHeld ? shown : reported
    root.elapsedAt = now
    root.clockMs = now
  }

  function seek(seconds) {
    root.pendingSeek = seconds
    root.elapsedHeld = false
    root.elapsedBase = seconds
    root.elapsedAt = Date.now()
    root.clockMs = root.elapsedAt
    pendingTimeout.restart()
    root.action("seek", [String(Math.round(seconds))])
  }

  function setVolume(percent) {
    root.pendingVolume = percent
    pendingTimeout.restart()
    root.action("volume", [String(Math.round(percent))])
  }

  // "like" or "dislike" while that rating is on its way to YouTube Music
  // (its button spins); "" otherwise.
  property string rating: ""
  function action(name, args) {
    if (root.status !== "ok" && root.status !== "idle") return
    var rate = name === "like" || name === "dislike"
    if (rate && !root.player.loggedIn) {
      root.message = "Log in (Settings) to like songs."
      return
    }
    if (rate) {
      if (root.rating !== "") return  // one at a time
      root.rating = name
    }
    var was = root.player.like
    root.call(name, args, function(result) {
      root.message = result.ok ? "" : (result.error || "That didn't work")
      if (rate) {
        // Show the new rating now rather than at the next re-read.
        var wanted = name === "like" ? "LIKE" : "DISLIKE"
        if (result.ok) root.player = Object.assign({}, root.player, { like: was === wanted ? "INDIFFERENT" : wanted })
        root.rating = ""
      }
      settleTimer.restart()
    })
  }

  function refreshPlayer() {
    if (root.status !== "ok" && root.status !== "idle") return
    if (stateBusy) return
    stateBusy = true
    root.call("state", [], function(result) {
      root.stateBusy = false
      if (!result.ok) return
      if (root.pendingVolume >= 0 && Math.abs(result.volume - root.pendingVolume) <= 1) root.pendingVolume = -1
      root.player = result
      root.playerAt = Date.now()
    })
  }
  property bool stateBusy: false

  // The player runs as a systemd user service (ytm-bar.service) when
  // install.sh set one up; otherwise `ytm-bar start` runs it in the background.
  function startApp() {
    Quickshell.execDetached([root.cli, "start"])
    root.message = ""
  }

  // ---- Tabs and pages.
  function setTab(name) {
    root.tab = name
    root.lyricsShown = false
    root.pages = []
    scroller.contentY = 0
    if (name === "home" && root.homeSections.length === 0 && !root.homeLoading) root.loadHome()
    if (name === "library" && !root.libraryLoaded && !root.libraryLoading) root.loadLibrary()
    tabFade.restart()
    if (name === "settings") {
      root.loadAccount()
      root.refreshPlayer()
    }
    if (name === "search") {
      root.loadSearchStart()
      Qt.callLater(function() { searchView.field.forceActiveFocus() })
    }
  }

  function openPage(entry) {
    var stack = root.pages.slice()
    stack.push({ type: entry.type, id: entry.id, title: entry.title, subtitle: entry.subtitle,
                 image: entry.image, sections: [], loading: true, error: "" })
    root.pages = stack
    scroller.contentY = 0
    tabFade.restart()
    root.call("open", [entry.type, entry.id], function(result) {
      var at = root.pages.findIndex(function(p) { return p.type === entry.type && p.id === entry.id })
      if (at < 0) return
      var updated = root.pages.slice()
      updated[at] = result.ok ? Object.assign(result, { loading: false, error: "" })
                              : Object.assign({}, updated[at], { loading: false, error: result.error || "Couldn't open it" })
      root.pages = updated
    })
  }

  function back() {
    root.pages = root.pages.slice(0, -1)
    scroller.contentY = 0
    tabFade.restart()
  }

  // Songs play (an album or playlist from that song on, like YouTube Music);
  // albums, artists and playlists open as a page.
  function activate(entry, context) {
    if (root.tab === "search" && root.page === null && root.searchActive) root.rememberSearch()
    if (entry.type === "queue") {
      if (!entry.current) root.action("jump", [String(entry.index)])
    } else if (entry.type === "song" || entry.type === "video") {
      if (context && context.type !== "artist" && entry.index !== undefined)
        root.action("playall", [context.type, context.id, String(entry.index)])
      else
        root.action("play", [entry.id])
    } else {
      root.openPage(entry)
    }
  }

  // ---- Search: debounced while typing, immediate on Enter or a filter change.
  function searchKey() { return root.searchFilter + "\n" + root.searchQuery.trim() }

  function runSearch() {
    searchDebounce.stop()
    if (!root.searchActive || root.searchedKey === root.searchKey()) return
    var key = root.searchKey()
    var seq = ++root.searchSeq
    root.call("search", [root.searchQuery.trim(), root.searchFilter], function(result) {
      if (seq !== root.searchSeq) return  // a newer search is running
      root.searchedKey = key
      root.searchSections = result.ok ? result.sections : []
      root.searchError = result.ok ? "" : (result.error || "Search failed")
    })
  }

  function setFilter(name) {
    root.searchFilter = name
    searchDebounce.stop()
    root.runSearch()
  }

  function clearSearch() {
    root.searchQuery = ""
    root.searchedKey = ""
    root.searchSections = []
    root.searchError = ""
    root.searchSeq++
    searchView.field.text = ""
  }

  function loadHome() {
    root.homeLoading = true
    root.call("home", [], function(result) {
      root.homeLoading = false
      root.homeSections = result.ok ? result.sections : []
      root.homeError = result.ok ? "" : (result.error || "Couldn't load your home page")
    })
  }

  function loadLibrary() {
    if (!root.player.loggedIn) return
    root.libraryLoading = true
    root.call("library", [], function(result) {
      root.libraryLoading = false
      root.libraryLoaded = result.ok
      root.librarySections = result.ok ? result.sections : []
      root.libraryError = result.ok ? "" : (result.error || "Couldn't load your library")
    })
  }

  // ---- Settings: the YouTube Music login.
  function loadAccount() {
    root.call("account", [], function(result) {
      if (!result.ok) return
      root.account = result
      if (result.expired) root.loginError = "YouTube ended this login — sign in again"
    })
  }

  // After logging in or out, the library and home page change.
  function reloadAccount() {
    root.loadAccount()
    root.refreshPlayer()
    root.homeSections = []
    root.librarySections = []
    root.libraryLoaded = false
  }

  function login() {
    if (root.loginBusy) return
    root.loginBusy = true
    root.loginError = ""
    root.call("login", [settingsView.headersField.text], function(result) {
      root.loginBusy = false
      if (result.ok) {
        settingsView.headersField.text = ""
        root.reloadAccount()
      } else {
        root.loginError = result.error || "Couldn't log in"
      }
    })
  }

  function loadPlaylists() {
    root.playlistsLoading = true
    root.call("playlists", [], function(result) {
      root.playlistsLoading = false
      root.playlists = result.ok ? result.playlists : []
      if (!result.ok) root.message = result.error || "Couldn't load your playlists"
    })
  }

  function toggleAddTo() {
    if (!root.player.loggedIn) {
      root.message = "Log in (Settings) to use your playlists."
      return
    }
    root.addToOpen = !root.addToOpen
    if (root.addToOpen) root.loadPlaylists()
  }

  function addTo(playlist) {
    if (!root.song) return
    root.call("addto", [playlist.id, root.song.videoId], function(result) {
      root.message = result.ok ? "Added to " + playlist.title : (result.error || "Couldn't add it")
      if (result.ok) root.addToOpen = false
    })
  }

  // A new private playlist, with the current song in it when `withSong`.
  function createPlaylist(title, withSong, done) {
    var args = [title]
    if (withSong && root.song) args.push(root.song.videoId)
    root.call("newplaylist", args, function(result) {
      root.message = result.ok ? (withSong ? "Added to " : "Made ") + result.title : (result.error || "Couldn't make the playlist")
      if (result.ok) {
        root.addToOpen = false
        root.newPlaylistOpen = false
        root.libraryLoaded = false
        if (root.tab === "library") root.loadLibrary()
      }
      if (done) done(result.ok)
    })
  }

  function toggleSaved() {
    var page = root.page
    if (!page) return
    var saving = !page.saved
    root.call(saving ? "save" : "unsave", [page.id], function(result) {
      if (!result.ok) {
        root.message = result.error || "Couldn't save it"
        return
      }
      root.message = ""
      var at = root.pages.indexOf(page)
      if (at >= 0) {
        var pages = root.pages.slice()
        pages[at] = Object.assign({}, page, { saved: saving })
        root.pages = pages
      }
      root.libraryLoaded = false
    })
  }

  function loadSearchStart() {
    root.call("recent", [], function(result) { if (result.ok) root.recentSearches = result.recent })
    if (root.browseSections.length > 0 || root.browseLoading) return
    root.browseLoading = true
    root.call("browse", [], function(result) {
      root.browseLoading = false
      if (result.ok) root.browseSections = result.sections
    })
  }

  // Search for `query` now (a recent search was clicked).
  function searchFor(query) {
    searchView.field.text = query
    root.searchQuery = query
    searchDebounce.stop()
    root.runSearch()
    root.rememberSearch()
  }

  // Keep the current query among the recent searches.
  function rememberSearch() {
    var query = root.searchQuery.trim()
    if (query === "") return
    root.call("recentadd", [query], function(result) { if (result.ok) root.recentSearches = result.recent })
  }

  function loadLyrics() {
    var videoId = root.lyricsFor
    if (videoId === "" || (root.lyrics && root.lyrics.videoId === videoId)) return
    root.lyrics = null
    root.lyricsError = ""
    root.lyricsLoading = true
    var lrclib = root.lyricsFromLrclib
    root.call("lyrics", [videoId], function(result) {
      // The song or the LRCLIB setting changed meanwhile.
      if (root.lyricsFor !== videoId || root.lyricsFromLrclib !== lrclib) return
      root.lyricsLoading = false
      if (result.ok) root.lyrics = result
      else root.lyricsError = result.error || "Couldn't load the lyrics"
    })
  }

  function loadStats() {
    root.call("stats", [], function(result) { if (result.ok) root.stats = result })
  }
  Timer {
    interval: 3000
    repeat: true
    triggeredOnStart: true
    running: root.opened && root.tab === "settings" && root.page === null
    onTriggered: root.loadStats()
  }

  // Focus ytm-tui's terminal if it's open, otherwise start one.
  function openTui() {
    // The plugin's own copy, so it works without install.sh's ~/.local/bin link.
    Quickshell.execDetached(["bash", "-lc", 'omarchy-launch-or-focus-tui "$0"', root.tuiCli])
    root.close()
  }

  function signin() {
    root.loginError = ""
    root.call("signin", [], function(result) {
      if (!result.ok) root.loginError = result.error || "Couldn't open the sign-in window"
      else root.refreshPlayer()
    })
  }

  function logout() {
    root.call("logout", [], function(result) { root.reloadAccount() })
  }

  // 1s while the popup is open or music plays, slower otherwise.
  Timer {
    interval: root.opened || root.playing ? 1000 : (root.status === "offline" ? 5000 : 2000)
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.poll()
    Component.onCompleted: {
      root.autoStartTried = true
      root.startApp()
    }
  }

  // Like/shuffle/repeat/volume/queue only matter while the popup is open.
  Timer {
    interval: 3000
    running: root.opened
    repeat: true
    onTriggered: root.refreshPlayer()
  }

  // After an action, give the service a moment to apply it, then re-read.
  Timer {
    id: settleTimer
    interval: 350
    onTriggered: {
      root.poll()
      root.refreshPlayer()
    }
  }

  // Advances the progress knob between polls while the popup shows it.
  Timer {
    interval: 250
    running: root.opened && root.playing
    repeat: true
    onTriggered: root.clockMs = Date.now()
  }

  // Never hold a slider value forever (e.g. mpv clamped or ignored the change).
  Timer {
    id: pendingTimeout
    interval: 4000
    onTriggered: {
      root.pendingSeek = -1
      root.pendingVolume = -1
    }
  }

  Timer {
    id: searchDebounce
    interval: 350
    onTriggered: root.runSearch()
  }
  // Search once typing pauses (the search field calls this on each edit).
  function searchSoon() { searchDebounce.restart() }

  IpcHandler {
    target: root.ipcTarget

    function open(): void { root.open() }
    function close(): void { root.close() }
    function toggle(): void { root.toggle() }
    function playPause(): void { root.action("toggle") }
    function next(): void { root.action("next") }
    function previous(): void { root.action("previous") }
    function like(): void { root.action("like") }
    // omarchy-shell crsstha.ytmusic show home|search|library|now|settings
    function show(tab: string): void {
      root.open()
      if (tab !== "now") root.compact = false
      root.setTab(tab)
    }
    // omarchy-shell crsstha.ytmusic mini | expand: the mini player, or the full card.
    function mini(): void { root.open(); root.enterMini() }
    function expand(): void { root.open(); root.expand() }
    // omarchy-shell crsstha.ytmusic lyrics: Playing, showing the lyrics.
    function lyrics(): void { root.open(); root.compact = false; root.setTab("now"); root.lyricsShown = true }
    // omarchy-shell crsstha.ytmusic search "daft punk"
    function search(query: string): void {
      root.open()
      root.compact = false
      root.setTab("search")
      searchView.field.text = query
      root.searchQuery = query
      root.runSearch()
    }
    function status(): string { return JSON.stringify({ status: root.status, label: root.label, song: root.song }) }
  }


  // ---- The card.

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    // Our own layer name, so the blur rule (omarchy/bindings.lua) only
    // reaches this card and not every Omarchy panel.
    WlrLayershell.namespace: "ytm-bar"
    // Ask Hyprland to blur behind the card itself (ext-background-effect), so
    // it's blurred even without a layer rule or Hyprland's blur switched on.
    property Item cardSurface: null
    BackgroundEffect.blurRegion: Region { item: panel.cardSurface; radius: Theme.cardRadius }
    // No inner padding: the content sets its own, like the design.
    padding: 0
    // The mini player is a narrower card (the design's 300px).
    contentWidth: panel.fittedContentWidth(root.compact ? 300 : 420)
    contentHeight: panel.fittedContentHeight((header.visible ? header.height : 0) + body.implicitHeight, 720)

    // KeyboardPanel doesn't expose its card, so walk up from our content to it
    // (the BorderSurface holding it) for the design's tint and corners.
    Component.onCompleted: {
      for (var card = keyCatcher.parent; card; card = card.parent) {
        if ("borderSpec" in card && "color" in card) {
          card.color = Qt.binding(function() { return Theme.cardTint })
          card.radius = Theme.cardRadius
          panel.cardSurface = card
          return
        }
      }
    }

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.pages.length > 0 ? root.back() : root.lyricsShown ? (root.lyricsShown = false) : root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      // The warm glow from the top-left corner, kept inside the rounded card.
      Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
          strokeColor: "transparent"
          strokeWidth: 0
          fillGradient: RadialGradient {
            centerX: 130
            centerY: 30
            centerRadius: 190
            focalX: 130
            focalY: 30
            GradientStop { position: 0; color: Theme.glow }
            GradientStop { position: 1; color: "transparent" }
          }
          PathRectangle {
            width: keyCatcher.width
            height: keyCatcher.height
            radius: Theme.cardRadius - 1
          }
        }
      }

      Header {
        id: header
        visible: !root.compact
        app: root
      }


      Flickable {
        id: scroller
        anchors.top: header.visible ? header.bottom : parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        contentWidth: width
        contentHeight: body.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
          id: body
          width: scroller.width

          // Tabs and pages fade in rather than snap.
          NumberAnimation {
            id: tabFade
            target: body
            property: "opacity"
            from: 0.25
            to: 1
            duration: 200
            easing.type: Easing.OutCubic
          }

          Column {
            visible: !root.compact && (root.status === "offline" || root.message !== "")
            width: parent.width
            leftPadding: 18
            rightPadding: 18
            topPadding: 12

            Note {
              visible: root.status === "offline"
              width: parent.width - 36
              topPadding: 10
              bottomPadding: 10
              text: "The player isn't running. Click the bar widget to start it, or run: systemctl --user start ytm-bar"
            }
            Label {
              visible: root.message !== ""
              width: parent.width - 36
              wrapMode: Text.Wrap
              elide: Text.ElideNone
              text: root.message
              font.pixelSize: 12
              color: Theme.accent
            }
          }

          PageView {
            app: root
          }

          MiniView {
            app: root
          }

          NowView {
            app: root
          }

          SearchView {
            id: searchView
            app: root
          }

          LibraryView {
            app: root
          }

          HomeView {
            app: root
          }

          SettingsView {
            id: settingsView
            app: root
          }
        }
      }
    }
  }
}
