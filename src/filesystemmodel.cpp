#include "filesystemmodel.h"

#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QMimeDatabase>
#include <QStandardPaths>
#include <QStringList>
#include <QUrl>

#include <algorithm>

FileSystemModel::FileSystemModel(QObject *parent)
    : QAbstractListModel(parent),
      m_homePath(QDir::homePath()),
      m_currentPath(QDir::homePath())
{
    const QString trashRoot = QDir(QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation))
        .filePath(QStringLiteral("Trash"));
    const QString trashFiles = QDir(trashRoot).filePath(QStringLiteral("files"));
    const QString trashInfo = QDir(trashRoot).filePath(QStringLiteral("info"));
    const QFileDevice::Permissions privatePermissions =
        QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner;
    QDir().mkpath(trashFiles);
    QDir().mkpath(trashInfo);
    QFile::setPermissions(trashRoot, privatePermissions);
    QFile::setPermissions(trashFiles, privatePermissions);
    QFile::setPermissions(trashInfo, privatePermissions);
    reloadEntries();
}

int FileSystemModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_entries.size();
}

QVariant FileSystemModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_entries.size())
        return {};

    const QFileInfo info = m_entries.at(index.row());
    switch (role) {
    case Qt::DisplayRole:
    case NameRole:
        return info.fileName();
    case PathRole:
        return info.absoluteFilePath();
    case IsDirRole:
        return info.isDir() && !info.isSymLink();
    case SizeRole:
        return info.isDir() ? QStringLiteral("—") : sizeText(info.size());
    case ModifiedRole:
        return info.lastModified().isValid()
            ? info.lastModified().toString(QStringLiteral("yyyy-MM-dd  hh:mm"))
            : QStringLiteral("—");
    case TypeRole:
        if (info.isSymLink())
            return QStringLiteral("Link");
        if (info.isDir())
            return QStringLiteral("Folder");
        if (info.suffix().isEmpty())
            return QStringLiteral("File");
        return info.suffix().toUpper() + QStringLiteral(" file");
    case IconRole:
        if (info.isSymLink())
            return QString::fromUtf8("↗");
        if (info.isDir())
            return QString::fromUtf8("▰");
        const QString suffix = info.suffix().toLower();
        if (suffix == QStringLiteral("png") || suffix == QStringLiteral("jpg")
            || suffix == QStringLiteral("jpeg") || suffix == QStringLiteral("webp")
            || suffix == QStringLiteral("gif"))
            return QString::fromUtf8("▧");
        if (suffix == QStringLiteral("pdf"))
            return QString::fromUtf8("▤");
        if (suffix == QStringLiteral("mp3") || suffix == QStringLiteral("wav")
            || suffix == QStringLiteral("ogg") || suffix == QStringLiteral("flac"))
            return QString::fromUtf8("♫");
        if (suffix == QStringLiteral("mp4") || suffix == QStringLiteral("mkv")
            || suffix == QStringLiteral("webm"))
            return QString::fromUtf8("▶");
        if (suffix == QStringLiteral("zip") || suffix == QStringLiteral("gz")
            || suffix == QStringLiteral("tar") || suffix == QStringLiteral("7z"))
            return QString::fromUtf8("▦");
        if (suffix == QStringLiteral("qml") || suffix == QStringLiteral("cpp")
            || suffix == QStringLiteral("h") || suffix == QStringLiteral("py")
            || suffix == QStringLiteral("js"))
            return QStringLiteral("</>");
        return QString::fromUtf8("▧");
    case HiddenRole:
        return info.fileName().startsWith(QLatin1Char('.'));
    default:
        return {};
    }
}

QHash<int, QByteArray> FileSystemModel::roleNames() const
{
    return {
        {NameRole, "name"},
        {PathRole, "path"},
        {IsDirRole, "isDir"},
        {SizeRole, "size"},
        {ModifiedRole, "modified"},
        {TypeRole, "type"},
        {IconRole, "icon"},
        {HiddenRole, "hidden"}
    };
}

QString FileSystemModel::currentPath() const { return m_currentPath; }
QString FileSystemModel::homePath() const { return m_homePath; }
QString FileSystemModel::searchQuery() const { return m_searchQuery; }
bool FileSystemModel::showHidden() const { return m_showHidden; }
QString FileSystemModel::statusMessage() const { return m_statusMessage; }
QString FileSystemModel::errorMessage() const { return m_errorMessage; }
int FileSystemModel::count() const { return m_entries.size(); }
bool FileSystemModel::canGoUp() const { return QDir(m_currentPath).absolutePath() != QDir(m_currentPath).rootPath(); }
bool FileSystemModel::isTrash() const { return QDir::cleanPath(m_currentPath) == QDir::cleanPath(trashFilesPath()); }
bool FileSystemModel::clipboardHasItem() const { return !m_clipboardPath.isEmpty(); }
QString FileSystemModel::clipboardAction() const
{
    return !clipboardHasItem() ? QString() :
           (m_clipboardIsCut ? QStringLiteral("Move") : QStringLiteral("Copy"));
}

