import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons as Commons
import "Arrival.js" as Arrival

Item {
    id: root
    property var shell: null
    readonly property string dir: Quickshell.env("HOME") + "/.local/state/omarchy/current/"
    readonly property string still: dir + "theme/backgrounds/0-cinder-sky.png"
    readonly property var names: ["violet","amber","teal"]
    property var states: [-1,-1,-1]
    property bool selected: false
    readonly property bool activeTheme: selected && !(shell && shell.sessionLocked)
    property int generation: 0
    property int settled: 0
    readonly property bool showFlags: activeTheme && settled === 3

    function reset() {
        generation++
        settled = 0
        states = [-1,-1,-1]
    }
    onActiveThemeChanged: reset()
    FileView {
        path: root.dir + "theme.name"
        watchChanges: true
        onFileChanged: { root.selected = false; reload() }
        onLoaded: root.selected = text().trim() === "cinder-sky"
        onLoadFailed: root.selected = false
    }
    FileView {
        path: root.dir + "theme.generation"
        watchChanges: true
        onFileChanged: { root.reset(); reload() }
    }

    // Sample quickly during transitions, slowly on a stable desktop.
    // A losing process can never release a newer activation.
    Process {
        id: check
        property int started: -1
        command: ["timeout","2","bash","-c","omarchy-shell shell themeIntroBusy && omarchy-shell shell selectedBackground && owe status && owe render-status"]
        stdout: StdioCollector {
            onStreamFinished: root.settled = Arrival.next(root.settled,root.generation,check.started,
                                                         root.activeTheme,Arrival.matches(text,root.still))
        }
        onExited: function(code, status) {
            if (code !== 0 && started === root.generation) root.settled = 0
        }
    }
    Timer {
        running: root.activeTheme
        interval: root.showFlags ? 3000 : 120
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!check.running) {
            check.started = root.generation
            check.running = true
        }
    }
    Repeater {
        model: root.names
        delegate: Item {
            id: probe
            required property string modelData
            required property int index
            function setStatus(value) {
                if (root.states[index] === value) return
                const next = root.states.slice()
                next[index] = value
                root.states = next
            }
            // Jobs share the lock. Only an exclusive probe can see them all finish.
            readonly property string runtime: Quickshell.env("XDG_RUNTIME_DIR") || ""
            Process {
                id: request
                property int started: -1
                command: ["flock", "-n", "-E", "77", "--",
                          probe.runtime + "/omarchy-job-" + probe.modelData + ".lock", "/usr/bin/true"]
                onExited: function(code, status) {
                    if (started === root.generation && root.showFlags)
                        probe.setStatus(code === 77 ? 1 : (code === 0 ? 0 : -1))
                }
            }
            Timer {
                interval: 1200
                repeat: true
                triggeredOnStart: true
                running: root.showFlags && probe.runtime.length > 0
                onTriggered: if (!request.running) {
                    request.started = root.generation
                    request.running = true
                }
            }
        }
    }
    Variants {
        model: Quickshell.screens
        delegate: PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            readonly property real fit: Math.max(modelData.width/1152,modelData.height/768)
            readonly property real px: (modelData.width-1152*fit)/2 + 560.5*fit
            readonly property real py: (modelData.height-768*fit)/2 + 418*fit
            anchors { top:true; left:true }
            margins.left: Math.max(0,Math.floor(px-51*fit))
            margins.top: Math.max(0,Math.floor(py-25*fit))
            implicitWidth: Math.ceil(102*fit+2)
            implicitHeight: Math.ceil(50*fit+2)
            visible: root.showFlags && root.states.indexOf(1) >= 0
            color: "transparent"
            mask: Region {}
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "cinder-sky-signals"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            Item {
                x: win.px-win.margins.left
                y: win.py-win.margins.top
                scale: win.fit
                Rectangle {
                    x:-27; y:-7; width:54; height:14; radius:4
                    border.width:0.95; border.color:"#bd7948"
                    gradient: Gradient {
                        GradientStop { position:0; color:"#8b5134" }
                        GradientStop { position:0.3; color:"#332630" }
                        GradientStop { position:1; color:"#150e17" }
                    }
                }
                Repeater {
                    model: ["#c597ff","#ffb14f","#49ffed"]
                    delegate: Item {
                        id: lamp
                        required property string modelData
                        required property int index
                        x: (index-1)*16
                        property real power: root.states[index]===1 ? 1 : 0
                        Behavior on power { NumberAnimation { duration: Commons.Style.duration(320) } }
                        Rectangle {
                            x:-5; y:-5; width:10; height:10; radius:5
                            border.width:0.8; border.color:"#77482a"; color:"#140e1b"
                        }
                        Canvas {
                            x:-20; y:-20; width:40; height:40
                            opacity: lamp.power
                            onPaint: {
                                const g=getContext("2d")
                                const flare=g.createRadialGradient(20,20,0,20,20,20)
                                flare.addColorStop(0,"#fffce2")
                                flare.addColorStop(0.14,lamp.modelData)
                                flare.addColorStop(0.23,Qt.alpha(lamp.modelData,0.55))
                                flare.addColorStop(1,Qt.alpha(lamp.modelData,0))
                                g.fillStyle=flare
                                g.fillRect(0,0,40,40)
                            }
                        }
                    }
                }
            }
        }
    }
}
