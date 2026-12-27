import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    id: configModel

    ConfigCategory {
        name: "Appearance"
        icon: "preferences-desktop-color"
        source: "configGeneral.qml"
    }

    ConfigCategory {
        name: "Calendar events"
        icon: "office-calendar"
        source: "configEvents.qml"
    }

    // Held in a property so it is not garbage collected.
    property QtObject pluginCategories

    Component.onCompleted: {
        const component = Qt.createComponent("CalendarPluginCategories.qml");
        if (component.status === Component.Ready) {
            pluginCategories = component.createObject(configModel, { configModel: configModel });
        } else {
            console.warn(component.errorString());
        }
    }
}
