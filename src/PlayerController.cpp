#include "PlayerController.h"

#include <QDebug>
#include <QDir>
#include <QMediaContent>
#include <QStringList>
#include <QTimer>
#include <QUrl>
#include <algorithm>
#include <random>

PlayerController::PlayerController(const QString &musicPath, QObject *parent)
    : QObject(parent)
{
    connect(&player_, &QMediaPlayer::stateChanged, this, &PlayerController::playingChanged);
    connect(&player_, &QMediaPlayer::positionChanged, this, &PlayerController::positionChanged);
    connect(&player_, &QMediaPlayer::volumeChanged, this, &PlayerController::volumeChanged);
    connect(&player_, static_cast<void (QMediaPlayer::*)(QMediaPlayer::Error)>(&QMediaPlayer::error),
            this, [this](QMediaPlayer::Error error) {
        if (error != QMediaPlayer::NoError)
            qWarning() << "Frostline playback error:" << error << player_.errorString();
    });

    connect(&player_, &QMediaPlayer::mediaStatusChanged, this, [this](QMediaPlayer::MediaStatus status) {
        if (status != QMediaPlayer::EndOfMedia)
            return;

        // Let the backend finish stopping the current track before starting the next one.
        QTimer::singleShot(0, this, [this] {
            if (tracks_.isEmpty() || player_.mediaStatus() != QMediaPlayer::EndOfMedia)
                return;

            selectTrack((trackIndex_ + 1) % tracks_.size());
            player_.play();
        });
    });

    if (musicPath.isEmpty())
        return;

    const QStringList extensions {QStringLiteral("*.mp3"), QStringLiteral("*.wav"),
                                  QStringLiteral("*.ogg"), QStringLiteral("*.flac"),
                                  QStringLiteral("*.m4a")};
    tracks_ = QDir(musicPath).entryInfoList(extensions, QDir::Files | QDir::Readable,
                                          QDir::Name | QDir::IgnoreCase);
    if (!tracks_.isEmpty())
        selectTrack(0);
}

int PlayerController::trackCount() const
{
    return tracks_.size();
}

QString PlayerController::trackName() const
{
    return trackIndex_ >= 0 ? tracks_.at(trackIndex_).fileName() : QString();
}

void PlayerController::setShuffle(bool enabled)
{
    if (enabled == shuffle() || trackCount() < 2)
        return;

    if (enabled) {
        originalOrder_ = tracks_;
        tracks_.move(trackIndex_, 0);
        trackIndex_ = 0;
        std::mt19937 generator(std::random_device{}());
        std::shuffle(tracks_.begin() + 1, tracks_.end(), generator);
    } else {
        trackIndex_ = originalOrder_.indexOf(tracks_.at(trackIndex_));
        tracks_.swap(originalOrder_);
        originalOrder_.clear();
    }
    emit shuffleChanged();
}

bool PlayerController::isPlaying() const
{
    return player_.state() == QMediaPlayer::PlayingState;
}

qint64 PlayerController::position() const
{
    return player_.position();
}

int PlayerController::volume() const
{
    return player_.volume();
}

void PlayerController::setVolume(int volume)
{
    player_.setVolume(qBound(0, volume, 100));
}

void PlayerController::togglePlayback()
{
    if (trackIndex_ < 0)
        return;

    if (isPlaying())
        player_.pause();
    else
        player_.play();
}

void PlayerController::nextTrack()
{
    moveTrack(1);
}

void PlayerController::previousTrack()
{
    if (trackIndex_ < 0)
        return;

    constexpr qint64 restartThresholdMs = 10000;
    if (position() > restartThresholdMs || trackCount() == 1) {
        player_.setPosition(0);
        return;
    }

    moveTrack(-1);
}

void PlayerController::selectTrack(int index)
{
    trackIndex_ = index;
    const QUrl url = QUrl::fromLocalFile(tracks_.at(trackIndex_).absoluteFilePath());
    player_.setMedia(QMediaContent(url));
    emit trackChanged();
}

void PlayerController::moveTrack(int offset)
{
    const int count = tracks_.size();
    if (count < 2)
        return;

    const bool wasPlaying = isPlaying();
    selectTrack((trackIndex_ + offset + count) % count);
    if (wasPlaying)
        player_.play();
}
