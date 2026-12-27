import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras

// The selected day and its events, shown beside the month view.
ColumnLayout {
    id: agenda

    // The MonthView whose selected day is listed.
    required property var calendar

    readonly property date dayStart: new Date(calendar.currentDate.getFullYear(),
        calendar.currentDate.getMonth(), calendar.currentDate.getDate())
    readonly property date dayEnd: new Date(dayStart.getFullYear(),
        dayStart.getMonth(), dayStart.getDate() + 1)

    function refresh() {
        eventList.model = calendar.daysModel.eventsForDate(calendar.currentDate);
    }

    // The time if it falls on the selected day or the night around it, so that
    // a party ending at 2:00 reads as such; otherwise the date.
    function timeOrDate(when) {
        const night = 12 * 60 * 60 * 1000;
        return when - dayStart >= -night && when - dayEnd <= night
            ? when.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
            : when.toLocaleDateString(Qt.locale(), Locale.ShortFormat);
    }

    spacing: 0

    Component.onCompleted: refresh()

    Connections {
        target: agenda.calendar
        function onCurrentDateChanged() { agenda.refresh(); }
    }

    Connections {
        target: agenda.calendar.daysModel
        function onAgendaUpdated(updatedDate) { agenda.refresh(); }
    }

    // As tall as the month view's own header, so the two line up.
    PlasmaExtras.PlasmoidHeading {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(implicitHeight, agenda.calendar.viewHeader?.height ?? 0)
        leftInset: 0
        rightInset: 0

        contentItem: ColumnLayout {
            spacing: 0

            Kirigami.Heading {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                text: agenda.calendar.currentDate.toLocaleDateString(Qt.locale(), Locale.LongFormat)
                elide: Text.ElideRight
            }

            Item { Layout.fillHeight: true }

            Kirigami.Heading {
                Layout.fillWidth: true
                Layout.leftMargin: Kirigami.Units.largeSpacing
                level: 2
                text: "Events"
                elide: Text.ElideRight
            }
        }
    }

    PlasmaComponents.ScrollView {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ListView {
            id: eventList

            clip: true

            PlasmaExtras.PlaceholderMessage {
                anchors.centerIn: parent
                width: parent.width - Kirigami.Units.gridUnit * 4
                visible: eventList.count === 0
                iconName: "checkmark"
                text: "No events on this day"
            }

            delegate: PlasmaComponents.ItemDelegate {
                id: event

                required property var modelData

                // Nothing worth printing if the event spans the whole day, or is
                // a bare date that arrives as midnight to midnight.
                readonly property bool timed: !modelData.isAllDay
                    && !(modelData.startDateTime <= agenda.dayStart
                        && (modelData.endDateTime >= agenda.dayEnd
                            || modelData.endDateTime <= agenda.dayStart))

                width: ListView.view.width
                leftPadding: Kirigami.Units.largeSpacing
                text: modelData.title

                contentItem: RowLayout {
                    spacing: Kirigami.Units.largeSpacing

                    Rectangle {
                        Layout.fillHeight: true
                        implicitWidth: Kirigami.Units.smallSpacing
                        visible: event.modelData.eventColor !== ""
                        color: visible ? event.modelData.eventColor : "transparent"
                    }

                    ColumnLayout {
                        Layout.alignment: Qt.AlignTop
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 3
                        visible: event.timed
                        spacing: 0

                        PlasmaComponents.Label {
                            Layout.alignment: Qt.AlignRight
                            text: agenda.timeOrDate(event.modelData.startDateTime)
                        }

                        PlasmaComponents.Label {
                            Layout.alignment: Qt.AlignRight
                            visible: event.modelData.endDateTime > event.modelData.startDateTime
                            text: agenda.timeOrDate(event.modelData.endDateTime)
                            opacity: 0.75
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: event.modelData.title
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                        }

                        Kirigami.SelectableLabel {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: event.modelData.description
                            wrapMode: Text.Wrap
                            onLinkActivated: link => Qt.openUrlExternally(link)
                        }
                    }
                }
            }
        }
    }
}
