import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

// Superwhisper's dictation language, next to the keyboard layout. Read from
// Superwhisper's own preferences file, so a change from the CLI, its panel,
// or the Super + Left Alt toggle shows up without polling.
BarWidget {
  id: root
  moduleName: "io.github.gabrielforster.dictation-language"

  readonly property string home: Quickshell.env("HOME")
  property string language: ""
  property bool installed: false

  // "pt-BR" -> "PT", "en-GB" -> "EN", "auto" -> "A"; anything odd is dropped.
  readonly property string code: {
    var base = root.language.split("-")[0]
    if (base === "auto") return "A"
    return /^[a-z]{2,3}$/.test(base) ? base.toUpperCase() : ""
  }

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  FileView {
    path: root.home + "/.config/superwhisper/preferences.json"
    watchChanges: true
    printErrors: false
    onLoaded: {
      var parsed = {}
      try { parsed = JSON.parse(text()) } catch (e) { return }
      var value = parsed && typeof parsed.language === "string" ? parsed.language : ""
      root.language = value.length <= 16 ? value : ""
      root.installed = true
    }
    onLoadFailed: root.installed = false
    onFileChanged: reload()
  }

  visible: installed && code !== ""
  implicitWidth: visible ? button.implicitWidth : 0
  implicitHeight: button.implicitHeight

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F036C} " + root.code
    fontSize: Style.font.caption
    horizontalMargin: 6
    tooltipText: strings.t("tooltip").arg(root.code === "A" ? strings.t("auto") : root.code)
    onPressed: function(mouseButton) {
      if (!root.bar) return
      if (mouseButton === Qt.RightButton) {
        root.bar.run("omarchy-shell superwhisper open; omarchy-shell superwhisper page language")
      } else {
        root.bar.run(root.home + "/.config/scripts/superwhisper-toggle-language.sh")
      }
    }
  }
}
