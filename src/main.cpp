#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QCoreApplication>
#include <QDesktopServices>
#include <QDir>
#include <QProcess>
#include <QUrl>
#include <QObject>

class AppLauncher : public QObject
{
    Q_OBJECT
public:
    using QObject::QObject;

    Q_INVOKABLE bool launch(const QString &appName)
    {
        if (appName == QStringLiteral("Files"))
            return QDesktopServices::openUrl(QUrl::fromLocalFile(QDir::homePath()));
        return false;
    }

    Q_INVOKABLE QString currentPath() const
    {
        return m_workingDirectory.absolutePath();
    }

    Q_INVOKABLE QString runCommand(const QString &command)
    {
        const QString trimmed = command.trimmed();
        if (trimmed.isEmpty())
            return QString();

        QProcess process;
        process.setWorkingDirectory(m_workingDirectory.absolutePath());

        const bool isCd = trimmed == QStringLiteral("cd")
            || trimmed.startsWith(QStringLiteral("cd "));
        QString shellCommand = trimmed;

        if (isCd) {
            QString target = trimmed.mid(2).trimmed();
            if (target.isEmpty() || target == QStringLiteral("~"))
                target = QDir::homePath();
            shellCommand = QStringLiteral("cd -- ") + target + QStringLiteral(" && pwd");
        }

        process.start(QStringLiteral("/bin/bash"),
                      {QStringLiteral("-lc"), shellCommand});

        if (!process.waitForStarted(2000))
            return QStringLiteral("ST Terminal: could not start shell.\n");

        if (!process.waitForFinished(10000)) {
            process.kill();
            process.waitForFinished();
            return QStringLiteral("Command timed out (10 seconds).\n");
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

private:
    QDir m_workingDirectory{QDir::homePath()};
};

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QCoreApplication::setApplicationName("ST OS");
    QCoreApplication::setApplicationVersion("0.1.0");
    QCoreApplication::setOrganizationName("ST");

    AppLauncher launcher;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("appLauncher", &launcher);
    engine.load(QUrl(QStringLiteral("qrc:/STOS/qml/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}

#include "main.moc"
