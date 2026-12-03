
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root

    implicitWidth: 290
    implicitHeight: 790

    property string monitorError: ""
    property var monitor: ({})

    function formatBytes(value) {
        if (value === undefined || value === null)
            return "--"

        var n = Number(value)
        if (!isFinite(n))
            return "--"

        var units = ["B", "KiB", "MiB", "GiB", "TiB"]
        var i = 0

        while (n >= 1024 && i < units.length - 1) {
            n /= 1024
            i++
        }

        return n.toFixed(i === 0 ? 0 : 2) + " " + units[i]
    }

    function formatSpeed(value) {
        return formatBytes(value) + "/s"
    }

    function formatUptime(seconds) {
        var s = Number(seconds) || 0
        var days = Math.floor(s / 86400)
        var hours = Math.floor((s % 86400) / 3600)
        var minutes = Math.floor((s % 3600) / 60)
        var secs = Math.floor(s % 60)

        if (days > 0)
            return days + "d " + hours + "h " + minutes + "m"

        return hours + "h " + minutes + "m " + secs + "s"
    }

    function updateMonitor(jsonText) {
        try {
            var parsed = JSON.parse(jsonText)

            if (parsed.cpu && parsed.memory) {
                monitor = parsed
                monitorError = ""
            } else {
                monitorError = "Incomplete monitor data"
            }
        } catch (e) {
            monitorError = "JSON error: " + e
        }
    }

    Plasma5Support.DataSource {
        id: monitorSource

        engine: "executable"
        interval: 2000

        connectedSources: [
            "python3 /home/moatezborji/Projects/vexil/scripts/monitor.py"
        ]

        onNewData: function(sourceName, data) {
            if (data["stdout"])
                root.updateMonitor(data["stdout"])

            if (data["stderr"])
                console.log("VEXIL monitor error:", data["stderr"])
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#D9081020"
        border.color: "#70d7d8e8"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 13
            spacing: 7

            // HEADER
            Text {
                Layout.fillWidth: true
                text: "Vexil OS 0.1 alfa"
                color: "#E9A23B"
                font.pixelSize: 17
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }

            Rectangle {
                Layout.fillWidth: true
                height: 2
                color: "#D9D76A"
            }

            // SYSTEM
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                Text {
                    text: "SYSTEM"
                    color: "#7898C9"
                    font.pixelSize: 11
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Kernel"
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.monitor.kernel || "Loading..."
                        color: "#D8DCE8"
                        font.pixelSize: 10
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "OS"
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "Vexil OS 0.1"
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Uptime"
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.monitor.uptime !== undefined
                              ? root.formatUptime(root.monitor.uptime)
                              : "Loading..."
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#A5C6C4"
            }

            // MEMORY
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "MEMORY"
                    color: "#7898C9"
                    font.pixelSize: 11
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: root.monitor.memory
                              ? "RAM · " + root.formatBytes(root.monitor.memory.used)
                                + " / " + root.formatBytes(root.monitor.memory.total)
                              : "RAM · Loading..."
                        color: "#D8DCE8"
                        font.pixelSize: 10
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.monitor.memory
                              ? root.monitor.memory.percent + "%"
                              : "--"
                        color: "#D9D76A"
                        font.pixelSize: 11
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 5
                    radius: 2
                    color: "#354354"

                    Rectangle {
                        width: parent.width *
                               Math.max(0, Math.min(100,
                               root.monitor.memory
                               ? root.monitor.memory.percent : 0)) / 100
                        height: parent.height
                        radius: 2
                        color: "#D9D76A"
                    }
                }

                Repeater {
                    model: [
                        {label: "Buffers", key: "buffers"},
                        {label: "Cache", key: "cache"},
                        {label: "Free", key: "free"}
                    ]

                    delegate: RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: modelData.label
                            color: "#D8DCE8"
                            font.pixelSize: 11
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: root.monitor.memory
                                  ? root.formatBytes(root.monitor.memory[modelData.key])
                                  : "--"
                            color: "#D8DCE8"
                            font.pixelSize: 11
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "Swap"
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.monitor.memory
                              ? root.formatBytes(root.monitor.memory.swap_used)
                                + " / " + root.formatBytes(root.monitor.memory.swap_total)
                              : "--"
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#A5C6C4"
            }

            // ZRAM
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "zRAM (COMPRESSED RAM)"
                    color: "#7898C9"
                    font.pixelSize: 11
                }

                Repeater {
                    model: ["Data", "Compressed", "Algorithm"]

                    delegate: RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: modelData
                            color: "#D8DCE8"
                            font.pixelSize: 11
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: {
                                if (!root.monitor.zram ||
                                    !root.monitor.zram.available)
                                    return "Unavailable"

                                if (modelData === "Data")
                                    return root.formatBytes(root.monitor.zram.data)

                                if (modelData === "Compressed")
                                    return root.formatBytes(root.monitor.zram.compressed)

                                var algorithm = root.monitor.zram.algorithm
                                var match = algorithm.match(/\[([^\]]+)\]/)
                                return match ? match[1] : algorithm
                            }
                            color: "#D8DCE8"
                            font.pixelSize: 10
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#A5C6C4"
            }

            // CPU
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: "CPU"
                    color: "#7898C9"
                    font.pixelSize: 11
                }

                Text {
                    Layout.fillWidth: true
                    text: root.monitor.cpu
                          ? root.monitor.cpu.name + " · "
                            + root.monitor.cpu.total + "%"
                          : "Processor · Loading..."
                    color: "#D8DCE8"
                    font.pixelSize: 10
                    wrapMode: Text.Wrap
                }

                Repeater {
                    model: root.monitor.cpu
                           ? root.monitor.cpu.cores
                           : [0, 0, 0, 0, 0, 0, 0, 0]

                    delegate: RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "Core " + index
                            color: "#D8DCE8"
                            font.pixelSize: 10
                            Layout.preferredWidth: 48
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 12
                            color: "#142332"
                            border.color: "#A5C6C4"
                            border.width: 1

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: parent.width *
                                       Math.max(0, Math.min(100, Number(modelData))) / 100
                                color: "#8BCF9B"
                            }
                        }

                        Text {
                            text: Number(modelData).toFixed(0) + "%"
                            color: "#D8DCE8"
                            font.pixelSize: 9
                            Layout.preferredWidth: 27
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#A5C6C4"
            }

            // NETWORK
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "NETWORK"
                    color: "#7898C9"
                    font.pixelSize: 11
                }

                Text {
                    Layout.fillWidth: true
                    text: root.monitor.network
                          ? root.monitor.network.interface
                            + " · " + root.monitor.network.ip
                          : "Wi-Fi · Loading..."
                    color: "#D8DCE8"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "↓ Download"
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.monitor.network
                              ? root.formatSpeed(root.monitor.network.download)
                              : "--"
                        color: "#D8DCE8"
                        font.pixelSize: 10
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "↑ Upload"
                        color: "#D8DCE8"
                        font.pixelSize: 11
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.monitor.network
                              ? root.formatSpeed(root.monitor.network.upload)
                              : "--"
                        color: "#D8DCE8"
                        font.pixelSize: 10
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#A5C6C4"
            }

            // DISKS
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: "DISKS"
                    color: "#7898C9"
                    font.pixelSize: 11
                }

                Repeater {
                    model: [
                        {label: "ROOT (/)", key: "root"},
                        {label: "HOME (/home)", key: "home"}
                    ]

                    delegate: ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: modelData.label
                                color: "#D8DCE8"
                                font.pixelSize: 11
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: root.monitor.disks &&
                                      root.monitor.disks[modelData.key]
                                      ? root.monitor.disks[modelData.key].percent + "%"
                                      : "--"
                                color: "#D9D76A"
                                font.pixelSize: 10
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.monitor.disks &&
                                  root.monitor.disks[modelData.key]
                                  ? root.formatBytes(root.monitor.disks[modelData.key].used)
                                    + " / "
                                    + root.formatBytes(root.monitor.disks[modelData.key].total)
                                  : "-- / --"
                            color: "#D9D76A"
                            font.pixelSize: 10
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: root.monitorError !== ""
                      ? root.monitorError
                      : "VEXIL SYSTEM MONITOR · 0.1 ALFA"
                color: root.monitorError !== "" ? "#FF7777" : "#7898C9"
                font.pixelSize: 9
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
            }

            Item { Layout.fillHeight: true }
        }
    }
}