void FileSystemModel::setSearchQuery(const QString &query)
{
    if (m_searchQuery == query)
        return;
    m_searchQuery = query;
    emit searchQueryChanged();
    reloadEntries();
}

void FileSystemModel::setShowHidden(bool enabled)
{
    if (m_showHidden == enabled)
        return;
    m_showHidden = enabled;
    emit showHiddenChanged();
    reloadEntries();
}

bool FileSystemModel::navigate(const QString &path)
{
    const QString cleaned = QDir::cleanPath(QFileInfo(path).absoluteFilePath());
    const QFileInfo target(cleaned);
    if (!target.exists() || !target.isDir()) {
        setError(QStringLiteral("Folder does not exist: %1").arg(path));
        return false;
    }
    if (!target.isReadable()) {
        setError(QStringLiteral("Permission denied: %1").arg(path));
        return false;
    }

    if (m_currentPath != cleaned) {
        m_currentPath = cleaned;
        m_searchQuery.clear();
        emit searchQueryChanged();
        emit currentPathChanged();
    }
    setError(QString());
    reloadEntries();
    return true;
}

bool FileSystemModel::goHome()
{
    return navigate(m_homePath);
}

bool FileSystemModel::goUp()
{
    const QString parent = QDir(m_currentPath).absoluteFilePath(QStringLiteral(".."));
    if (parent == m_currentPath)
        return false;
    return navigate(parent);
}

void FileSystemModel::refresh()
{
    reloadEntries();
}

QString FileSystemModel::standardPath(const QString &place) const
{
    if (place.compare(QStringLiteral("Home"), Qt::CaseInsensitive) == 0)
        return m_homePath;
    if (place.compare(QStringLiteral("Root"), Qt::CaseInsensitive) == 0)
        return QStringLiteral("/");
    if (place.compare(QStringLiteral("Trash"), Qt::CaseInsensitive) == 0)
        return trashFilesPath();
    QStandardPaths::StandardLocation location = QStandardPaths::HomeLocation;
    if (place == QStringLiteral("Desktop")) location = QStandardPaths::DesktopLocation;
    else if (place == QStringLiteral("Documents")) location = QStandardPaths::DocumentsLocation;
    else if (place == QStringLiteral("Downloads")) location = QStandardPaths::DownloadLocation;
    else if (place == QStringLiteral("Pictures")) location = QStandardPaths::PicturesLocation;
    else if (place == QStringLiteral("Music")) location = QStandardPaths::MusicLocation;
    else if (place == QStringLiteral("Videos")) location = QStandardPaths::MoviesLocation;

    const QString path = QStandardPaths::writableLocation(location);
    return path.isEmpty() ? m_homePath : path;
}

bool FileSystemModel::openItem(int row)
{
    const QFileInfo info = infoAt(row);
    if (!info.exists()) {
        setError(QStringLiteral("The selected item no longer exists."));
        return false;
    }

    if (info.isDir())
        return navigate(info.absoluteFilePath());

    const bool opened = QDesktopServices::openUrl(QUrl::fromLocalFile(info.absoluteFilePath()));
    if (!opened)
        setError(QStringLiteral("Could not open %1.").arg(info.fileName()));
    else
        setError(QString());
    return opened;
}

bool FileSystemModel::createFolder(const QString &name)
{
    const QString cleanName = name.trimmed();
    if (cleanName.isEmpty() || cleanName == QStringLiteral(".")
        || cleanName == QStringLiteral("..")
        || cleanName.contains(QLatin1Char('/'))
        || cleanName.contains(QChar(92))) {
        setError(QStringLiteral("Enter a valid folder name."));
        return false;
    }

    if (QFileInfo::exists(QDir(m_currentPath).filePath(cleanName))) {
        setError(QStringLiteral("An item with that name already exists."));
        return false;
    }
    if (!QDir(m_currentPath).mkdir(cleanName)) {
        setError(QStringLiteral("Could not create the folder. Check permissions."));
        return false;
    }
    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Created folder: %1").arg(cleanName));
    return true;
}

