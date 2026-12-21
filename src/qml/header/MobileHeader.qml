// SPDX-FileCopyrightText: 2026 Abenezer Wesenseged <wseged@proton.me>
//
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Item {
    id: mobileRoot

    property int chapterCount: 0
    property int selectedChapter: 1
    property int alignment: Text.AlignLeft

    signal chapterRequested(int chapterNumber)
    implicitHeight: contentLayout.implicitHeight
    Layout.fillWidth: true
    Layout.fillHeight: true

    ColumnLayout {
        id: contentLayout
        anchors.fill: parent
        spacing: 20

        RowLayout {
            spacing: Kirigami.Units.largeSpacing
            Layout.alignment: Qt.AlignHCenter
            Controls.Label {
                text: "ምዕራፍ"
                font.pointSize: 16
            }

            Controls.ComboBox {
                id: comobox
                model: Array.from({
                    length: mobileRoot.chapterCount
                }, (_, index) => index + 1)
                currentIndex: mobileRoot.selectedChapter - 1
                delegate: Controls.ItemDelegate {
                    required property int index
                    text: String(index + 1)
                    width: comobox.width
                    Layout.fillWidth: true
                }
                onActivated: index => {
                    mobileRoot.selectedChapter = index + 1;
                    mobileRoot.chapterRequested(index + 1);
                }
            }
        }

        Kirigami.Heading {
            text: i18n("ምዕራፍ %1", mobileRoot.selectedChapter)
            font.pointSize: 16
            Layout.alignment: mobileRoot.alignment
        }
    }
}
