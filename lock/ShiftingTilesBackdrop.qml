// ShiftingTilesBackdrop.qml, part of omarchy-shifting-tiles.
//
// `omarchy-shifting-tiles lock-blur on` adds this file to a copy of Omarchy's
// lock screen, with a Loader for it in LockView.qml above the blurred wallpaper.
//
// While the Shifting Tiles screensaver runs it saves a small picture of itself
// every second or two, with a note beside it:
//
//   $XDG_RUNTIME_DIR/omarchy-shifting-tiles/<monitor>.jpg
//   $XDG_RUNTIME_DIR/omarchy-shifting-tiles/<monitor>.json   {"blur": 50, "written": ...}
//
// As it ends it moves both to ~/.local/state/omarchy-shifting-tiles/lock/ (with
// `[lock] always` on; otherwise it removes them once the session is unlocked).
// This item shows the picture of the first note it finds, the running
// screensaver's before the kept one, blurred by the note's level (0 = sharp,
// 100 = as blurred as Omarchy's own lock screen). With no note it shows nothing
// and Omarchy's wallpaper stays.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io

Item {
  id: root

  // Set from LockView.qml: whether this lock surface draws a background at all.
  property bool wanted: false
  // The monitor this lock surface is on, by the name Hyprland gives it (eDP-1),
  // spelled the way the screensaver spells it in file names.
  property string monitor: String(Screen.name || "").replace(/[^A-Za-z0-9._-]/g, "_")
  readonly property string runtimeDir: Quickshell.env("XDG_RUNTIME_DIR") || ""
  readonly property string stateHome: {
    var state = Quickshell.env("XDG_STATE_HOME") || ""
    if (state.charAt(0) === "/") return state
    var home = Quickshell.env("HOME") || ""
    return home.charAt(0) === "/" ? home + "/.local/state" : ""
  }
  // Where a running screensaver keeps its picture, and where the last one stays.
  readonly property string liveFolder: runtimeDir.charAt(0) === "/" ? runtimeDir + "/omarchy-shifting-tiles" : ""
  readonly property string keptFolder: stateHome !== "" ? stateHome + "/omarchy-shifting-tiles/lock" : ""
  readonly property bool asked: wanted && monitor !== ""
  // The folder the note was found in, and the note.
  property string folder: ""
  property var note: ({})
  property bool reading: false
  readonly property bool noted: folder !== "" && Number(note.written) > 0
  readonly property real level: Math.max(0, Math.min(100, Number(note.blur) || 0))
  readonly property bool shown: noted && picture.status === Image.Ready

  // The note in dir as an object, or null. Read at once, before the next frame,
  // so that the lock never shows the wallpaper first: text() waits for the file.
  function noteIn(view, dir) {
    var path = asked && dir !== "" ? dir + "/" + monitor + ".json" : ""
    if (view.path !== path) {
      // By way of no file: asked for another file straight away, the view
      // still answers with the text of the one before.
      view.path = ""
      view.path = path
    }
    if (path === "") return null
    var parsed = null
    try {
      parsed = JSON.parse(view.text() || "{}")
    } catch (error) {
      parsed = null
    }
    return parsed !== null && typeof parsed === "object" && Number(parsed.written) > 0 ? parsed : null
  }

  function readNote() {
    if (reading) return
    reading = true
    var found = noteIn(liveNote, liveFolder)
    var where = liveFolder
    if (found === null) {
      found = noteIn(keptNote, keptFolder)
      where = keptFolder
    }
    folder = found !== null ? where : ""
    note = found !== null ? found : ({})
    reading = false
  }

  onAskedChanged: readNote()
  onMonitorChanged: readNote()

  Component.onCompleted: {
    // The Omarchy shell reads a QML file once and never again, so a lock screen
    // can be on disk without being the one that runs. This mark is how
    // `omarchy-shifting-tiles lock-blur on` knows that this one does.
    if (liveFolder !== "") loadedMark.setText(String(Date.now() / 1000))
    readNote()
  }

  FileView {
    id: liveNote
    blockLoading: true
    watchChanges: false
    printErrors: false
    onLoaded: root.readNote()
  }

  FileView {
    id: keptNote
    blockLoading: true
    watchChanges: false
    printErrors: false
    onLoaded: root.readNote()
  }

  FileView {
    id: loadedMark
    path: root.liveFolder !== "" ? root.liveFolder + "/lock-screen.loaded" : ""
    preload: false
    watchChanges: false
    printErrors: false
  }

  Image {
    id: picture
    anchors.fill: parent
    visible: false
    source: root.noted ? "file://" + root.folder + "/" + root.monitor + ".jpg?written=" + root.note.written : ""
    fillMode: Image.PreserveAspectCrop
    asynchronous: false
    cache: false
    smooth: true
  }

  // The same effect Omarchy's lock screen puts on the wallpaper, with the
  // strength turned down to the level asked for.
  MultiEffect {
    anchors.fill: picture
    source: picture
    visible: root.shown
    autoPaddingEnabled: false
    blurEnabled: root.level > 0
    blur: root.level / 100
    blurMax: 128
    blurMultiplier: 1.25
    contrast: -0.08
  }
}
