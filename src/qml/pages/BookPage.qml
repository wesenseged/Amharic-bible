// SPDX-FileCopyrightText: 2026 Abenezer Wesenseged <wseged@proton.me>
//
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.15
import QtQml 2.15
import QtCore
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15 as Controls
import org.kde.kirigami 2.15 as Kirigami
import org.kde.kquickcontrolsaddons as KQuickControlsAddons

Kirigami.ScrollablePage {
    id: bookPage

    property bool mobileLayout: Kirigami.Settings.isMobile || width < 620
    property int minFontSize: 10
    property int maxFontSize: 30
    property string bookName: ""
    property int chapterCount: 0
    property string dataFile: ""
    property int selectedChapter: 1

    property ListModel versesModel: ListModel {}

    Settings {
        id: settings
        category: "General"
        property int fontSize: 16
        property int alignment: Text.AlignLeft
    }

    function loadchapter(boo) {
        if (bookPage.dataFile === "")
            return;
        var xhr = new XMLHttpRequest();

        xhr.open("GET", Qt.resolvedUrl(bookPage.dataFile));
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE && (xhr.status === 0 || xhr.status === 200)) {
                let json = JSON.parse(xhr.responseText);
                versesModel.clear();
                let chapter = json.book[boo - 1];
                for (let j = 0; j < chapter.verses.length; j++) {
                    let v = chapter.verses[j];

                    versesModel.append({
                        number: v.verse,
                        verse: v.text,
                        color: ""
                    });
                }
            }
        };
        xhr.send();
    }

    actions: [
        Kirigami.Action {
            text: "Align Left"
            icon.name: "align-horizontal-left"
            onTriggered: settings.alignment = Qt.AlignLeft
        },
        Kirigami.Action {
            text: "Align Center"
            icon.name: "align-horizontal-center"
            onTriggered: settings.alignment = Qt.AlignHCenter
        },
        Kirigami.Action {
            text: "Align Right"
            icon.name: "align-horizontal-right"
            onTriggered: settings.alignment = Qt.AlignRight
        },
        Kirigami.Action {
            separator: true
        },
        Kirigami.Action {
            text: "Bookmark"
            icon.name: "bookmarks"
            onTriggered: {
                applicationWindow().savePage(bookPage.bookName, bookPage.dataFile, bookPage.chapterCount, bookPage.selectedChapter);
                showPassiveNotification("Saved to bookmarks", 3000);
                console.log(typeof selectedChapter);
            }
        },
        Kirigami.Action {
            separator: true
        },
        Kirigami.Action {
            text: "zoom-in"
            icon.name: "zoom-in"
            shortcut: "Ctrl++"
            enabled: settings.fontSize < bookPage.maxFontSize
            onTriggered: {
                settings.fontSize += 2;
            }
        },
        Kirigami.Action {
            text: "zoom-out"
            icon.name: "zoom-out"
            shortcut: "Ctrl+-"
            enabled: settings.fontSize > bookPage.minFontSize
            onTriggered: {
                settings.fontSize -= 2;
            }
        }
    ]

    Component.onCompleted: loadchapter(selectedChapter)

    KQuickControlsAddons.Clipboard {
        id: clipboard
    }

    Kirigami.OverlaySheet {
        id: modalTopDrawer

        property int currentIndex: -1
        property string currentVerse: ""

        title: "ምዕራፍ " + bookPage.selectedChapter

        ColumnLayout {
            spacing: Kirigami.Units.largeSpacing * 5
            Layout.preferredWidth: Kirigami.Units.gridUnit * 25

            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                spacing: Kirigami.Units.largeSpacing * 5
                ColorPicker {
                    buttonColor: Kirigami.Theme.linkBackgroundColor.toString()
                }
                ColorPicker {
                    buttonColor: Kirigami.Theme.positiveBackgroundColor.toString()
                }
                ColorPicker {
                    buttonColor: Kirigami.Theme.negativeBackgroundColor.toString()
                }
                ColorPicker {
                    buttonColor: Kirigami.Theme.visitedLinkBackgroundColor.toString()
                }
                ColorPicker {
                    buttonColor: Kirigami.Theme.neutralBackgroundColor.toString()
                }
            }

            RowLayout {
                Controls.Button {
                    icon.name: "edit-copy"
                    text: "copy"
                    font.pointSize: 14
                    onClicked: {
                        clipboard.content = modalTopDrawer.currentVerse;
                        showPassiveNotification("Copied current verse!", 3000);
                    }
                }
            }
        }
    }

    component ColorPicker: Controls.Button {
        id: circleColor
        property string buttonColor

        width: bookPage.mobileLayout ? 40 : 50
        height: bookPage.mobileLayout ? 40 : 50
        background: Rectangle {
            color: circleColor.buttonColor
            border.width: 3
            border.color: Kirigami.Theme.alternateBackgroundColor
            radius: bookPage.mobileLayout ? 20 : 25
        }
        onClicked: {
            bookPage.versesModel.setProperty(modalTopDrawer.currentIndex, "color", circleColor.buttonColor);
        }
    }

    ColumnLayout {
        id: contentLayout
        spacing: 20
        width: parent.width
        Kirigami.Heading {
            text: bookPage.bookName
            font.pointSize: bookPage.mobileLayout ? 20 : 40
            font.bold: true
        }

        Loader {
            Layout.fillWidth: true
            sourceComponent: bookPage.mobileLayout ? mobileHeaderComponent : defaultHeaderComponent
        }

        Component {
            id: mobileHeaderComponent
            MobileHeader {
                id: mobileHeader
                alignment: settings.alignment
                chapterCount: bookPage.chapterCount
                selectedChapter: bookPage.selectedChapter
                onChapterRequested: chapterNumber => {
                    bookPage.selectedChapter = chapterNumber;
                    loadchapter(chapterNumber);
                }
            }
        }

        Component {
            id: defaultHeaderComponent
            DefaultHeader {
                id: switcher
                Layout.fillWidth: true
                alignment: settings.alignment
                chapterCount: bookPage.chapterCount
                selectedChapter: bookPage.selectedChapter
                onChapterRequested: chapterNumber => {
                    bookPage.selectedChapter = chapterNumber;
                    loadchapter(chapterNumber);
                }
            }
        }

        Repeater {
            model: bookPage.versesModel
            Layout.preferredWidth: 400
            delegate: Controls.Button {
                id: customButton
                text: number + "  " + verse
                Layout.fillWidth: true
                background: Rectangle {
                    id: verseBackground
                    color: model.color || Kirigami.Theme.backgroundColor
                    radius: 4
                }

                contentItem: Text {
                    id: buttonText
                    text: `<font color="${Kirigami.Theme.textColor}">${number}</font>  <font color="${Kirigami.Theme.negativeTextColor}">${verse}</font>`
                    anchors.centerIn: parent
                    font.pointSize: settings.fontSize
                    horizontalAlignment: settings.alignment
                    wrapMode: Text.WordWrap
                    leftPadding: 20
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    modalTopDrawer.currentIndex = index;
                    modalTopDrawer.currentVerse = verse;
                    modalTopDrawer.open();
                }
            }
        }
    }
}
