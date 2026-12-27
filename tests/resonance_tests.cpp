#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocalServer>
#include <QLocalSocket>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickItem>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QRegularExpression>
#include <QTemporaryDir>
#include <QtTest>
#include <QtEndian>
#include <cmath>

#include "backend.h"
#include "theme.h"
#include "translator.h"

namespace {

bool write(const QString &path, const QByteArray &contents) {
    QFile file(path);
    return file.open(QIODevice::WriteOnly) && file.write(contents) == contents.size();
}

int lines(const QString &path) {
    QFile file(path);
    return file.open(QIODevice::ReadOnly) ? file.readAll().count('\n') : 0;
}

// The window's item with this objectName. What a Repeater, ListView or Loader
// makes isn't a QObject child of the window, so findChild never finds it; walk
// the items instead. Popups aren't items: find those with findChild.
QQuickItem *item(QQuickItem *from, const QString &name) {
    for (auto *child : from->childItems()) {
        if (child->objectName() == name)
            return child;
        if (auto *found = item(child, name))
            return found;
    }
    return nullptr;
}

// A hyprctl that answers with response.json beside it and counts its calls.
QString fakeHyprctl(const QString &directory) {
    const QString command = directory + "/hyprctl";
    write(command, "#!/bin/bash\necho >> '" + directory.toUtf8() + "/calls'\ncat '" + directory.toUtf8()
                       + "/response.json'\n");
    QFile::setPermissions(command, QFile::ReadOwner | QFile::WriteOwner | QFile::ExeOwner);
    return command;
}

QJsonObject readCatalog(const QString &path) {
    QFile file(path);
    return file.open(QIODevice::ReadOnly) ? QJsonDocument::fromJson(file.readAll()).object() : QJsonObject();
}

// The placeholders in a text, sorted: %1 to %99, and the count (%n, %Ln).
QStringList placeholders(const QString &text) {
    static const QRegularExpression placeholder("%L?(?:[1-9][0-9]?|n)");
    QStringList found;
    for (auto it = placeholder.globalMatch(text); it.hasNext();)
        found << it.next().captured();
    found.sort();
    return found;
}

// Every text the sources hand to qsTr() or tr(), and whether a call passes it
// a count. It walks the code a token at a time, so a string never hides a
// comment or the other way round, C++'s adjacent literals join, and QML's
// single quotes count. A text that isn't a literal can't be in a catalog.
QMap<QString, bool> translatables(const QString &folder, QStringList *problems) {
    QMap<QString, bool> found;
    for (const QFileInfo &info : QDir(folder).entryInfoList({"*.qml", "*.js", "*.cpp", "*.h"}, QDir::Files)) {
        QFile file(info.filePath());
        if (!file.open(QIODevice::ReadOnly))
            continue;
        const QString code = QString::fromUtf8(file.readAll());
        qsizetype i = 0;
        auto literal = [&](QString *text) {
            const QChar quote = code[i++];
            for (; i < code.size() && code[i] != quote; ++i) {
                if (code[i] == '\\' && i + 1 < code.size()) {
                    const QChar escaped = code[++i];
                    const int digits = escaped == 'u' ? 4 : escaped == 'x' ? 2 : 0;
                    bool hex = false;
                    const ushort unit = code.mid(i + 1, digits).toUShort(&hex, 16);
                    if (digits && hex) {
                        *text += QChar(unit);
                        i += digits;
                    } else {
                        *text += escaped == 'n' ? QChar('\n') : escaped == 't' ? QChar('\t') : escaped;
                    }
                } else {
                    *text += code[i];
                }
            }
            ++i;
        };
        auto skipSpace = [&] {
            while (i < code.size() && code[i].isSpace())
                ++i;
        };
        while (i < code.size()) {
            const QChar c = code[i];
            if (code.mid(i, 2) == "//") {
                i = code.indexOf('\n', i);
                if (i < 0)
                    break;
            } else if (code.mid(i, 2) == "/*") {
                i = code.indexOf("*/", i + 2);
                if (i < 0)
                    break;
                i += 2;
            } else if (c == '"' || c == '\'') {
                QString skipped;
                literal(&skipped);
            } else if (c.isLetter() || c == '_') {
                const qsizetype start = i;
                while (i < code.size() && (code[i].isLetterOrNumber() || code[i] == '_'))
                    ++i;
                const QString word = code.mid(start, i - start);
                skipSpace();
                if ((word != "qsTr" && word != "tr") || i >= code.size() || code[i] != '(')
                    continue;
                ++i;
                skipSpace();
                if (i >= code.size() || (code[i] != '"' && code[i] != '\'')) {
                    *problems << info.fileName() + ": not a literal: " + code.mid(start, 40);
                    continue;
                }
                QString text;
                do {
                    literal(&text);
                    skipSpace();
                } while (i < code.size() && code[i] == '"');
                // The arguments after the text, to the call's closing parenthesis.
                int depth = 0, commas = 0;
                while (i < code.size()) {
                    const QChar d = code[i];
                    if (d == '"' || d == '\'') {
                        QString skipped;
                        literal(&skipped);
                        continue;
                    }
                    if (d == '(' || d == '[' || d == '{')
                        ++depth;
                    else if ((d == ')' || d == ']' || d == '}') && depth-- == 0)
                        break;
                    else if (d == ',' && depth == 0)
                        ++commas;
                    ++i;
                }
                found[text] = found.value(text) || commas >= 2;
            } else {
                ++i;
            }
        }
    }
    return found;
}

} // namespace

