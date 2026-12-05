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
                model: mobileRoot.chapterCount
                currentIndex: 1
                editable: true

                onActivated: index => {
                    mobileRoot.selectedChapter = currentValue;
                    mobileRoot.chapterRequested(Number(currentValue));
                }

                onAccepted: {
                    mobileRoot.selectedChapter = currentValue;
                    mobileRoot.chapterRequested(currentValue);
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
