import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "petealeon.dailybiblereadings"

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  function refresh() {
    if (panelLoader.item && panelLoader.item.refreshAll) panelLoader.item.refreshAll()
    else if (panelLoader.item && panelLoader.item.refresh) panelLoader.item.refresh()
  }

  function togglePanel() {
    if (panelLoader.item && panelLoader.item.toggle) panelLoader.item.toggle()
  }

  function play() {
    if (panelLoader.item && panelLoader.item.togglePlayback) panelLoader.item.togglePlayback()
  }

  function stop() {
    if (panelLoader.item && panelLoader.item.stopPlayback) panelLoader.item.stopPlayback()
  }

  function debug() {
    return panelLoader.item && panelLoader.item.debugText ? panelLoader.item.debugText() : ""
  }

  // Shape contract for shell.summon/hide/toggle routing (Bar.findPanelWidget
  // requires open/close/opened on the bar-widget root).
  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false

  function open() {
    if (panelLoader.item && panelLoader.item.openFromHotkey) panelLoader.item.openFromHotkey()
  }

  function close() {
    if (panelLoader.item && panelLoader.item.close) panelLoader.item.close()
  }

  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  visible: panelLoader.item && panelLoader.item.label !== ""
  // On a horizontal bar the cross keeps the icon button's natural width and
  // the bar's thickness. On a left/right bar it takes the bar's thickness on
  // the cross axis, while its length along the bar stays one icon slot.
  // `fixedEdge` is injected by the bar host and keeps the mark pinned to the
  // edge its section grows from.
  implicitWidth: root.vertical ? root.barSize : button.implicitWidth
  implicitHeight: root.vertical ? button.implicitHeight : root.barSize

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  IpcHandler {
    target: root.moduleName

    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.togglePanel() }
    function refresh(): void { root.broadcast("refresh") }
    function play(): void { root.play() }
    function stop(): void { root.stop() }
    function debug(): string { return root.debug() }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    // Simple cross outline.
    text: panelLoader.item ? panelLoader.item.label : ""
    slotSize: Style.bar.statusSlot
    tooltipText: ""

    onPressed: function(b) {
      if (!root.bar) return
      if (b === Qt.RightButton) {
        var msg = panelLoader.item ? panelLoader.item.notificationText : ""
        if (msg !== "") Util.execArgv(["omarchy-notification-send", msg])
      }
      else if (b === Qt.MiddleButton) root.refresh()
      else root.togglePanel()
    }
  }
}
