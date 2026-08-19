import QtQuick

// Design source for logo.png — the store's product logo.
//
// It is the widget's default style, drawn at logo scale: a vertical panel strip
// (tall on purpose, that is the whole thesis) with the hour in a heavy weight
// over the minute in a light one, and the accent rule between them.
//
// Typography rather than the seven-segment face on purpose: segments turn to
// mush below about 96 px because the gaps between them vanish, while these
// digits still read at 32. The store shows the logo small more often than large.
//
// Rendered offscreen with a Qt 6 QML runtime at 512x512.
Rectangle {
    id: logo

    property real side: 512
    readonly property string hour: "08"
    readonly property string minute: "30"

    width: side
    height: side
    color: "#1e2830"

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#364855" }
            GradientStop { position: 1.0; color: "#1b242b" }
        }
    }

    Rectangle {
        id: strip
        anchors.centerIn: parent
        width: Math.round(logo.side * 0.46)
        height: Math.round(logo.side * 0.88)
        radius: Math.round(width * 0.16)
        color: "#14181b"
    }

    Column {
        anchors.centerIn: parent
        spacing: Math.round(logo.side * 0.028)

        readonly property real w: strip.width - Math.round(logo.side * 0.105)
        readonly property real rule: Math.max(3, Math.round(logo.side * 0.030))

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: logo.hour
            color: "#ffffff"
            font.family: "Noto Sans"
            font.weight: Font.DemiBold
            font.pixelSize: Math.round(parent.w * 0.70)
            font.letterSpacing: -parent.w * 0.03
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.round(parent.w * 0.52)
            height: parent.rule
            radius: height / 2
            color: "#3daee9"
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: logo.minute
            color: "#ffffff"
            font.family: "Noto Sans"
            font.weight: Font.Light
            font.pixelSize: Math.round(parent.w * 0.66)
            font.letterSpacing: -parent.w * 0.03
        }
    }
}
