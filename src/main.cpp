#include "PlayerController.h"

#include <QQmlContext>
#include <QStandardPaths>
#include <QtQuick>
#include <auroraapp.h>

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> application(Aurora::Application::application(argc, argv));
    application->setOrganizationName(QStringLiteral("io.github.immpen"));
    application->setApplicationName(QStringLiteral("frostline"));

    PlayerController player(QStandardPaths::writableLocation(QStandardPaths::MusicLocation));

    QScopedPointer<QQuickView> view(Aurora::Application::createView());
    view->rootContext()->setContextProperty(QStringLiteral("playerController"), &player);
    view->setSource(Aurora::Application::pathTo(QStringLiteral("qml/frostline.qml")));
    view->show();

    return application->exec();
}
