import QtQuick 2.0

Image {
    property string asset
    source: asset ? "../assets/steampunk/" + asset + ".png" : ""
    sourceSize.width: Math.max(1, Math.ceil(width))
    smooth: true
}
