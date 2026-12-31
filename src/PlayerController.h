#pragma once

#include <QFileInfo>
#include <QMediaPlayer>
#include <QObject>

class PlayerController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int trackCount READ trackCount CONSTANT)
    Q_PROPERTY(QString trackName READ trackName NOTIFY trackChanged)
    Q_PROPERTY(QString artist READ artist NOTIFY trackChanged)
    Q_PROPERTY(QString cover READ cover NOTIFY trackChanged)
    Q_PROPERTY(qint64 duration READ duration NOTIFY durationChanged)
    Q_PROPERTY(bool shuffle READ shuffle WRITE setShuffle NOTIFY shuffleChanged)
    Q_PROPERTY(bool playing READ isPlaying NOTIFY playingChanged)
    Q_PROPERTY(qint64 position READ position NOTIFY positionChanged)
    Q_PROPERTY(int volume READ volume WRITE setVolume NOTIFY volumeChanged)

public:
    explicit PlayerController(const QString &musicPath, QObject *parent = nullptr);

    int trackCount() const;
    QString trackName() const;
    QString artist() const;
    QString cover() const;
    qint64 duration() const { return player_.duration(); }
    bool shuffle() const { return !originalOrder_.isEmpty(); }
    void setShuffle(bool enabled);
    bool isPlaying() const;
    qint64 position() const;
    int volume() const;
    void setVolume(int volume);

    Q_INVOKABLE void togglePlayback();
    Q_INVOKABLE void nextTrack();
    Q_INVOKABLE void previousTrack();

signals:
    void trackChanged();
    void durationChanged(qint64 duration);
    void shuffleChanged();
    void playingChanged();
    void positionChanged(qint64 position);
    void volumeChanged(int volume);

private:
    void selectTrack(int index);
    void moveTrack(int offset);

    QFileInfoList tracks_;
    QFileInfoList originalOrder_;
    int trackIndex_ = -1;
    QMediaPlayer player_;
};