class ResonanceTests : public QObject {
    Q_OBJECT

private slots:
    void initTestCase() { QQuickStyle::setStyle("Material"); }

    void spectrumTracksFrequencyAndSilence() {
        Backend backend;
        QByteArray tone(8192, Qt::Uninitialized);
        for (int i = 0; i < 4096; ++i)
            qToLittleEndian<qint16>(qint16(11000 * std::sin(2 * 3.141592653589793 * 1000 * i / 48000)),
                                   tone.data() + i * 2);
        backend.consume(tone.first(111));
        QCOMPARE(backend.level(), 0.0);
        backend.consume(tone.sliced(111));
        QVERIFY(backend.level() > 0.5);
        const auto spectrum = backend.spectrum();
        int peak = 0;
        for (int i = 1; i < spectrum.size(); ++i)
            if (spectrum[i].toDouble() > spectrum[peak].toDouble())
                peak = i;
        QVERIFY(peak >= 33 && peak <= 37);
        for (int i = 0; i < 50; ++i)
            backend.consume(QByteArray(8192, '\0'));
        QVERIFY(backend.level() < 0.001);
        QVERIFY(backend.spectrum()[peak].toDouble() < 0.001);
    }

    void themeFallsBack() {
        QTemporaryDir dir;
        Theme theme(dir.path());
        QCOMPARE(theme.accent(), QColor("#FFD60A"));
        QCOMPARE(theme.accentForeground(), QColor("black"));
        QVERIFY(!theme.light());
        QCOMPARE(theme.radius(), 0);
    }

    void themeReadsThePalette() {
        QTemporaryDir dir;
        QVERIFY(QDir(dir.path()).mkpath("theme"));
        QVERIFY(write(dir.path() + "/theme/colors.toml", "mode = \"light\"\n"
                                                         "theme_type = \"dark\"\n"
                                                         "accent = \"#112233\"\n"
                                                         "bg = #fafafa # paper\n"
                                                         "foreground = '#202020'\n"
                                                         "color1 = \"#aa0000\"\n"));

        Theme theme(dir.path());
        QCOMPARE(theme.accent(), QColor("#112233"));
        QCOMPARE(theme.accentForeground(), QColor("white"));
        QCOMPARE(theme.background(), QColor("#fafafa"));
        QCOMPARE(theme.foreground(), QColor("#202020"));
        QCOMPARE(theme.colors().value("red").value<QColor>(), QColor("#aa0000"));
        QVERIFY(theme.light());
    }

