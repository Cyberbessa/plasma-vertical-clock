import QtQuick
import org.kde.plasma.configuration
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.calendar as PlasmaCalendar

// One settings page per enabled calendar plugin that brings its own, such as
// the calendar picker of the PIM events plugin.
//
// Created from config.qml at runtime rather than imported there, for the same
// reason CalendarPopup.qml sits behind a Loader: if the calendar module is
// missing, only these pages go missing and the settings dialog still opens.
Instantiator {
    id: categories

    required property ConfigModel configModel

    readonly property PlasmaCalendar.EventPluginsManager manager: PlasmaCalendar.EventPluginsManager {
        Component.onCompleted: populateEnabledPluginsList(Plasmoid.configuration.enabledCalendarPlugins)
    }

    model: manager.model

    delegate: ConfigCategory {
        required property var model

        name: model.display
        icon: model.decoration
        source: model.configUi ?? ""
        visible: Plasmoid.configuration.enabledCalendarPlugins.indexOf(model.pluginId) > -1

        // Newer Plasma lets a plugin name its page as module and component
        // instead of a file. Set only where the properties exist.
        Component.onCompleted: {
            if ("configUiModule" in this) {
                this.configUiModule = model.configModule ?? "";
                this.configUiComponent = model.configComponent ?? "";
            }
        }
    }

    onObjectAdded: (index, object) => configModel.appendCategory(object)
    onObjectRemoved: (index, object) => configModel.removeCategory(object)
}
