#pragma once

#include <QAbstractListModel>
#include <QFileInfoList>
#include <QString>
#include <QVariantMap>

class FileSystemModel final : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(QString currentPath READ currentPath NOTIFY currentPathChanged)
    Q_PROPERTY(QString homePath READ homePath CONSTANT)
    Q_PROPERTY(QString searchQuery READ searchQuery WRITE setSearchQuery NOTIFY searchQueryChanged)
    Q_PROPERTY(bool showHidden READ showHidden WRITE setShowHidden NOTIFY showHiddenChanged)
    Q_PROPERTY(QString statusMessage READ statusMessage NOTIFY statusMessageChanged)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    Q_PROPERTY(bool canGoUp READ canGoUp NOTIFY currentPathChanged)
    Q_PROPERTY(bool isTrash READ isTrash NOTIFY currentPathChanged)
    Q_PROPERTY(bool clipboardHasItem READ clipboardHasItem NOTIFY clipboardChanged)
    Q_PROPERTY(QString clipboardAction READ clipboardAction NOTIFY clipboardChanged)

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
    QString statusMessage() const;
    QString errorMessage() const;
    int count() const;
    bool canGoUp() const;
    bool isTrash() const;
    bool clipboardHasItem() const;
    QString clipboardAction() const;

    void setSearchQuery(const QString &query);
    void setShowHidden(bool enabled);

    Q_INVOKABLE bool navigate(const QString &path);
    Q_INVOKABLE bool goHome();
    Q_INVOKABLE bool goUp();
    Q_INVOKABLE void refresh();
    Q_INVOKABLE QString standardPath(const QString &place) const;
    Q_INVOKABLE bool openItem(int row);
    Q_INVOKABLE bool createFolder(const QString &name);
    Q_INVOKABLE bool renameItem(int row, const QString &newName);
    Q_INVOKABLE bool copyItem(int row);
    Q_INVOKABLE bool cutItem(int row);
    Q_INVOKABLE bool paste();
    Q_INVOKABLE bool moveToTrash(int row);
    Q_INVOKABLE bool restoreItem(int row);
    Q_INVOKABLE bool deletePermanently(int row);
    Q_INVOKABLE bool emptyTrash();
    Q_INVOKABLE void clearClipboard();

signals:
    void currentPathChanged();
    void searchQueryChanged();
    void showHiddenChanged();
    void statusMessageChanged();
    void errorMessageChanged();
    void countChanged();
    void clipboardChanged();

private:
    void setStatus(const QString &message);
    void setError(const QString &message);
    QString sizeText(qint64 bytes) const;
    QString uniqueDestination(const QString &sourcePath) const;
    bool copyPathRecursively(const QString &sourcePath, const QString &destinationPath) const;
    bool removePath(const QString &path) const;
    QFileInfo infoAt(int row) const;
    QString trashFilesPath() const;
    QString trashInfoPath() const;
    void reloadEntries();

    QString m_currentPath;
    QString m_homePath;
    QString m_searchQuery;
    QString m_statusMessage;
    QString m_errorMessage;
    QFileInfoList m_entries;
    bool m_showHidden = false;
    QString m_clipboardPath;
    bool m_clipboardIsCut = false;
};
