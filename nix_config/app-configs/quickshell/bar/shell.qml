import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
Scope {
  id: root
  property var theme: DefaultTheme {}
  property string font: "Hack Nerd Font"
  property bool barVisible: true
  property var swayWorkspaces: []
  property string activeWindowTitle: ""

  function focusedTitle(node): string {
    for (const child of node.nodes || []) {
      const title = focusedTitle(child);
      if (title) return title;
    }
    for (const child of node.floating_nodes || []) {
      const title = focusedTitle(child);
      if (title) return title;
    }
    if (node.focused && node.type === "con")
      return node.name || node.app_id || "";
    return "";
  }

  Process {
    id: swayWorkspacesProc
    command: ["swaymsg", "-t", "get_workspaces", "-r"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          root.swayWorkspaces = JSON.parse(text).sort((a, b) => Number(a.num) - Number(b.num));
        }
        catch (error) { root.swayWorkspaces = []; }
      }
    }
  }

  Process {
    id: swayTreeProc
    command: ["swaymsg", "-t", "get_tree", "-r"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        try { root.activeWindowTitle = root.focusedTitle(JSON.parse(text)); }
        catch (error) { root.activeWindowTitle = ""; }
      }
    }
  }

  // MPRIS active player
  property var activePlayer: {
    const players = Mpris.players.values;
    if (!players || players.length === 0) return null;
    for (const p of players) {
      if (p.playbackState === MprisPlaybackState.Playing) return p;
    }
    return players[0];
  }

  IpcHandler {
    target: "bar"
    function toggle(): void { root.barVisible = !root.barVisible; }
  }

  PwObjectTracker {
    objects: [Pipewire.defaultAudioSink]
  }

  // Brightness state
  property real brightnessValue: 0
  property real brightnessMax: 1

  FileView {
    id: brightnessFile
    path: ""
    watchChanges: true
    onFileChanged: brightnessReadProc.running = true
  }

  Process {
    id: brightnessReadProc
    command: ["brightnessctl", "get"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        const val = parseInt(text.trim());
        if (!isNaN(val) && root.brightnessMax > 0)
          root.brightnessValue = val / root.brightnessMax;
      }
    }
  }

  Process {
    id: brightnessSetProc
    running: false
  }

  Process {
    id: pavucontrolProc
    command: ["pavucontrol"]
    running: false
  }

  Process {
    id: bluemanProc
    command: ["blueman-manager"]
    running: false
  }

  property string keyboardLayout: "US"

  Process {
    id: keyboardLayoutProc
    command: ["swaymsg", "-t", "get_inputs", "-r"]
    running: false
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const devices = JSON.parse(text);
          const keyboard = devices.find(device => device.type === "keyboard");
          if (!keyboard) return;
          const keymap = keyboard.xkb_active_layout_name ||
            keyboard.xkb_layout_names?.[keyboard.xkb_active_layout_index] || "US";
          const normalizedKeymap = keymap.toLowerCase();
          root.keyboardLayout = normalizedKeymap.includes("catalan") ? "CAT" :
            normalizedKeymap.includes("english") || normalizedKeymap === "us" ? "US" : keymap;
        } catch (error) {
          root.keyboardLayout = "US";
        }
      }
    }
  }

  Timer {
    interval: 1000
    running: true
    repeat: true
    onTriggered: {
      if (!swayWorkspacesProc.running) swayWorkspacesProc.running = true;
      if (!swayTreeProc.running) swayTreeProc.running = true;
      if (!keyboardLayoutProc.running) keyboardLayoutProc.running = true;
    }
  }

  Process {
    id: backlightDiscovery
    command: ["sh", "-c", "p=$(ls -d /sys/class/backlight/*/brightness 2>/dev/null | head -1); [ -n \"$p\" ] && echo \"$p\" && cat \"${p%brightness}max_brightness\""]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n");
        if (lines.length >= 2) {
          const max = parseInt(lines[1]);
          if (!isNaN(max) && max > 0) root.brightnessMax = max;
          brightnessFile.path = lines[0];
          brightnessReadProc.running = true;
        }
      }
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property var modelData
      screen: modelData
      visible: root.barVisible

      anchors {
        top: true
        left: true
        right: true
      }

      implicitHeight: 32
      color: root.theme.bgBase

      Item {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10

        // Left section: Time + Workspaces + Now Playing
        Row {
          id: leftSection
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          spacing: 8

          // Time
          Rectangle {
            height: 24
            width: timeDate.width + 16
            radius: 12
            color: root.theme.bgSurface

            Row {
              id: timeDate
              anchors.centerIn: parent
              spacing: 8

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: root.theme.accentPrimary
                font.pixelSize: 14
                font.family: root.font
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Time.timeString
                color: root.theme.textPrimary
                font.pixelSize: 12
                font.family: root.font
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Time.dateString
                color: root.theme.textSecondary
                font.pixelSize: 12
                font.family: root.font
              }
            }
          }

          // Workspaces
          Row {
            spacing: 4

            Repeater {
              model: root.swayWorkspaces

              Rectangle {
                id: wsPill
                required property var modelData
                property bool urgentBlink: false

                Accessible.role: Accessible.Button
                Accessible.name: "Workspace " + modelData.num + (modelData.focused ? ", active" : "") + (modelData.urgent ? ", urgent" : "")

                width: modelData.focused ? 32 : 24
                height: 24
                radius: 12
                color: modelData.focused ? root.theme.accentPrimary :
                       modelData.urgent && urgentBlink ? root.theme.accentRed : root.theme.bgSurface

                Behavior on color {
                  ColorAnimation { duration: 150 }
                }

                SequentialAnimation {
                  loops: Animation.Infinite
                  running: wsPill.modelData.urgent && !wsPill.modelData.focused

                  PropertyAction { target: wsPill; property: "urgentBlink"; value: true }
                  PauseAnimation { duration: 500 }
                  PropertyAction { target: wsPill; property: "urgentBlink"; value: false }
                  PauseAnimation { duration: 500 }

                  onStopped: wsPill.urgentBlink = false
                }

                Text {
                  anchors.centerIn: parent
                  text: wsPill.modelData.num
                  color: wsPill.modelData.focused ? root.theme.bgBase : root.theme.textPrimary
                  font.pixelSize: 11
                  font.family: root.font
                  font.bold: wsPill.modelData.focused
                }

                MouseArea {
                  anchors.fill: parent
                  onClicked: Quickshell.execDetached(["swaymsg", "workspace", "number", String(wsPill.modelData.num)])
                }

                Behavior on width {
                  NumberAnimation { duration: 150 }
                }
              }
            }
          }

          // Now Playing
          Rectangle {
            height: 24
            width: nowPlayingContent.width + 16
            radius: 12
            color: root.theme.bgSurface
            visible: root.activePlayer !== null

            Accessible.role: Accessible.Button
            Accessible.name: {
              if (!root.activePlayer) return "No media";
              const artist = root.activePlayer.trackArtist || "";
              const title = root.activePlayer.trackTitle || "";
              return "Now playing: " + (artist ? artist + " - " : "") + title;
            }

            Row {
              id: nowPlayingContent
              anchors.verticalCenter: parent.verticalCenter
              anchors.left: parent.left
              anchors.leftMargin: 8
              spacing: 6

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.activePlayer && root.activePlayer.isPlaying ? "󰏤" : "󰐊"
                color: root.theme.accentPrimary
                font.pixelSize: 14
                font.family: root.font
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                  if (!root.activePlayer) return "";
                  const artist = root.activePlayer.trackArtist || "";
                  const title = root.activePlayer.trackTitle || "";
                  return artist ? artist + " - " + title : title;
                }
                color: root.theme.textPrimary
                font.pixelSize: 11
                font.family: root.font
                elide: Text.ElideRight
                width: Math.min(implicitWidth, 200)
              }
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: root.activePlayer.togglePlaying()
            }
          }
        }

        // Center section: Window Title (truly centered in bar)
        Item {
          id: titleSection
          anchors.centerIn: parent
          anchors.verticalCenter: undefined
          anchors.top: parent.top
          height: 32
          width: Math.max(80, parent.width - 2 * Math.max(leftSection.width, rightSection.width) - 32)

          Text {
            Accessible.role: Accessible.StaticText
            Accessible.name: "Active window: " + text
            text: root.activeWindowTitle || "\\('-')/"
            color: root.theme.textPrimary
            font.pixelSize: 13
            font.family: root.font
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            width: parent.width
            anchors.centerIn: parent
          }

        }

        // Right section: System Info + System Tray
        Row {
          id: rightSection
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: 8

          // Keyboard layout
          Rectangle {
            height: 24
            width: keyboardContent.width + 12
            radius: 12
            color: root.theme.bgSurface

            Accessible.role: Accessible.StaticText
            Accessible.name: "Keyboard layout: " + root.keyboardLayout

            Row {
              id: keyboardContent
              anchors.centerIn: parent
              spacing: 6

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "󰌌"
                color: root.theme.accentCyan
                font.pixelSize: 14
                font.family: root.font
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.keyboardLayout
                color: root.theme.textPrimary
                font.pixelSize: 11
                font.family: root.font
              }
            }
          }

          // Volume
          Rectangle {
            height: 24
            width: volContent.width + 12
            radius: 12
            color: root.theme.bgSurface

            Accessible.role: Accessible.StaticText
            Accessible.name: {
              const sink = Pipewire.defaultAudioSink;
              if (!sink || !sink.audio) return "Volume";
              if (sink.audio.muted) return "Volume: muted";
              return "Volume: " + Math.round(sink.audio.volume * 100) + "%";
            }

            Row {
              id: volContent
              anchors.centerIn: parent
              spacing: 6

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                  const sink = Pipewire.defaultAudioSink;
                  if (!sink || !sink.audio || sink.audio.muted || sink.audio.volume <= 0) return "󰖁";
                  if (sink.audio.volume < 0.33) return "󰕿";
                  if (sink.audio.volume < 0.66) return "󰖀";
                  return "󰕾";
                }
                color: {
                  const sink = Pipewire.defaultAudioSink;
                  if (!sink || !sink.audio || sink.audio.muted) return root.theme.textMuted;
                  return root.theme.accentPrimary;
                }
                font.pixelSize: 14
                font.family: root.font
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                  const sink = Pipewire.defaultAudioSink;
                  if (!sink || !sink.audio) return "–";
                  if (sink.audio.muted) return "Mute";
                  return Math.round(sink.audio.volume * 100) + "%";
                }
                color: root.theme.textPrimary
                font.pixelSize: 11
                font.family: root.font
              }
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              acceptedButtons: Qt.LeftButton
              onClicked: pavucontrolProc.running = true
              onWheel: (wheel) => {
                const sink = Pipewire.defaultAudioSink;
                if (!sink || !sink.audio) return;
                const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                sink.audio.volume = Math.max(0, Math.min(1.0, sink.audio.volume + delta));
              }
            }
          }

          // Bluetooth
          Rectangle {
            height: 24
            width: bluetoothContent.width + 12
            radius: 12
            color: root.theme.bgSurface

            Accessible.role: Accessible.Button
            Accessible.name: "Bluetooth"

            Row {
              id: bluetoothContent
              anchors.centerIn: parent
              spacing: 6

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "󰂯"
                color: root.theme.accentCyan
                font.pixelSize: 14
                font.family: root.font
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: root.theme.textPrimary
                font.pixelSize: 11
                font.family: root.font
              }
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onClicked: bluemanProc.running = true
            }
          }

          // Brightness
          Rectangle {
            height: 24
            width: brightContent.width + 12
            radius: 12
            color: root.theme.bgSurface
            visible: SystemInfo.isLaptop && brightnessFile.path !== ""

            Accessible.role: Accessible.StaticText
            Accessible.name: "Brightness: " + Math.round(root.brightnessValue * 100) + "%"

            Row {
              id: brightContent
              anchors.centerIn: parent
              spacing: 6

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "󰃠"
                color: root.theme.accentOrange
                font.pixelSize: 14
                font.family: root.font
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(root.brightnessValue * 100) + "%"
                color: root.theme.textPrimary
                font.pixelSize: 11
                font.family: root.font
              }
            }

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.PointingHandCursor
              onWheel: (wheel) => {
                brightnessSetProc.command = wheel.angleDelta.y > 0
                  ? ["brightnessctl", "set", "5%+"]
                  : ["brightnessctl", "set", "5%-"];
                brightnessSetProc.running = true;
              }
            }
          }

          // Battery
          Rectangle {
            height: 24
            width: batteryContent.width + 12
            radius: 12
            color: root.theme.bgSurface
            visible: SystemInfo.isLaptop

            Accessible.role: Accessible.StaticText
            Accessible.name: "Battery: " + SystemInfo.batteryLevel + ", " + SystemInfo.batteryStatus

            Row {
              id: batteryContent
              anchors.centerIn: parent
              spacing: 6

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: SystemInfo.batteryIcon
                color: sysInfo.batteryColor
                font.pixelSize: 14
                font.family: root.font
              }

              Text {
                anchors.verticalCenter: parent.verticalCenter
                text: SystemInfo.batteryLevel
                color: root.theme.textPrimary
                font.pixelSize: 11
                font.family: root.font
              }

              Text {
                visible: SystemInfo.batteryCharging
                anchors.verticalCenter: parent.verticalCenter
                text: "Charging"
                color: root.theme.accentGreen
                font.pixelSize: 11
                font.family: root.font
              }
            }
          }

          // System Info
          Row {
            id: sysInfo

            readonly property color batteryColor: {
              if (SystemInfo.batteryCharging) return root.theme.accentGreen;
              if (SystemInfo.batteryLevelRaw > 20) return root.theme.batteryGood;
              if (SystemInfo.batteryLevelRaw > 10) return root.theme.batteryWarning;
              return root.theme.batteryCritical;
            }

            spacing: 4

            // CPU
            Rectangle {
              height: 24
              width: cpuContent.width + 12
              radius: 12
              color: root.theme.bgSurface
              Accessible.role: Accessible.StaticText
              Accessible.name: "CPU: " + SystemInfo.cpuUsage

              Row {
                id: cpuContent
                anchors.centerIn: parent
                spacing: 6

                Text {
                  anchors.verticalCenter: parent.verticalCenter
                  text: "󰻠"
                  color: root.theme.accentOrange
                  font.pixelSize: 14
                  font.family: root.font
                }
                Text {
                  anchors.verticalCenter: parent.verticalCenter
                  text: SystemInfo.cpuUsage
                  color: root.theme.textPrimary
                  font.pixelSize: 11
                  font.family: root.font
                }
              }
            }

            // Memory
            Rectangle {
              height: 24
              width: memContent.width + 12
              radius: 12
              color: root.theme.bgSurface
              Accessible.role: Accessible.StaticText
              Accessible.name: "Memory: " + SystemInfo.memoryUsage

              Row {
                id: memContent
                anchors.centerIn: parent
                spacing: 6

                Text {
                  anchors.verticalCenter: parent.verticalCenter
                  text: "󰍛"
                  color: root.theme.accentCyan
                  font.pixelSize: 14
                  font.family: root.font
                }
                Text {
                  anchors.verticalCenter: parent.verticalCenter
                  text: SystemInfo.memoryUsage
                  color: root.theme.textPrimary
                  font.pixelSize: 11
                  font.family: root.font
                }
              }
            }

            // Network
            Rectangle {
              height: 24
              width: netContent.width + 12
              radius: 12
              color: root.theme.bgSurface
              Accessible.role: Accessible.StaticText
              Accessible.name: {
                if (SystemInfo.networkType === "both") return "Network: Ethernet " + SystemInfo.ethernetIp + ", WiFi " + SystemInfo.wifiIp
                if (SystemInfo.networkType === "ethernet") return "Network: Ethernet " + SystemInfo.ethernetIp
                if (SystemInfo.networkType === "wifi") return "Network: WiFi " + SystemInfo.wifiIp
                return "Network: Disconnected"
              }

              Row {
                id: netContent
                anchors.centerIn: parent
                spacing: 6

                Text {
                  visible: SystemInfo.ethernetIp !== ""
                  anchors.verticalCenter: parent.verticalCenter
                  text: "󰈀"
                  color: root.theme.accentGreen
                  font.pixelSize: 14
                  font.family: root.font
                }
                Text {
                  visible: SystemInfo.ethernetIp !== ""
                  anchors.verticalCenter: parent.verticalCenter
                  text: SystemInfo.ethernetIp
                  color: root.theme.textPrimary
                  font.pixelSize: 11
                  font.family: root.font
                }
                Text {
                  visible: SystemInfo.wifiIp !== ""
                  anchors.verticalCenter: parent.verticalCenter
                  text: "󰖩"
                  color: root.theme.accentGreen
                  font.pixelSize: 14
                  font.family: root.font
                }
                Text {
                  visible: SystemInfo.wifiIp !== ""
                  anchors.verticalCenter: parent.verticalCenter
                  text: SystemInfo.wifiIp
                  color: root.theme.textPrimary
                  font.pixelSize: 11
                  font.family: root.font
                }
                Text {
                  visible: SystemInfo.networkType === "disconnected"
                  anchors.verticalCenter: parent.verticalCenter
                  text: "󰖪"
                  color: root.theme.textMuted
                  font.pixelSize: 14
                  font.family: root.font
                }
              }
            }
          }
        }
      }
    }

  }
}