bool FileSystemModel::renameItem(int row, const QString &newName)
{
    const QFileInfo source = infoAt(row);
    const QString cleanName = newName.trimmed();
    if (!source.exists()) {
        setError(QStringLiteral("The selected item no longer exists."));
        return false;
    }
    if (cleanName.isEmpty() || cleanName == QStringLiteral(".")
        || cleanName == QStringLiteral("..")
        || cleanName.contains(QLatin1Char('/'))
        || cleanName.contains(QChar(92))) {
        setError(QStringLiteral("Enter a valid name."));
        return false;
    }

    const QString destination = QDir(source.absolutePath()).filePath(cleanName);
    if (QFileInfo::exists(destination)) {
        setError(QStringLiteral("An item with that name already exists."));
        return false;
    }
    if (!QDir().rename(source.absoluteFilePath(), destination)) {
        setError(QStringLiteral("Rename failed. Check permissions."));
        return false;
    }

    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Renamed to %1").arg(cleanName));
    return true;
}

bool FileSystemModel::copyItem(int row)
{
    const QFileInfo source = infoAt(row);
    if (!source.exists()) {
        setError(QStringLiteral("The selected item no longer exists."));
        return false;
    }
    m_clipboardPath = source.absoluteFilePath();
    m_clipboardIsCut = false;
    emit clipboardChanged();
    setError(QString());
    setStatus(QStringLiteral("Copied %1. Choose a destination and press Paste.").arg(source.fileName()));
    return true;
}

bool FileSystemModel::cutItem(int row)
{
    const QFileInfo source = infoAt(row);
    if (!source.exists()) {
        setError(QStringLiteral("The selected item no longer exists."));
        return false;
    }
    m_clipboardPath = source.absoluteFilePath();
    m_clipboardIsCut = true;
    emit clipboardChanged();
    setError(QString());
    setStatus(QStringLiteral("Ready to move %1. Choose a destination and press Paste.").arg(source.fileName()));
    return true;
}

bool FileSystemModel::paste()
{
    if (m_clipboardPath.isEmpty() || !QFileInfo::exists(m_clipboardPath)) {
        setError(QStringLiteral("The ST clipboard is empty or the source no longer exists."));
        return false;
    }

    const QFileInfo sourceInfo(m_clipboardPath);
    const QString sourcePath = sourceInfo.absoluteFilePath();
    const QString destination = uniqueDestination(sourcePath);

    if (sourceInfo.isDir() && !sourceInfo.isSymLink()) {
        const QString sourcePrefix = sourcePath.endsWith(QLatin1Char('/'))
            ? sourcePath : sourcePath + QLatin1Char('/');
        if (m_currentPath == sourcePath || m_currentPath.startsWith(sourcePrefix)) {
            setError(QStringLiteral("A folder cannot be pasted inside itself."));
            return false;
        }
    }

    const bool wasCut = m_clipboardIsCut;
    bool success = false;
    if (m_clipboardIsCut) {
        success = QDir().rename(sourcePath, destination);
        if (!success) {
            success = copyPathRecursively(sourcePath, destination);
            if (success && !removePath(sourcePath)) {
                removePath(destination);
                success = false;
            }
        }
        if (success) {
            m_clipboardPath.clear();
            m_clipboardIsCut = false;
            emit clipboardChanged();
        }
    } else {
        success = copyPathRecursively(sourcePath, destination);
        if (!success)
            removePath(destination);
    }

    if (!success) {
        setError(QStringLiteral("Paste failed. Check available space and permissions."));
        return false;
    }

    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("%1 completed: %2")
                  .arg(wasCut ? QStringLiteral("Move") : QStringLiteral("Copy"))
                  .arg(QFileInfo(destination).fileName()));
    return true;
}

bool FileSystemModel::moveToTrash(int row)
{
    if (isTrash()) {
        setError(QStringLiteral("Use the permanent-delete action inside Trash."));
        return false;
    }
    const QFileInfo info = infoAt(row);
    const QString path = QDir::cleanPath(info.absoluteFilePath());
    const QStringList protectedPaths = {
        QStringLiteral("/"),
        QStringLiteral("/boot"),
        QStringLiteral("/dev"),
        QStringLiteral("/etc"),
        QStringLiteral("/home"),
        QStringLiteral("/lib"),
        QStringLiteral("/lib64"),
        QStringLiteral("/proc"),
        QStringLiteral("/root"),
        QStringLiteral("/run"),
        QStringLiteral("/sbin"),
        QStringLiteral("/sys"),
        QStringLiteral("/usr"),
        QStringLiteral("/var")
    };
    if (!info.exists() || path == m_homePath || protectedPaths.contains(path)) {
        setError(QStringLiteral("This system location is protected from Trash."));
        return false;
    }

    QFile file(path);
    if (!file.moveToTrash()) {
        setError(QStringLiteral("Could not move %1 to Trash: %2")
                     .arg(info.fileName(), file.errorString()));
        return false;
    }

    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Moved to Trash: %1").arg(info.fileName()));
    return true;
}

