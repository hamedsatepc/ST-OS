#pragma once

#include <QAbstractListModel>
#include <QFileInfoList>
#include <QVariantList>
#include <QVariantMap>
#include <QUrl>

class FileSystemModel final : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(QString currentPath READ currentPath NOTIFY currentPathChanged)
    Q_PROPERTY(QString homePath READ homePath CONSTANT)
    Q_PROPERTY(QString searchQuery READ searchQuery WRITE setSearchQuery NOTIFY searchQueryChanged)
    Q_PROPERTY(bool showHidden READ showHidden WRITE setShowHidden NOTIFY showHiddenChanged)
    Q_PROPERTY(QString sortMode READ sortMode WRITE setSortMode NOTIFY sortModeChanged)
    Q_PROPERTY(QString statusMessage READ statusMessage NOTIFY statusMessageChanged)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    Q_PROPERTY(bool canGoUp READ canGoUp NOTIFY currentPathChanged)
    Q_PROPERTY(bool isTrash READ isTrash NOTIFY currentPathChanged)
    Q_PROPERTY(bool clipboardHasItem READ clipboardHasItem NOTIFY clipboardChanged)
    Q_PROPERTY(QString clipboardAction READ clipboardAction NOTIFY clipboardChanged)
    Q_PROPERTY(QVariantList storageVolumes READ storageVolumes NOTIFY storageVolumesChanged)
    Q_PROPERTY(QVariantList desktopItems READ desktopItems NOTIFY desktopItemsChanged)
    Q_PROPERTY(QVariantList diskDevices READ diskDevices NOTIFY diskDevicesChanged)

public:
    enum Roles {
        NameRole = Qt::UserRole + 1,
        PathRole,
        IsDirRole,
        SizeRole,
        ModifiedRole,
        TypeRole,
        IconRole,
        HiddenRole
    };
    Q_ENUM(Roles)

    explicit FileSystemModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    QString currentPath() const;
    QString homePath() const;
    QString searchQuery() const;
    bool showHidden() const;
    QString sortMode() const;
    QString statusMessage() const;
    QString errorMessage() const;
    int count() const;
    bool canGoUp() const;
    bool isTrash() const;
    bool clipboardHasItem() const;
    QString clipboardAction() const;
    QVariantList storageVolumes() const;
    QVariantList desktopItems() const;
    QVariantList diskDevices() const;

    void setSearchQuery(const QString &query);
    void setShowHidden(bool enabled);
    void setSortMode(const QString &mode);

    Q_INVOKABLE bool navigate(const QString &path);
    Q_INVOKABLE bool goHome();
    Q_INVOKABLE bool goUp();
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void refreshDiskInfo();
    Q_INVOKABLE QString standardPath(const QString &place) const;
    Q_INVOKABLE bool openItem(int row);
    Q_INVOKABLE QString pathAt(int row) const;
    Q_INVOKABLE bool openPath(const QString &path);
    Q_INVOKABLE QUrl localFileUrl(const QString &path) const;
    Q_INVOKABLE QVariantMap detailsForPath(const QString &path) const;
    Q_INVOKABLE QString previewKind(const QString &path) const;
    Q_INVOKABLE QString readTextFile(const QString &path) const;

    Q_INVOKABLE bool createFolder(const QString &name);
    Q_INVOKABLE bool createTextFile(const QString &name);
    Q_INVOKABLE bool createDesktopFolder(const QString &name);
    Q_INVOKABLE bool createDesktopTextFile(const QString &name);
    Q_INVOKABLE bool renameItem(int row, const QString &newName);
    Q_INVOKABLE bool renamePath(const QString &path, const QString &newName);

    Q_INVOKABLE bool copyItem(int row);
    Q_INVOKABLE bool cutItem(int row);
    Q_INVOKABLE bool copyPaths(const QVariantList &paths);
    Q_INVOKABLE bool cutPaths(const QVariantList &paths);
    Q_INVOKABLE bool paste();
    Q_INVOKABLE bool moveToTrash(int row);
    Q_INVOKABLE bool movePathsToTrash(const QVariantList &paths);
    Q_INVOKABLE bool restoreItem(int row);
    Q_INVOKABLE bool restorePaths(const QVariantList &paths);
    Q_INVOKABLE bool deletePermanently(int row);
    Q_INVOKABLE bool deletePathsPermanently(const QVariantList &paths);
    Q_INVOKABLE bool emptyTrash();
    Q_INVOKABLE void clearClipboard();

signals:
    void currentPathChanged();
    void searchQueryChanged();
    void showHiddenChanged();
    void sortModeChanged();
    void statusMessageChanged();
    void errorMessageChanged();
    void countChanged();
    void clipboardChanged();
    void storageVolumesChanged();
    void desktopItemsChanged();
    void diskDevicesChanged();

private:
    void setStatus(const QString &message);
    void setError(const QString &message);
    QString sizeText(qint64 bytes) const;
    QString uniqueDestination(const QString &sourcePath, const QString &destinationDirectory = QString()) const;
    bool copyPathRecursively(const QString &sourcePath, const QString &destinationPath) const;
    bool removePath(const QString &path) const;
    bool isProtectedPath(const QString &path) const;
    QFileInfo infoAt(int row) const;
    QFileInfoList fileInfoList(const QString &path) const;
    QString trashVirtualPath() const;
    QString trashFilesPath() const;
    QString trashInfoPath() const;
    QStringList trashFilesDirectories() const;
    QString trashInfoPathForItem(const QString &itemPath) const;
    void reloadEntries();

    QString m_currentPath;
    QString m_homePath;
    QString m_searchQuery;
    QString m_sortMode = QStringLiteral("Name");
    QString m_statusMessage;
    QString m_errorMessage;
    QFileInfoList m_entries;
    bool m_showHidden = false;
    QStringList m_clipboardPaths;
    bool m_clipboardIsCut = false;
    QVariantList m_diskDevices;
};
