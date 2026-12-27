import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.calendar as PlasmaCalendar

// Which calendar plugins feed the popup. A page of its own so that a missing
// calendar module cannot take the main settings page down with it.
Kirigami.FormLayout {
    id: page

    property var cfg_enabledCalendarPlugins: []

    PlasmaCalendar.EventPluginsManager {
        id: pluginsManager

        // Marks the plugins as enabled without loading them.
        Component.onCompleted: populateEnabledPluginsList(Plasmoid.configuration.enabledCalendarPlugins)
    }

    ColumnLayout {
        Kirigami.FormData.label: "Show events from:"
        Kirigami.FormData.buddyFor: children[0]

        Repeater {
            model: pluginsManager.model

            delegate: QQC2.CheckBox {
                required property var model

                text: model.display
                checked: model.checked
                onToggled: {
                    model.checked = checked;
                    page.cfg_enabledCalendarPlugins = pluginsManager.enabledPlugins;
                }
            }
        }
    }

    QQC2.Label {
        text: "The same plugins the built-in digital clock uses. Those with settings of "
            + "their own get a page in this dialog once enabled and applied. Calendar "
            + "accounts (CalDAV, Nextcloud, …) come from the PIM events plugin, which "
            + "is part of kdepim-addons."
        font: Kirigami.Theme.smallFont
        opacity: 0.7
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 20
    }
}