bool FileSystemModel::restoreItem(int row)
{
    if (!isTrash()) {
        setError(QStringLiteral("Restore is available only inside Trash."));
        return false;
    }

    const QFileInfo item = infoAt(row);
    if (!item.exists()) {
        setError(QStringLiteral("The selected Trash item no longer exists."));
        return false;
    }

    const QString metadataPath = QDir(trashInfoPath()).filePath(item.fileName() + QStringLiteral(".trashinfo"));
    QFile metadata(metadataPath);
    if (!metadata.open(QIODevice::ReadOnly | QIODevice::Text)) {
        setError(QStringLiteral("Original location information is missing for this item."));
        return false;
    }

    QString originalPath;
    while (!metadata.atEnd()) {
        const QString line = QString::fromUtf8(metadata.readLine()).trimmed();
        if (line.startsWith(QStringLiteral("Path="))) {
            originalPath = QUrl::fromPercentEncoding(line.mid(5).toUtf8());
            break;
        }
    }
    metadata.close();

    if (originalPath.isEmpty() || !QFileInfo(originalPath).isAbsolute()) {
        setError(QStringLiteral("Trash metadata contains an invalid original path."));
        return false;
    }

    QFileInfo originalInfo(originalPath);
    if (!QDir(originalInfo.absolutePath()).exists()) {
        setError(QStringLiteral("The original parent folder no longer exists."));
        return false;
    }

    QString destination = originalPath;
    if (QFileInfo::exists(destination)) {
        const QString base = originalInfo.completeBaseName().isEmpty()
            ? originalInfo.fileName() : originalInfo.completeBaseName();
        const QString suffix = originalInfo.suffix();
        int copyNumber = 1;
        do {
            QString candidate = base + QStringLiteral(" (restored %1)").arg(copyNumber++);
            if (!originalInfo.isDir() && !suffix.isEmpty())
                candidate += QLatin1Char('.') + suffix;
            destination = QDir(originalInfo.absolutePath()).filePath(candidate);
        } while (QFileInfo::exists(destination));
    }

    bool restored = QDir().rename(item.absoluteFilePath(), destination);
    if (!restored) {
        restored = copyPathRecursively(item.absoluteFilePath(), destination);
        if (restored && !removePath(item.absoluteFilePath())) {
            removePath(destination);
            restored = false;
        }
    }

    if (!restored) {
        setError(QStringLiteral("Could not restore this item. Check permissions and available space."));
        return false;
    }

    QFile::remove(metadataPath);
    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Restored to: %1").arg(destination));
    return true;
}

bool FileSystemModel::deletePermanently(int row)
{
    if (!isTrash()) {
        setError(QStringLiteral("Permanent deletion is available only inside Trash."));
        return false;
    }

    const QFileInfo item = infoAt(row);
    if (!item.exists()) {
        setError(QStringLiteral("The selected Trash item no longer exists."));
        return false;
    }

    const QString metadataPath = QDir(trashInfoPath()).filePath(item.fileName() + QStringLiteral(".trashinfo"));
    if (!removePath(item.absoluteFilePath())) {
        setError(QStringLiteral("Could not permanently delete this item."));
        return false;
    }

    QFile::remove(metadataPath);
    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Permanently deleted: %1").arg(item.fileName()));
    return true;
}

bool FileSystemModel::emptyTrash()
{
    if (!isTrash()) {
        setError(QStringLiteral("Empty Trash is available only inside Trash."));
        return false;
    }

    const QFileInfoList items = QDir(trashFilesPath()).entryInfoList(
        QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Hidden | QDir::System);
    int deleted = 0;
    for (const QFileInfo &item : items) {
        if (!removePath(item.absoluteFilePath()))
            continue;
        const QString metadataPath = QDir(trashInfoPath()).filePath(item.fileName() + QStringLiteral(".trashinfo"));
        QFile::remove(metadataPath);
        ++deleted;
    }

    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Trash emptied: %1 items removed").arg(deleted));
    return true;
}

QString FileSystemModel::trashFilesPath() const
{
    return QDir(QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation))
        .filePath(QStringLiteral("Trash/files"));
}

