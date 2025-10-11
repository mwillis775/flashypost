import QtQuick 2.0

Flickable {
    id: flick
    anchors.fill: parent

    Rectangle {
        anchors.fill: parent
        color: "#1a1a1a"

        Column {
            anchors.centerIn: parent
            spacing: 50

            Image {
                source: "flashy-mascot.png"
                fillMode: Image.PreserveAspectFit
                width: 400
                height: 400
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: "💾 Installing Flashy OS..."
                font.pointSize: 24
                font.bold: true
                color: "#00FF00"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: "Your right to repair. Your right to own."
                font.pointSize: 16
                color: "#FFFFFF"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: "📦 No bloat • 🔓 No locks • 💚 100% Open Source"
                font.pointSize: 14
                color: "#00FF00"
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
