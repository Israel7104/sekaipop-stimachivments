import QtQuick
import QtQuick.Layouts

Item {
    id: root
    required property var host

    readonly property var svc: host.service
    readonly property int maxRows: Math.max(1, host.settings.maxShown || 5)
    readonly property real progress: svc && svc.totalCount > 0 ? svc.unlockedCount / svc.totalCount : 0

    implicitWidth: 300
    implicitHeight: Math.max(110, contentCol.implicitHeight + 28)

    ColumnLayout {
        id: contentCol
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8

        // Cabecera
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: "sports_esports"
                font.family: host.theme.iconFont
                font.pixelSize: 20
                color: svc && svc.gameId ? host.theme.accentMint : host.theme.pInkSub
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    Layout.fillWidth: true
                    text: svc && svc.gameName ? svc.gameName : "Steam"
                    color: host.theme.pInk
                    font.family: host.theme.fontFamily
                    font.bold: true
                    font.pixelSize: 13
                    elide: Text.ElideRight
                }

                Text {
                    text: {
                        if (!svc) return "Iniciando…"
                        if (svc.errorMsg) return svc.errorMsg
                        if (!svc.gameId) return "Sin juego activo"
                        return svc.unlockedCount + " / " + svc.totalCount + " logros (" + Math.round(root.progress * 100) + "%)"
                    }
                    color: svc && svc.errorMsg ? host.theme.warnFill : host.theme.pInkSub
                    font.family: host.theme.fontFamily
                    font.pixelSize: 11
                }
            }

            // Botón de refresco manual
            Rectangle {
                width: 24
                height: 24
                radius: 6
                color: refreshArea.containsMouse ? host.theme.pSurfaceHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "refresh"
                    font.family: host.theme.iconFont
                    font.pixelSize: 16
                    color: host.theme.pInkSub
                }

                MouseArea {
                    id: refreshArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        host.reloadSecrets()
                        if (svc) svc.refresh()
                    }
                }
            }
        }

        // Barra de progreso
        Rectangle {
            visible: svc && svc.totalCount > 0
            Layout.fillWidth: true
            height: 6
            radius: 3
            color: host.theme.pSurfaceDivider

            Rectangle {
                width: parent.width * root.progress
                height: parent.height
                radius: 3
                color: host.theme.accentMint

                Behavior on width { NumberAnimation { duration: 250 } }
            }
        }

        // Lista de logros
        ColumnLayout {
            visible: svc && svc.achievements.length > 0
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: svc ? Math.min(svc.achievements.length, root.maxRows) : 0

                delegate: RowLayout {
                    required property int index
                    readonly property var ach: svc.achievements[index]
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 5
                        color: host.theme.pSurfaceDivider
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: ach.icon || ""
                            fillMode: Image.PreserveAspectCrop
                            visible: ach.icon !== ""
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: ach.icon === ""
                            text: ach.achieved ? "emoji_events" : "lock"
                            font.family: host.theme.iconFont
                            font.pixelSize: 16
                            color: ach.achieved ? host.theme.accentMint : host.theme.pInkSub
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            Layout.fillWidth: true
                            text: ach.name
                            color: ach.achieved ? host.theme.pInk : host.theme.pInkSub
                            font.family: host.theme.fontFamily
                            font.pixelSize: 12
                            font.bold: ach.achieved
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: ach.description !== ""
                            text: ach.description
                            color: host.theme.pInkSub
                            font.family: host.theme.fontFamily
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}