QString FileSystemModel::trashInfoPath() const
{
    return QDir(QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation))
        .filePath(QStringLiteral("Trash/info"));
}

void FileSystemModel::clearClipboard()
{
    if (m_clipboardPath.isEmpty())
        return;
    m_clipboardPath.clear();
    m_clipboardIsCut = false;
    emit clipboardChanged();
}

void FileSystemModel::setStatus(const QString &message)
{
    if (m_statusMessage == message)
        return;
    m_statusMessage = message;
    emit statusMessageChanged();
}

void FileSystemModel::setError(const QString &message)
{
    if (m_errorMessage == message)
        return;
    m_errorMessage = message;
    emit errorMessageChanged();
}

QString FileSystemModel::sizeText(qint64 bytes) const
{
    static const char *units[] = {"B", "KB", "MB", "GB", "TB"};
    double value = static_cast<double>(bytes);
    int unit = 0;
    while (value >= 1024.0 && unit < 4) {
        value /= 1024.0;
        ++unit;
    }
    return QStringLiteral("%1 %2").arg(value, 0, 'f', unit == 0 ? 0 : 1)
        .arg(QString::fromLatin1(units[unit]));
}

QString FileSystemModel::uniqueDestination(const QString &sourcePath) const
{
    const QFileInfo source(sourcePath);
    const QString base = source.completeBaseName().isEmpty()
        ? source.fileName() : source.completeBaseName();
    const QString suffix = source.suffix();
    QString candidateName = source.fileName() + QStringLiteral(" copy");
    if (!source.isDir() && !suffix.isEmpty())
        candidateName = base + QStringLiteral(" copy.") + suffix;

    QString candidate = QDir(m_currentPath).filePath(candidateName);
    int copyNumber = 2;
    while (QFileInfo::exists(candidate)) {
        QString numbered = base + QStringLiteral(" copy %1").arg(copyNumber++);
        if (!source.isDir() && !suffix.isEmpty())
            numbered += QLatin1Char('.') + suffix;
        candidate = QDir(m_currentPath).filePath(numbered);
    }
    return candidate;
}

bool FileSystemModel::copyPathRecursively(const QString &sourcePath,
                                          const QString &destinationPath) const
{
    const QFileInfo source(sourcePath);
    if (!source.exists() && !source.isSymLink())
        return false;

    if (source.isSymLink()) {
        const QString target = source.symLinkTarget();
        return !target.isEmpty() && QFile::link(target, destinationPath);
    }

    if (source.isDir()) {
        if (!QDir().mkpath(destinationPath))
            return false;
        const QFileInfoList children = QDir(sourcePath).entryInfoList(
            QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Hidden | QDir::System,
            QDir::Name | QDir::IgnoreCase);
        for (const QFileInfo &child : children) {
            const QString childDestination =
                QDir(destinationPath).filePath(child.fileName());
            if (!copyPathRecursively(child.absoluteFilePath(), childDestination))
                return false;
        }
        return true;
    }

    return QFile::copy(sourcePath, destinationPath);
}

bool FileSystemModel::removePath(const QString &path) const
{
    const QFileInfo info(path);
    if (info.isSymLink() || info.isFile())
        return QFile::remove(path);
    if (info.isDir())
        return QDir(path).removeRecursively();
    return false;
}

QFileInfo FileSystemModel::infoAt(int row) const
{
    if (row < 0 || row >= m_entries.size())
        return {};
    return m_entries.at(row);
}

void FileSystemModel::reloadEntries()
{
    QDir directory(m_currentPath);
    if (!directory.exists() || !directory.isReadable()) {
        beginResetModel();
        m_entries.clear();
        endResetModel();
        emit countChanged();
        setError(QStringLiteral("Cannot read this folder."));
        return;
    }

    setError(QString());
    QDir::Filters filters = QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Readable;
    if (m_showHidden)
        filters |= QDir::Hidden | QDir::System;

    QFileInfoList allEntries = directory.entryInfoList(
        filters, QDir::DirsFirst | QDir::Name | QDir::IgnoreCase);

    if (!m_searchQuery.trimmed().isEmpty()) {
        const QString query = m_searchQuery.trimmed();
        allEntries.erase(std::remove_if(allEntries.begin(), allEntries.end(),
            [&query](const QFileInfo &info) {
                return !info.fileName().contains(query, Qt::CaseInsensitive);
            }), allEntries.end());
    }

    beginResetModel();
    m_entries = allEntries;
    endResetModel();
    emit countChanged();
    setStatus(QStringLiteral("%1 items").arg(m_entries.size()));
}