    void themeAsksHyprlandAgainOnlyWhenItReloads() {
        // The fake Hyprland lives outside the theme directory, whose changes
        // the Theme also follows.
        QTemporaryDir dir, hypr;
        const QString command = fakeHyprctl(hypr.path());
        QVERIFY(write(hypr.filePath("response.json"), "{\"int\":4}"));
        QLocalServer events;
        QVERIFY(events.listen(hypr.filePath("events.sock")));

        // Once on start, and once more when the event socket connects.
        Theme theme(dir.path(), nullptr, command, events.fullServerName());
        QTRY_VERIFY(events.hasPendingConnections());
        QLocalSocket *hyprland = events.nextPendingConnection();
        QTRY_COMPARE(lines(hypr.filePath("calls")), 2);
        QTRY_COMPARE(theme.radius(), 4);

        QVERIFY(write(hypr.filePath("response.json"), "{\"int\":10}"));
        QTest::qWait(300);
        QCOMPARE(lines(hypr.filePath("calls")), 2);
        // Events arrive in pieces; only a whole configreloaded line counts.
        hyprland->write("activewindow>>kitty,~\nconfigrel");
        hyprland->flush();
        QTest::qWait(100);
        QCOMPARE(lines(hypr.filePath("calls")), 2);
        hyprland->write("oaded>>\n");
        QTRY_COMPARE(theme.radius(), 10);
        QCOMPARE(lines(hypr.filePath("calls")), 3);
    }

    void themeReachesHyprlandOnceItListens() {
        QTemporaryDir dir, hypr;
        const QString command = fakeHyprctl(hypr.path());
        QVERIFY(write(hypr.filePath("response.json"), "{\"int\":4}"));
        Theme theme(dir.path(), nullptr, command, hypr.filePath("events.sock"));
        QTRY_COMPARE(theme.radius(), 4);

        QVERIFY(write(hypr.filePath("response.json"), "{\"int\":8}"));
        QLocalServer events;
        QVERIFY(events.listen(hypr.filePath("events.sock")));
        QTRY_VERIFY_WITH_TIMEOUT(events.hasPendingConnections(), 5000);
        QTRY_COMPARE(theme.radius(), 8);
    }

    void translatorFallsBackToEnglish() {
        QTemporaryDir dir;
        Translator translator(dir.path() + "/language", dir.path());
        QCOMPARE(translator.language(), QString("en"));
        QVERIFY(translator.translate("Main", "Save").isNull());
    }

    void translatorFollowsTheLanguageFile() {
        QTemporaryDir dir;
        QVERIFY(write(dir.path() + "/language", "pt-BR\n"));
        QVERIFY(write(dir.path() + "/pt.json", R"({"Save": "Guardar", "Open": "Abrir"})"));
        QVERIFY(write(dir.path() + "/pt-BR.json", R"({"Save": "Salvar"})"));

        Translator translator(dir.path() + "/language", dir.path());
        QCOMPARE(translator.language(), QString("pt-BR"));
        QCOMPARE(translator.translate("Main", "Save"), QString("Salvar"));
        QCOMPARE(translator.translate("Main", "Open"), QString("Abrir"));
        QVERIFY(translator.translate("Main", "Quit").isNull());
    }

    void translatorSeesAFirstPick() {
        // Before the first pick there is no ~/.config/omarchy to watch.
        QTemporaryDir dir;
        QVERIFY(write(dir.path() + "/da.json", R"({"Save": "Gem"})"));
        Translator translator(dir.path() + "/omarchy/language", dir.path());
        QVERIFY(QDir(dir.path()).mkpath("omarchy"));
        QVERIFY(write(dir.path() + "/omarchy/language", "da\n"));
        QTRY_COMPARE(translator.translate("Main", "Save"), QString("Gem"));
    }

