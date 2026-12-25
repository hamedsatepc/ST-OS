#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QCoreApplication>
#include <QDesktopServices>
#include <QDir>
#include <QProcess>
#include <QStandardPaths>
#include <QUrl>
#include <QObject>
#include <QStringList>

class AppLauncher : public QObject
{
    Q_OBJECT

public:
    using QObject::QObject;

    Q_INVOKABLE bool launch(const QString &appName)
    {
        if (appName == QStringLiteral("Files")) {
            return QDesktopServices::openUrl(
                QUrl::fromLocalFile(QDir::homePath()));
        }

        QStringList candidates;

        if (appName == QStringLiteral("Terminal")) {
            candidates << QStringLiteral("xfce4-terminal")
                       << QStringLiteral("x-terminal-emulator");
        } else if (appName == QStringLiteral("Settings")) {
            candidates << QStringLiteral("xfce4-settings-manager");
        } else {
            return false;
        }

        for (const QString &candidate : candidates) {
            const QString executable = QStandardPaths::findExecutable(candidate);
            if (!executable.isEmpty()) {
                return QProcess::startDetached(executable, {});
            }
        }

        return false;
    }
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

    if (engine.rootObjects().isEmpty()) {
        return 1;
    }

    return app.exec();
}

#include "main.moc"
