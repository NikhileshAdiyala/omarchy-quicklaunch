import QtQuick
import Quickshell
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Four one-click launch slots. Click an empty slot (or right-click any slot)
// to assign an installed app; left-click a filled slot to launch it;
// middle-click clears it. Assignments persist as {apps:[id,id,id,id]} on
// this widget's own shell.json layout entry via bar.shell.updateEntryInline,
// the same mechanism the built-in tray uses for its pinned/hidden lists.
BarWidget {
  id: root
  moduleName: "hotshotpotluckydragon.quicklaunch"

  readonly property var appLibrary: root.bar && root.bar.shell ? root.bar.shell.appLibrary : null
  readonly property var apps: Model.normalizeApps(root.setting("apps", []))
  readonly property int slotSize: Style.bar.iconSlot
  readonly property int slotGap: Style.space(2)
  readonly property color foreground: root.bar ? root.bar.foreground : Color.foreground
  readonly property string fontFamily: root.bar ? root.bar.fontFamily : Style.font.family

  property int pickerIndex: -1
  property bool pickerOpen: false
  property string pickerFilter: ""

  readonly property var pickerResults: root.appLibrary
    ? root.appLibrary.sortedEntries(root.pickerFilter)
    : root.fallbackResults(root.pickerFilter)

  function setSlot(index, desktopId) {
    if (!root.bar || !root.bar.shell || typeof root.bar.shell.updateEntryInline !== "function") return
    root.bar.shell.updateEntryInline(root.moduleName, { apps: Model.withSlot(root.apps, index, desktopId) })
  }

  function entryFor(desktopId) {
    return desktopId ? DesktopEntries.byId(desktopId) : null
  }

  function iconFor(entry) {
    if (!entry) return ""
    if (root.appLibrary) return root.appLibrary.iconSource(entry.icon)
    var themed = Quickshell.iconPath(entry.icon, true)
    return themed.length > 0 ? themed : ""
  }

  function labelFor(entry, index) {
    if (!entry) return "Set app " + (index + 1)
    return root.appLibrary ? root.appLibrary.entryName(entry) : String(entry.name || entry.id || "")
  }

  function launchSlot(desktopId) {
    var entry = root.entryFor(desktopId)
    if (!entry) return
    if (root.appLibrary) root.appLibrary.launch(entry.id, root.labelFor(entry, 0))
    else entry.execute()
  }

  function openPicker(index) {
    root.pickerIndex = index
    root.pickerFilter = ""
    root.pickerOpen = true
    Qt.callLater(function() {
      if (pickerSearch.visible) {
        pickerSearch.forceActiveFocus()
        pickerSearch.selectAll()
      }
    })
  }

  function closePicker() {
    root.pickerOpen = false
  }

  // Used only if the host shell hasn't wired up appLibrary yet (e.g. a beat
  // during startup) so the picker still lists something.
  function fallbackResults(query) {
    var raw = DesktopEntries.applications.values || []
    var q = String(query || "").trim().toLowerCase()
    var rows = []
    for (var i = 0; i < raw.length; i++) {
      var entry = raw[i]
      if (!entry || entry.noDisplay) continue
      var name = String(entry.name || entry.id || "")
      if (!name) continue
      if (q && name.toLowerCase().indexOf(q) < 0) continue
      rows.push({ entry: entry, name: name })
    }
    rows.sort(function(a, b) {
      var an = a.name.toLowerCase(), bn = b.name.toLowerCase()
      return an < bn ? -1 : an > bn ? 1 : 0
    })
    return rows
  }

  visible: true
  implicitWidth: root.vertical ? root.barSize : slotsLayout.implicitWidth
  implicitHeight: root.vertical ? slotsLayout.implicitHeight : root.barSize

  Loader {
    id: slotsLayout
    anchors.centerIn: parent
    sourceComponent: root.vertical ? verticalSlots : horizontalSlots
  }

  Component {
    id: horizontalSlots
    Row {
      spacing: root.slotGap
      Repeater {
        model: 4
        SlotButton {}
      }
    }
  }

  Component {
    id: verticalSlots
    Column {
      spacing: root.slotGap
      Repeater {
        model: 4
        SlotButton {}
      }
    }
  }

  component SlotButton: Item {
    id: slot
    required property int modelData
    readonly property int index: slot.modelData
    readonly property string desktopId: slot.index >= 0 && slot.index < root.apps.length ? root.apps[slot.index] : ""
    readonly property var entry: root.entryFor(slot.desktopId)
    readonly property bool assigned: slot.entry !== null
    readonly property string label: root.labelFor(slot.entry, slot.index)

    implicitWidth: root.slotSize
    implicitHeight: root.slotSize

    Rectangle {
      anchors.fill: parent
      radius: Style.cornerRadius
      color: mouseArea.containsMouse ? Style.hoverFillFor(root.foreground, Color.accent) : "transparent"
    }

    Image {
      id: slotIcon
      visible: slot.assigned && status === Image.Ready
      anchors.centerIn: parent
      width: Style.space(18)
      height: Style.space(18)
      fillMode: Image.PreserveAspectFit
      sourceSize.width: width * Screen.devicePixelRatio
      sourceSize.height: height * Screen.devicePixelRatio
      source: root.iconFor(slot.entry)
      asynchronous: true
    }

    Text {
      visible: !slotIcon.visible
      anchors.centerIn: parent
      text: slot.assigned ? (slot.label.charAt(0).toUpperCase() || "?") : "+"
      color: root.foreground
      opacity: slot.assigned ? 1 : 0.45
      font.family: root.fontFamily
      font.pixelSize: Style.bar.iconFont
      font.bold: slot.assigned
    }

    MouseArea {
      id: mouseArea
      anchors.fill: parent
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
      cursorShape: Qt.PointingHandCursor
      onEntered: if (root.bar) root.bar.showTooltip(slot, slot.label)
      onExited: if (root.bar) root.bar.hideTooltip(slot)
      onClicked: function(mouse) {
        if (mouse.button === Qt.RightButton) root.openPicker(slot.index)
        else if (mouse.button === Qt.MiddleButton) { if (slot.assigned) root.setSlot(slot.index, "") }
        else if (slot.assigned) root.launchSlot(slot.desktopId)
        else root.openPicker(slot.index)
      }
    }
  }

  PopupCard {
    id: picker
    anchorItem: root
    owner: root
    bar: root.bar
    open: root.pickerOpen
    contentWidth: picker.fittedContentWidth(Style.space(280))
    contentHeight: picker.fittedContentHeight(pickerColumn.implicitHeight, Style.space(360))
    onOpenChanged: if (!open) { root.pickerOpen = false; root.pickerFilter = "" }

    Column {
      id: pickerColumn
      width: parent.width
      spacing: Style.space(8)

      Text {
        width: parent.width
        text: root.pickerIndex >= 0 ? "Choose an app for slot " + (root.pickerIndex + 1) : "Choose an app"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        font.bold: true
        elide: Text.ElideRight
      }

      TextField {
        id: pickerSearch
        width: parent.width
        placeholderText: "Search apps…"
        foreground: root.foreground
        font.family: root.fontFamily
        text: root.pickerFilter
        onTextChanged: root.pickerFilter = text

        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape) {
            root.closePicker()
            event.accepted = true
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (root.pickerResults.length > 0) {
              root.setSlot(root.pickerIndex, String(root.pickerResults[0].entry.id || ""))
              root.closePicker()
            }
            event.accepted = true
          }
        }
      }

      Item {
        width: parent.width
        height: Style.space(260)

        ListView {
          id: pickerList
          anchors.fill: parent
          clip: true
          model: root.pickerResults
          spacing: Style.space(2)
          boundsBehavior: Flickable.StopAtBounds

          delegate: Rectangle {
            id: pickerRow
            required property var modelData
            width: pickerList.width
            height: Style.space(34)
            radius: Style.cornerRadius
            color: pickerRowArea.containsMouse ? Style.hoverFillFor(root.foreground, Color.accent) : "transparent"

            Image {
              id: pickerRowIcon
              anchors.verticalCenter: parent.verticalCenter
              anchors.left: parent.left
              anchors.leftMargin: Style.space(8)
              width: Style.space(20)
              height: Style.space(20)
              fillMode: Image.PreserveAspectFit
              sourceSize.width: width * Screen.devicePixelRatio
              sourceSize.height: height * Screen.devicePixelRatio
              source: root.appLibrary ? root.appLibrary.iconSource(pickerRow.modelData.entry.icon) : ""
              asynchronous: true
            }

            Text {
              anchors.verticalCenter: parent.verticalCenter
              anchors.left: pickerRowIcon.right
              anchors.leftMargin: Style.space(8)
              anchors.right: parent.right
              anchors.rightMargin: Style.space(8)
              text: pickerRow.modelData.entry.name || pickerRow.modelData.entry.id || ""
              color: root.foreground
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
              elide: Text.ElideRight
            }

            MouseArea {
              id: pickerRowArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                root.setSlot(root.pickerIndex, String(pickerRow.modelData.entry.id || ""))
                root.closePicker()
              }
            }
          }
        }

        Text {
          anchors.centerIn: parent
          visible: pickerList.count === 0
          text: "No apps found"
          color: Qt.darker(root.foreground, 1.5)
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          font.italic: true
        }
      }
    }
  }
}