    void translatorPicksPluralForms() {
        QTemporaryDir dir;
        QVERIFY(write(dir.path() + "/language", "ru\n"));
        QVERIFY(write(dir.path() + "/en.json", R"({"%n clips": {"one": "%n clip", "other": "%n clips"},
                                                   "%n files": {"one": "%n file", "other": "%n files"}})"));
        QVERIFY(write(dir.path() + "/ru.json", R"({"%n clips": {"one": "%n клип", "few": "%n клипа", "many": "%n клипов", "other": "%n клипа"}})"));

        Translator translator(dir.path() + "/language", dir.path());
        QCOMPARE(translator.translate("Main", "%n clips", nullptr, 21), QString("%n клип"));
        QCOMPARE(translator.translate("Main", "%n clips", nullptr, 22), QString("%n клипа"));
        QCOMPARE(translator.translate("Main", "%n clips", nullptr, 25), QString("%n клипов"));
        // An untranslated counted string falls back to English, with English rules.
        QCOMPARE(translator.translate("Main", "%n files", nullptr, 21), QString("%n files"));
    }

    void englishCatalogListsEveryString() {
        // en.json is what translators work from: every text the sources
        // translate is in it, as itself or, when counted, as its English
        // plural forms, and nothing else is.
        const QString sources = QFileInfo(QFINDTESTDATA("../src/Main.qml")).absolutePath();
        QStringList problems;
        const QMap<QString, bool> used = translatables(sources, &problems);
        const QJsonObject english = readCatalog(sources + "/i18n/en.json");
        for (auto it = used.begin(); it != used.end(); ++it) {
            const QJsonValue value = english.value(it.key());
            if (value.isUndefined())
                problems << "missing from en.json: " + it.key();
            else if (it.value() && (value.toObject().keys() != QStringList{"one", "other"}
                                    || value.toObject().value("other").toString() != it.key()))
                problems << "counted, so needs its one and other forms: " + it.key();
            else if (!it.value() && value.toString() != it.key())
                problems << "should be itself: " + it.key();
        }
        for (const QString &key : english.keys())
            if (!used.contains(key))
                problems << "in en.json but no source translates it: " + key;
        QVERIFY2(problems.isEmpty(), qPrintable(problems.join('\n')));
    }

    void catalogsMatchTheEnglishOne() {
        // A catalog may lack a string (it shows in English meanwhile), but what
        // it has translates something in en.json, with the same placeholders,
        // and a counted string has every form its language uses.
        const QString folder = QFileInfo(QFINDTESTDATA("../src/i18n/en.json")).absolutePath();
        const QJsonObject english = readCatalog(folder + "/en.json");
        QStringList problems;
        for (const QFileInfo &file : QDir(folder).entryInfoList({"*.json"}, QDir::Files)) {
            const QString code = file.completeBaseName();
            const QJsonObject catalog = readCatalog(file.filePath());
            if (catalog.isEmpty())
                problems << code + ": not a JSON object, or empty";
            // Some languages reach a form only at a million ("many" in French).
            QSet<QString> categories{"other", Translator::pluralCategory(code, 1000000)};
            for (long long n = 0; n <= 1000; ++n)
                categories << Translator::pluralCategory(code, n);
            for (auto it = catalog.begin(); it != catalog.end(); ++it) {
                const QString where = code + ": " + it.key() + ": ";
                const QJsonValue source = english.value(it.key());
                if (source.isUndefined()) {
                    problems << where + "not in en.json";
                } else if (source.isString()) {
                    if (!it.value().isString() || it.value().toString().isEmpty())
                        problems << where + "needs a translation";
                    else if (placeholders(it.value().toString()) != placeholders(it.key()))
                        problems << where + "has other placeholders than the English";
                } else {
                    const QJsonObject forms = it.value().toObject();
                    const QStringList wanted = placeholders(source.toObject().value("other").toString());
                    for (const QString &category : categories)
                        if (forms.value(category).toString().isEmpty())
                            problems << where + "needs its " + category + " form";
                    // A form other than "other" may say its number in words.
                    for (auto form = forms.begin(); form != forms.end(); ++form) {
                        const QStringList has = placeholders(form.value().toString());
                        QStringList needed = wanted;
                        if (form.key() != "other")
                            needed.removeIf([&](const QString &p) { return p.endsWith('n') && !has.contains(p); });
                        if (has != needed)
                            problems << where + form.key() + " has other placeholders than the English";
                    }
                }
            }
        }
        QVERIFY2(problems.isEmpty(), qPrintable(problems.join('\n')));
    }

