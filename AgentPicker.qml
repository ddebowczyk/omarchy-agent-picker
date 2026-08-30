import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Ui

Item {
  id: root

  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null

  property bool opened: false
  property var agents: []
  property int selectedIndex: 0
  property bool userConfigLoaded: false

  readonly property string pluginId: "ddebowczyk.agent-picker"
  readonly property string pluginDir: manifest && manifest.__sourceDir
    ? String(manifest.__sourceDir)
    : Quickshell.env("HOME") + "/.config/omarchy/plugins/" + root.pluginId
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME")
    || (Quickshell.env("HOME") + "/.config")
  readonly property string userAgentsPath: configHome + "/omarchy-agent-picker/agents.json"
  readonly property string bundledAgentsPath: pluginDir + "/data/agents.json"

  readonly property color background: Color.menu.background
  readonly property color foreground: Color.menu.text
  readonly property color border: Color.menu.border
  readonly property color scrim: Color.menu.scrim
  readonly property color selectedBackground: Color.menu.selectedBackground
  readonly property color selectedText: Color.menu.selectedText
  readonly property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  readonly property string fontFamily: Style.font.menuFamily
  readonly property int contentMargin: Style.spacing.panelPadding
  readonly property int headerHeight: Style.space(60)
  readonly property int contentSpacing: Style.spacing.md
  readonly property int rowHeight: Math.max(Style.space(54), Style.font.body + Style.spacing.rowPaddingX * 2)
  readonly property int listHeight: Math.min(
    Style.space(360),
    Math.max(rowHeight, agents.length * rowHeight)
  )
  readonly property int cardWidth: Math.min(
    Style.space(460),
    Math.max(Style.space(300), panel.width - Style.gapsOut * 2)
  )
  readonly property int cardHeight: contentMargin * 2
    + headerHeight + contentSpacing + listHeight

  function open(_payloadJson) {
    root.opened = true
    root.selectedIndex = 0
    userAgentsFile.reload()
    Qt.callLater(function() { keyCatcher.forceActiveFocus() })
  }

  function close() {
    root.opened = false
  }

  function dismiss() {
    root.opened = false
    if (root.shell && typeof root.shell.hide === "function")
      root.shell.hide(root.pluginId)
  }

  function loadAgents(raw) {
    var parsed
    try {
      parsed = JSON.parse(String(raw))
    } catch (error) {
      console.warn("agent picker: invalid agents.json:", error)
      return
    }

    var rows = Array.isArray(parsed) ? parsed : parsed.agents
    if (!Array.isArray(rows)) {
      console.warn("agent picker: agents.json must contain an agents array")
      return
    }

    var next = []
    for (var i = 0; i < rows.length; i++) {
      var row = rows[i]
      if (!row || row.enabled === false) continue

      var id = String(row.id || "").trim()
      var label = String(row.label || id).trim()
      var command = String(row.command || "").trim()
      if (!id || !label || !command) continue

      var args = []
      if (Array.isArray(row.args)) {
        for (var j = 0; j < row.args.length; j++) args.push(String(row.args[j]))
      }

      next.push({
        id: id,
        label: label,
        command: command,
        args: args,
        description: String(row.description || "")
      })
    }

    root.agents = next
    if (root.agents.length === 0) root.selectedIndex = 0
    else root.selectedIndex = Math.min(root.selectedIndex, root.agents.length - 1)
  }

  function moveSelection(delta) {
    if (root.agents.length === 0) return
    root.selectedIndex = (root.selectedIndex + delta + root.agents.length) % root.agents.length
    agentList.positionViewAtIndex(root.selectedIndex, ListView.Contain)
  }

  function activateIndex(index) {
    if (index < 0 || index >= root.agents.length) return

    var selected = root.agents[index]
    var command = [root.pluginDir + "/bin/launch-agent", selected.command]
    for (var i = 0; i < selected.args.length; i++) command.push(selected.args[i])

    root.dismiss()
    Quickshell.execDetached(command)
  }

  FileView {
    id: bundledAgentsFile
    path: root.bundledAgentsPath
    watchChanges: true
    onLoaded: if (!root.userConfigLoaded) root.loadAgents(text())
  }

  FileView {
    id: userAgentsFile
    path: root.userAgentsPath
    watchChanges: true
    onLoaded: {
      root.userConfigLoaded = true
      root.loadAgents(text())
    }
  }

  PanelWindow {
    id: panel
    visible: root.opened
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    WlrLayershell.namespace: "ddebowczyk-agent-picker"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: root.opened
      ? WlrKeyboardFocus.Exclusive
      : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    Rectangle {
      anchors.fill: parent
      color: root.scrim

      MouseArea {
        anchors.fill: parent
        onClicked: root.dismiss()
      }
    }

    BorderSurface {
      id: card
      width: root.cardWidth
      height: root.cardHeight
      anchors.centerIn: parent
      color: root.background
      borderSpec: root.borderSpec
      radius: Style.cornerRadius
      padding: root.contentMargin

      MouseArea { anchors.fill: parent; onClicked: {} }

      Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true

        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape) {
            root.dismiss()
            event.accepted = true
          } else if (event.key === Qt.Key_Up || event.text === "k") {
            root.moveSelection(-1)
            event.accepted = true
          } else if (event.key === Qt.Key_Down || event.text === "j") {
            root.moveSelection(1)
            event.accepted = true
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.activateIndex(root.selectedIndex)
            event.accepted = true
          }
        }

        Column {
          anchors.top: parent.top
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.topMargin: card.contentTopInset
          anchors.leftMargin: card.contentLeftInset
          anchors.rightMargin: card.contentRightInset
          spacing: root.contentSpacing

          Column {
            width: parent.width
            height: root.headerHeight
            spacing: Style.space(4)

            Text {
              text: "Choose coding agent"
              color: root.foreground
              font.family: root.fontFamily
              font.pixelSize: Style.font.heading
            }

            Text {
              text: "↑/↓ or j/k · Enter to launch · Esc to cancel"
              color: root.foreground
              opacity: 0.58
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
            }
          }

          ListView {
            id: agentList
            width: parent.width
            height: root.listHeight
            model: root.agents
            clip: true
            interactive: false

            delegate: Rectangle {
              property var agent: modelData
              width: agentList.width
              height: root.rowHeight
              radius: Style.cornerRadius
              color: index === root.selectedIndex ? root.selectedBackground : "transparent"

              Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: Style.spacing.rowPaddingX
                anchors.rightMargin: Style.spacing.rowPaddingX
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.space(2)

                Text {
                  text: agent.label
                  color: index === root.selectedIndex ? root.selectedText : root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                }

                Text {
                  text: agent.description || agent.command
                  color: index === root.selectedIndex ? root.selectedText : root.foreground
                  opacity: index === root.selectedIndex ? 0.82 : 0.52
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  elide: Text.ElideRight
                  width: parent.width
                }
              }

              MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: root.selectedIndex = index
                onClicked: root.activateIndex(index)
              }
            }

            Text {
              anchors.centerIn: parent
              visible: root.agents.length === 0
              text: "No enabled agents in agents.json"
              color: root.foreground
              opacity: 0.62
              font.family: root.fontFamily
              font.pixelSize: Style.font.body
            }
          }
        }
      }
    }
  }
}
