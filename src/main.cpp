// SPDX-FileCopyrightText: 2026 Abenezer Wesenseged <wseged@proton.me>
//
// SPDX-License-Identifier: GPL-3.0-or-later

#include <KAboutData>
#include <KIconTheme>
#include <KLocalizedQmlContext>
#include <KLocalizedString>
#include <QApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QtQml>
#include <qhashfunctions.h>

int main(int argc, char *argv[]) {
  KIconTheme::initTheme();
  QApplication app(argc, argv);
  KLocalizedString::setApplicationDomain("bible");
  QApplication::setOrganizationName(QStringLiteral("Wesenseged"));
  QApplication::setOrganizationDomain(QStringLiteral("wesen.vercel.app"));
  QApplication::setApplicationName(QStringLiteral("Amharic Bible"));
  QApplication::setDesktopFileName(
      QStringLiteral("io.github.wesenseged.Amharic-bible"));

  app.setWindowIcon(
      QIcon::fromTheme(QStringLiteral("io.github.wesenseged.Amharic-bible")));

  QApplication::setStyle(QStringLiteral("breeze"));
  if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE")) {
    QQuickStyle::setStyle(QStringLiteral("org.kde.desktop"));
  }

  KAboutData aboutData(
      QStringLiteral("io.github.wesenseged.Amharic-bible"),
      i18n("Amharic Bible"), QStringLiteral("0.3.8"),
      i18n("Offline Amharic Bible Reader"), KAboutLicense::GPL_V3,
      i18n("© 2026 Abenezer Wesenseged"), QString{},
      QStringLiteral("https://github.com/wesenseged/Amharic-bible"));

  aboutData.setProgramLogo(app.windowIcon());
  aboutData.setUrl(KAboutData::Donation, QString{});
  aboutData.addAuthor(i18n("Abenezer Wesenseged"), i18n("Development"),
                      QStringLiteral("wseged@proton.me"));
  aboutData.addCredit(i18n("WordProject"), QStringLiteral("Source Text"),
                      QString{}, QStringLiteral("https://wordproject.org/"));
  aboutData.setBugAddress(
      QByteArrayLiteral("https://github.com/wesenseged/Amharic-bible/issues"));

  KAboutData::setApplicationData(aboutData);

  qmlRegisterSingletonType("org.wesen.about", 1, 0, "About",
                           [](QQmlEngine *engine, QJSEngine *) -> QJSValue {
                             return engine->toScriptValue(
                                 KAboutData::applicationData());
                           });

  QQmlApplicationEngine engine;
  KLocalization::setupLocalizedContext(&engine);

  qputenv("QML_XHR_ALLOW_FILE_READ", "1");

  engine.addImportPath(QStringLiteral("/usr/lib64/qt6/qml"));
  engine.loadFromModule("io.github.wesenseged.Amharic-bible", "Main");

  if (engine.rootObjects().isEmpty())
    return -1;

  return app.exec();
}