    void windowLoadsAndAnswersTheKeyboard() {
        // A temp language and theme, so the test never depends on the desktop's.
        QTemporaryDir dir;
        Translator translator(dir.path() + "/language");
        QCoreApplication::installTranslator(&translator);
        Theme theme(dir.path());
        Backend backend;

        QQmlApplicationEngine engine;
        QStringList warnings;
        connect(&engine, &QQmlEngine::warnings, this, [&](const QList<QQmlError> &errors) {
            for (const auto &error : errors)
                warnings << error.toString();
        });
        engine.rootContext()->setContextProperty("translator", &translator);
        engine.rootContext()->setContextProperty("theme", &theme);
        engine.rootContext()->setContextProperty("backend", &backend);
        engine.load(QUrl("qrc:/Main.qml"));
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        window->requestActivate();
        QVERIFY(QTest::qWaitForWindowActive(window));

        auto *picker = item(window->contentItem(), "modePicker");
        QVERIFY(picker);
        auto *visual = item(window->contentItem(), "visual");
        QVERIFY(visual);
        QSignalSpy painted(visual, SIGNAL(painted()));
        QVERIFY(painted.isValid());
        backend.setDemo(true);
        QTRY_VERIFY(backend.level() > 0.1);
        QCOMPARE(picker->property("count").toInt(), 15);
        const QList<int> modeKeys{
            Qt::Key_1, Qt::Key_2, Qt::Key_3, Qt::Key_N, Qt::Key_B, Qt::Key_R
        };
        for (int i = 0; i < modeKeys.size(); ++i) {
            painted.clear();
            QTest::keyClick(window, static_cast<Qt::Key>(modeKeys[i]));
            QCOMPARE(picker->property("currentIndex").toInt(), i);
            QTRY_VERIFY(!painted.isEmpty());
            QVERIFY(!window->grabWindow().isNull());
        }
        QTRY_VERIFY(visual->property("footprintPhotoReady").toBool());
        QTRY_VERIFY(visual->property("lastRainPulse").toDouble() > 0);
        QTRY_VERIFY(visual->property("rainBeatRate").toDouble() > 0);
        QTRY_VERIFY(visual->property("rainTravel").toDouble() > 0.1);
        QTest::keyClick(window, Qt::Key_C);
        QCOMPARE(picker->property("currentIndex").toInt(), 6);
        QTRY_VERIFY(visual->property("stormFlashTime").toDouble() > 0);
        auto *overlay = item(window->contentItem(), "weatherWindowOverlay");
        QVERIFY(overlay);
        QVERIFY(overlay->isVisible());
        const QPoint checkboxCenter = overlay->mapToScene(
            QPointF(overlay->width() / 2, overlay->height() / 2)).toPoint();
        painted.clear();
        QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, checkboxCenter);
        QCOMPARE(window->property("weatherWindowOverlay").toBool(), true);
        QTRY_VERIFY(!painted.isEmpty());
        QTest::keyClick(window, Qt::Key_W);
        QCOMPARE(picker->property("currentIndex").toInt(), 7);
        QVERIFY(overlay->isVisible());
        QVERIFY(overlay->property("checked").toBool());
        QTRY_VERIFY(visual->property("lastRainPulse").toDouble() > 0);
        QTest::keyClick(window, Qt::Key_L);
        QCOMPARE(picker->property("currentIndex").toInt(), 8);
        QVERIFY(overlay->property("checked").toBool());
        QTRY_VERIFY(visual->property("lastRainPulse").toDouble() > 0);
        auto *moonPulse = item(window->contentItem(), "moonPulse");
        QVERIFY(moonPulse);
        QVERIFY(moonPulse->isVisible());
        const auto clickCenter = [window](QQuickItem *control) {
            const QPoint center = control->mapToScene(
                QPointF(control->width() / 2, control->height() / 2)).toPoint();
            QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, center);
        };
        painted.clear();
        clickCenter(moonPulse);
        QVERIFY(window->property("moonPulse").toBool());
        QTRY_VERIFY(!painted.isEmpty());
        QTest::keyClick(window, Qt::Key_X);
        QCOMPARE(picker->property("currentIndex").toInt(), 9);
        QVERIFY(overlay->property("checked").toBool());
        QTRY_VERIFY(visual->property("blastPlumeReady").toBool());
        QTRY_VERIFY(visual->property("blastStart").toDouble() > 0);
        QTRY_COMPARE(visual->property("blastExposure").toDouble(), 1.0);
        QTRY_COMPARE(visual->property("blastExposure").toDouble(), 0.0);
        QTRY_VERIFY(visual->property("rainTravel").toDouble() > 0.1);
        QTRY_VERIFY(QDateTime::currentMSecsSinceEpoch() - visual->property("blastStart").toDouble() > 2450);
        painted.clear();
        QTRY_VERIFY(!painted.isEmpty());

        // Advance past the dust to check the final view through the glass.
        QVERIFY(visual->setProperty("blastStart", QDateTime::currentMSecsSinceEpoch() - 7100.0));
        const QPointF paneStart = visual->mapToScene(QPointF(visual->width() * 0.10, visual->height() * 0.14));
        const QPointF paneEnd = visual->mapToScene(QPointF(visual->width() * 0.45, visual->height() * 0.49));
        const auto rainOnBlack = [window, paneStart, paneEnd] {
            const QImage frame = window->grabWindow();
            const double dpr = frame.devicePixelRatio();
            const QRect pane((paneStart * dpr).toPoint(), (paneEnd * dpr).toPoint());
            int black = 0;
            int colored = 0;
            for (int y = pane.top(); y <= pane.bottom(); y += 2) {
                for (int x = pane.left(); x <= pane.right(); x += 2) {
                    const QColor pixel = frame.pixelColor(x, y);
                    if (pixel == QColor(Qt::black))
                        ++black;
                    else if (pixel.value() > 55 && pixel.saturation() > 65)
                        ++colored;
                }
            }
            return black > 100 && colored > 4 && black > colored * 10;
        };
        QTRY_VERIFY(rainOnBlack());
        painted.clear();
        QTest::keyClick(window, Qt::Key_H);
        QCOMPARE(picker->property("currentIndex").toInt(), 10);
        QVERIFY(overlay->property("checked").toBool());
        QTRY_VERIFY(!painted.isEmpty());
        QTRY_VERIFY(visual->property("harvestFlightTime").toDouble() > 0);
        QTRY_VERIFY(visual->property("harvestStarBeatTime").toDouble() > 0);
        painted.clear();
        QTest::keyClick(window, Qt::Key_G);
        QCOMPARE(picker->property("currentIndex").toInt(), 11);
        QVERIFY(overlay->isVisible());
        QVERIFY(overlay->property("checked").toBool());
        QTRY_VERIFY(!painted.isEmpty());
        QTRY_VERIFY(visual->property("frogCroakTime").toDouble() > 0);
        QTest::keyClick(window, Qt::Key_F);
        QTRY_COMPARE(window->visibility(), QWindow::FullScreen);
        QTest::keyClick(window, Qt::Key_Escape);
        QTRY_VERIFY(window->visibility() != QWindow::FullScreen);
        clickCenter(overlay);
        QCOMPARE(window->property("weatherWindowOverlay").toBool(), false);
        painted.clear();
        QTest::keyClick(window, Qt::Key_J);
        QCOMPARE(picker->property("currentIndex").toInt(), 12);
        QVERIFY(overlay->isVisible());
        QTRY_VERIFY(!painted.isEmpty());
        QTRY_VERIFY(visual->property("sceneBeatTime").toDouble() > 0);
        const double firstChristmasBeat = visual->property("sceneBeatTime").toDouble();
        QTRY_VERIFY(visual->property("sceneBeatTime").toDouble() > firstChristmasBeat);
        painted.clear();
        QVERIFY(visual->setProperty("nightSceneStart", QDateTime::currentMSecsSinceEpoch() - 7200.0));
        QTRY_VERIFY(!painted.isEmpty());
        QVERIFY(!window->grabWindow().isNull());
        const auto elfHatVisible = [window, visual] {
            const QImage frame = window->grabWindow();
            const double unit = std::min(visual->width(), visual->height());
            const QPointF hat = visual->mapToScene(QPointF(visual->width() * 0.17,
                                       visual->height() - unit * (0.044 * 1.39 + 0.15)));
            const QPoint center = (hat * frame.devicePixelRatio()).toPoint();
            const int radius = qRound(unit * frame.devicePixelRatio() * 0.036);
            for (int y = center.y() - radius; y <= center.y() + radius; ++y) {
                for (int x = center.x() - radius; x <= center.x() + radius; ++x) {
                    const QColor pixel = frame.pixelColor(x, y);
                    if (pixel.red() > 135 && pixel.red() > pixel.green() * 2
                        && pixel.red() > pixel.blue() * 1.6)
                        return true;
                }
            }
            return false;
        };
        QVERIFY(!elfHatVisible());
        clickCenter(overlay);
        QVERIFY(window->property("weatherWindowOverlay").toBool());
        QVERIFY(visual->property("elfPeekStart").toDouble() > 0);
        QVERIFY(visual->setProperty("elfPeekStart", QDateTime::currentMSecsSinceEpoch() - 1800.0));
        QTRY_VERIFY(elfHatVisible());
        clickCenter(overlay);
        QTRY_VERIFY(!elfHatVisible());
        painted.clear();
        QTest::keyClick(window, Qt::Key_M);
        QCOMPARE(picker->property("currentIndex").toInt(), 13);
        QVERIFY(overlay->isVisible());
        QTRY_VERIFY(!painted.isEmpty());
        QTRY_VERIFY(visual->property("sceneBeatTime").toDouble() > 0);
        const auto morningSashVisible = [window, visual] {
            const QImage image = window->grabWindow();
            const QPointF sash = visual->mapToScene(QPointF(visual->width() / 2,
                                                            visual->height() * 0.4));
            return image.pixelColor((sash * image.devicePixelRatio()).toPoint()) == QColor("#52636a");
        };
        QVERIFY(!morningSashVisible());
        clickCenter(overlay);
        QVERIFY(window->property("weatherWindowOverlay").toBool());
        QTRY_VERIFY(morningSashVisible());
        clickCenter(overlay);
        QTRY_VERIFY(!morningSashVisible());
        painted.clear();
        QTest::keyClick(window, Qt::Key_S);
        QCOMPARE(picker->property("currentIndex").toInt(), 14);
        QTRY_VERIFY(visual->property("sharkImageReady").toBool());
        QTRY_VERIFY(visual->property("sceneBeatTime").toDouble() > 0);
        QTRY_VERIFY(!painted.isEmpty());
        QTest::keyClick(window, Qt::Key_Right);
        QCOMPARE(picker->property("currentIndex").toInt(), 0);
        QTest::keyClick(window, Qt::Key_Left);
        QCOMPARE(picker->property("currentIndex").toInt(), 14);
        QTest::keyClick(window, Qt::Key_1);
        QTest::keyClick(window, Qt::Key_N);
        QCOMPARE(picker->property("currentIndex").toInt(), 3);
        QTRY_VERIFY_WITH_TIMEOUT(visual->property("sprintProgress").toDouble() < 0.8, 2000);
        for (int palette : {1, 2, 0}) {
            QTest::keyClick(window, Qt::Key_P);
            QCOMPARE(window->property("paletteIndex").toInt(), palette);
            QVERIFY(!window->grabWindow().isNull());
        }
        QTest::keyClick(window, Qt::Key_F);
        QTRY_COMPARE(window->visibility(), QWindow::FullScreen);
        QTest::keyClick(window, Qt::Key_Escape);
        QTRY_VERIFY(window->visibility() != QWindow::FullScreen);

        QVERIFY2(warnings.isEmpty(), qPrintable(warnings.join('\n')));
        QCoreApplication::removeTranslator(&translator);
    }
};

QTEST_MAIN(ResonanceTests)
#include "resonance_tests.moc"
