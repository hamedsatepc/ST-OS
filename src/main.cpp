#include <QGuiApplication>
#include <QFont>
#include <QtWebEngineQuick/qtwebenginequickglobal.h>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QCoreApplication>
#include <QDesktopServices>
#include <QDir>
#include <QProcess>
#include <QUrl>
#include <QObject>
#include <QStringList>
#include <QRegularExpression>
#include "filesystemmodel.h"

class AppLauncher : public QObject
{
    Q_OBJECT
public:
    using QObject::QObject;

    Q_INVOKABLE bool launch(const QString &appName)
    {
        if (appName == QStringLiteral("Files")) {
            emit openAppRequested(QStringLiteral("Files"));
            return true;
        }
        return false;
    }

    Q_INVOKABLE QString currentPath() const
    {
        return m_workingDirectory.absolutePath();
    }

    Q_INVOKABLE void setApplicationFont(const QString &family, int scale)
    {
        QFont font = QGuiApplication::font();
        if (!family.trimmed().isEmpty())
            font.setFamily(family);
        const int baseSize = font.pointSize() > 0 ? font.pointSize() : 10;
        font.setPointSize(qBound(7, baseSize * scale / 100, 24));
        QGuiApplication::setFont(font);
    }

    Q_INVOKABLE QString runCommand(const QString &command)
    {
        const QString trimmed = command.trimmed();
        if (trimmed.isEmpty())
            return QString();

        const QStringList parts = trimmed.split(QRegularExpression(QStringLiteral("\\s+")), Qt::SkipEmptyParts);

        if (parts.first() == QStringLiteral("st"))
            return runStCommand(parts.mid(1));

        if (trimmed == QStringLiteral("clear"))
            return QStringLiteral("__ST_CLEAR__");

        return runSystemCommand(trimmed);
    }

signals:
    void openAppRequested(const QString &appName);

private:
    QString runStCommand(const QStringList &args)
    {
        if (args.isEmpty() || args.first() == QStringLiteral("help")) {
            return QStringLiteral(
                "ST SHELL 0.1.0\\n"
                "  st help                 Show this help\\n"
                "  st version              Show ST OS version\\n"
                "  st info                 Show system identity\\n"
                "  st apps                 List ST desktop apps\\n"
                "  st open <app>           Open an ST app\\n"
                "  st clear                Clear terminal output\\n"
                "  st pwd                  Show current directory\\n"
                "  st theme <light|dark>   Theme command (coming soon)\\n");
        }

        const QString action = args.at(0);

        if (action == QStringLiteral("version"))
            return QStringLiteral("ST OS Developer Preview 0.1.0\\nST Shell 0.1.0\\n");

        if (action == QStringLiteral("info"))
            return QStringLiteral("Name: ST OS\\nBase: Linux\\nDesktop: ST Desktop\\nShell: ST Shell 0.1.0\\n");

        if (action == QStringLiteral("apps"))
            return QStringLiteral("Installed in ST Desktop:\\n  terminal  - ST Terminal\\n  settings  - ST Settings\\n  files     - File manager launcher\\n  about     - About ST\\n");

        if (action == QStringLiteral("pwd"))
            return m_workingDirectory.absolutePath() + QLatin1Char('\n');

        if (action == QStringLiteral("clear"))
            return QStringLiteral("__ST_CLEAR__");

        if (action == QStringLiteral("theme")) {
            if (args.size() < 2)
                return QStringLiteral("Usage: st theme <light|dark>\\n");
            return QStringLiteral("Theme profiles will be connected to the ST appearance service in a later milestone.\\n");
        }

        if (action == QStringLiteral("open")) {
            if (args.size() != 2)
                return QStringLiteral("Usage: st open <terminal|settings|files|about>\\n");

            const QString app = args.at(1).toLower();
            if (app == QStringLiteral("terminal") || app == QStringLiteral("settings") || app == QStringLiteral("about")) {
                emit openAppRequested(app == QStringLiteral("terminal") ? QStringLiteral("Terminal") :
                                      app == QStringLiteral("settings") ? QStringLiteral("Settings") :
                                                                         QStringLiteral("About ST"));
                return QStringLiteral("Opening %1...\\n").arg(app);
            }
            if (app == QStringLiteral("files")) {
                launch(QStringLiteral("Files"));
                return QStringLiteral("Opening files...\\n");
            }
            return QStringLiteral("Unknown ST app: %1\\nUse 'st apps' to list apps.\\n").arg(app);
        }

        return QStringLiteral("Unknown ST command: %1\\nRun 'st help' for available commands.\\n").arg(action);
    }

    QString runSystemCommand(const QString &command)
    {
        QProcess process;
        process.setWorkingDirectory(m_workingDirectory.absolutePath());

        const bool isCd = command == QStringLiteral("cd")
            || command.startsWith(QStringLiteral("cd "));
        QString shellCommand = command;

        if (isCd) {
            QString target = command.mid(2).trimmed();
            if (target.isEmpty() || target == QStringLiteral("~"))
                target = QDir::homePath();
            shellCommand = QStringLiteral("cd -- ") + target + QStringLiteral(" && pwd");
        }

        process.start(QStringLiteral("/bin/bash"),
                      {QStringLiteral("-lc"), shellCommand});

        if (!process.waitForStarted(2000))
            return QStringLiteral("ST Shell: could not start command interpreter.\\n");

        if (!process.waitForFinished(10000)) {
            process.kill();
            process.waitForFinished();
            return QStringLiteral("Command timed out (10 seconds).\\n");
        }

        const QString output = QString::fromLocal8Bit(process.readAllStandardOutput());
        const QString error = QString::fromLocal8Bit(process.readAllStandardError());

        if (isCd && process.exitCode() == 0) {
            const QString newPath = output.trimmed();
            if (!newPath.isEmpty())
                m_workingDirectory = QDir(newPath);
            return QString();
        }
        return output + error;
    }

    QDir m_workingDirectory{QDir::homePath()};
};

int main(int argc, char *argv[])
{
    QCoreApplication::setAttribute(Qt::AA_ShareOpenGLContexts);
    QtWebEngineQuick::initialize();
    QGuiApplication app(argc, argv);
    QCoreApplication::setApplicationName("ST OS");
    QCoreApplication::setApplicationVersion("0.1.0");
    QCoreApplication::setOrganizationName("ST");

    AppLauncher launcher;
    FileSystemModel fileManager;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("appLauncher", &launcher);
    engine.rootContext()->setContextProperty("fileManager", &fileManager);
    QObject::connect(&launcher, &AppLauncher::openAppRequested,
                     &engine, [&engine](const QString &appName) {
        const auto roots = engine.rootObjects();
        if (!roots.isEmpty())
            roots.first()->setProperty("activeApp", appName);
    });

    engine.load(QUrl(QStringLiteral("qrc:/STOS/qml/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}

#include "main.moc"
