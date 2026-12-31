#include <QDir>
#include <QFileInfo>
#include <QMediaContent>
#include <QMediaPlayer>
#include <QQmlContext>
#include <QStandardPaths>
#include <QtQuick>
#include <auroraapp.h>

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> application(Aurora::Application::application(argc, argv));
    application->setOrganizationName(QStringLiteral("io.github.immpen"));
    application->setApplicationName(QStringLiteral("frostline"));

    const QString audioPath = QDir(QStandardPaths::writableLocation(QStandardPaths::MusicLocation))
                                  .filePath(QStringLiteral("frostline-test.wav"));
    const QFileInfo audioFile(audioPath);
    const bool audioReady = audioFile.isFile() && audioFile.isReadable();

    QMediaPlayer player;
    QObject::connect(&player, static_cast<void (QMediaPlayer::*)(QMediaPlayer::Error)>(&QMediaPlayer::error),
                     &player, [&player](QMediaPlayer::Error error) {
        if (error != QMediaPlayer::NoError)
            qWarning() << "Frostline playback error:" << error << player.errorString();
    });
    QObject::connect(&player, &QMediaPlayer::mediaStatusChanged,
                     &player, [](QMediaPlayer::MediaStatus status) {
        if (status == QMediaPlayer::EndOfMedia)
            qInfo() << "Frostline playback reached the end of the file";
    });
    if (audioReady)
        player.setMedia(QMediaContent(QUrl::fromLocalFile(audioPath)));
    else
        qWarning() << "Put frostline-test.wav in the Music directory:" << audioPath;

    QScopedPointer<QQuickView> view(Aurora::Application::createView());
    view->rootContext()->setContextProperty(QStringLiteral("testPlayer"), &player);
    view->rootContext()->setContextProperty(QStringLiteral("testAudioReady"), audioReady);
    view->setSource(Aurora::Application::pathTo(QStringLiteral("qml/frostline.qml")));
    view->show();

    return application->exec();
}
