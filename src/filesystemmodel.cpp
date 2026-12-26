#include "filesystemmodel.h"

#include <QDesktopServices>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QProcess>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QStorageInfo>
#include <QTextStream>
#include <QStandardPaths>
#include <QUrl>

#include <algorithm>
#include <QSet>
#include <utility>
#include <unistd.h>

namespace {
bool validLeafName(const QString &name)
{
    const QString value = name.trimmed();
    return !value.isEmpty()
        && value != QStringLiteral(".")
        && value != QStringLiteral("..")
        && !value.contains(QLatin1Char('/'))
        && !value.contains(QChar(92))
        && !value.contains(QChar(0));
}

QString humanSize(qint64 bytes)
{
    static const char *units[] = {"B", "KB", "MB", "GB", "TB"};
    double value = static_cast<double>(qMax<qint64>(0, bytes));
    int unit = 0;
    while (value >= 1024.0 && unit < 4) {
        value /= 1024.0;
        ++unit;
    }
    return QStringLiteral("%1 %2").arg(value, 0, 'f', unit == 0 ? 0 : 1)
        .arg(QString::fromLatin1(units[unit]));
}

bool isImageSuffix(const QString &suffix)
{
    static const QSet<QString> formats = {
        QStringLiteral("png"), QStringLiteral("jpg"), QStringLiteral("jpeg"),
        QStringLiteral("webp"), QStringLiteral("gif"), QStringLiteral("bmp"),
        QStringLiteral("svg"), QStringLiteral("avif"), QStringLiteral("tif"),
        QStringLiteral("tiff")
    };
    return formats.contains(suffix.toLower());
}

bool isTextSuffix(const QString &suffix)
{
    static const QSet<QString> formats = {
        QStringLiteral("txt"), QStringLiteral("md"), QStringLiteral("rst"),
        QStringLiteral("log"), QStringLiteral("ini"), QStringLiteral("conf"),
        QStringLiteral("cfg"), QStringLiteral("json"), QStringLiteral("xml"),
        QStringLiteral("yaml"), QStringLiteral("yml"), QStringLiteral("toml"),
        QStringLiteral("qml"), QStringLiteral("cpp"), QStringLiteral("h"),
        QStringLiteral("hpp"), QStringLiteral("c"), QStringLiteral("py"),
        QStringLiteral("js"), QStringLiteral("ts"), QStringLiteral("css"),
        QStringLiteral("html"), QStringLiteral("sh"), QStringLiteral("desktop"),
        QStringLiteral("csv"), QStringLiteral("sql")
    };
    return formats.contains(suffix.toLower());
}
}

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
    refreshDiskInfo();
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
        return info.isDir();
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
    case IconRole: {
        if (info.isSymLink())
            return QString::fromUtf8("↗");
        if (info.isDir())
            return QString::fromUtf8("▰");
        if (isImageSuffix(info.suffix()))
            return QString::fromUtf8("▧");
        const QString suffix = info.suffix().toLower();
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
        if (isTextSuffix(suffix))
            return QStringLiteral("</>");
        return QString::fromUtf8("▧");
    }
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
QString FileSystemModel::sortMode() const { return m_sortMode; }
QString FileSystemModel::statusMessage() const { return m_statusMessage; }
QString FileSystemModel::errorMessage() const { return m_errorMessage; }
int FileSystemModel::count() const { return m_entries.size(); }
bool FileSystemModel::canGoUp() const
{
    return !isTrash() && QDir(m_currentPath).absolutePath() != QDir(m_currentPath).rootPath();
}
bool FileSystemModel::isTrash() const
{
    return m_currentPath == trashVirtualPath();
}
bool FileSystemModel::clipboardHasItem() const { return !m_clipboardPaths.isEmpty(); }
QString FileSystemModel::clipboardAction() const
{
    return !clipboardHasItem() ? QString() :
           (m_clipboardIsCut ? QStringLiteral("Move") : QStringLiteral("Copy"));
}

QVariantList FileSystemModel::diskDevices() const
{
    return m_diskDevices;
}

void FileSystemModel::refreshDiskInfo()
{
    QProcess process;
    process.start(QStringLiteral("lsblk"), {
        QStringLiteral("--json"), QStringLiteral("--bytes"),
        QStringLiteral("--output"),
        QStringLiteral("NAME,PATH,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINT,MODEL,TRAN,RM,ROTA,UUID")
    });
    if (!process.waitForStarted(2000) || !process.waitForFinished(5000) || process.exitCode() != 0) {
        setError(QStringLiteral("Could not read disk information. Make sure the lsblk utility is installed."));
        return;
    }

    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(process.readAllStandardOutput(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
        setError(QStringLiteral("Disk information returned an invalid response."));
        return;
    }

    QVariantList devices;
    const QJsonArray blockDevices = document.object().value(QStringLiteral("blockdevices")).toArray();
    for (const QJsonValue &deviceValue : blockDevices) {
        const QJsonObject device = deviceValue.toObject();
        QVariantMap disk;
        disk.insert(QStringLiteral("name"), device.value(QStringLiteral("name")).toString());
        disk.insert(QStringLiteral("path"), device.value(QStringLiteral("path")).toString());
        disk.insert(QStringLiteral("sizeBytes"), device.value(QStringLiteral("size")).toVariant());
        disk.insert(QStringLiteral("type"), device.value(QStringLiteral("type")).toString());
        disk.insert(QStringLiteral("filesystem"), device.value(QStringLiteral("fstype")).toString());
        disk.insert(QStringLiteral("label"), device.value(QStringLiteral("label")).toString());
        disk.insert(QStringLiteral("mountpoint"), device.value(QStringLiteral("mountpoint")).toString());
        disk.insert(QStringLiteral("model"), device.value(QStringLiteral("model")).toString().trimmed());
        disk.insert(QStringLiteral("transport"), device.value(QStringLiteral("tran")).toString());
        disk.insert(QStringLiteral("removable"), device.value(QStringLiteral("rm")).toVariant().toBool());
        disk.insert(QStringLiteral("rotational"), device.value(QStringLiteral("rota")).toVariant().toBool());
        disk.insert(QStringLiteral("uuid"), device.value(QStringLiteral("uuid")).toString());

        QVariantList children;
        const QJsonArray childArray = device.value(QStringLiteral("children")).toArray();
        for (const QJsonValue &childValue : childArray) {
            const QJsonObject child = childValue.toObject();
            QVariantMap partition;
            partition.insert(QStringLiteral("name"), child.value(QStringLiteral("name")).toString());
            partition.insert(QStringLiteral("path"), child.value(QStringLiteral("path")).toString());
            partition.insert(QStringLiteral("sizeBytes"), child.value(QStringLiteral("size")).toVariant());
            partition.insert(QStringLiteral("type"), child.value(QStringLiteral("type")).toString());
            partition.insert(QStringLiteral("filesystem"), child.value(QStringLiteral("fstype")).toString());
            partition.insert(QStringLiteral("label"), child.value(QStringLiteral("label")).toString());
            partition.insert(QStringLiteral("mountpoint"), child.value(QStringLiteral("mountpoint")).toString());
            partition.insert(QStringLiteral("uuid"), child.value(QStringLiteral("uuid")).toString());
            children.append(partition);
        }
        disk.insert(QStringLiteral("partitions"), children);
        devices.append(disk);
    }

    m_diskDevices = devices;
    emit diskDevicesChanged();
    setError(QString());
    setStatus(QStringLiteral("Disk information updated."));
}

QVariantList FileSystemModel::desktopItems() const
{
    QVariantList result;
    const QString desktopPath = standardPath(QStringLiteral("Desktop"));
    const QFileInfoList entries = QDir(desktopPath).entryInfoList(
        QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Readable, QDir::Name | QDir::IgnoreCase);
    for (const QFileInfo &entry : entries) {
        if (entry.fileName().startsWith(QStringLiteral(".")))
            continue;
        QVariantMap item;
        item.insert(QStringLiteral("name"), entry.fileName());
        item.insert(QStringLiteral("path"), entry.absoluteFilePath());
        item.insert(QStringLiteral("isDir"), entry.isDir());
        item.insert(QStringLiteral("glyph"), entry.isDir() ? QStringLiteral("▰") : QStringLiteral("▤"));
        item.insert(QStringLiteral("tint"), entry.isDir() ? QStringLiteral("#c18a4d") : QStringLiteral("#398bc5"));
        result.append(item);
    }
    return result;
}

QVariantList FileSystemModel::storageVolumes() const
{
    QVariantList result;
    QSet<QString> seen;
    const QList<QStorageInfo> volumes = QStorageInfo::mountedVolumes();

    for (const QStorageInfo &volume : volumes) {
        if (!volume.isValid() || !volume.isReady() || volume.rootPath().isEmpty())
            continue;
        const QString root = QDir::cleanPath(volume.rootPath());
        const QString device = QString::fromLocal8Bit(volume.device());
        if (seen.contains(root))
            continue;
        if (root != QStringLiteral("/") && !device.startsWith(QStringLiteral("/dev/")))
            continue;
        seen.insert(root);

        const QString volumeName = volume.name().isEmpty()
            ? (root == QStringLiteral("/") ? QStringLiteral("System") : QFileInfo(device).fileName())
            : volume.name();

        QVariantMap item;
        item.insert(QStringLiteral("name"), volumeName.isEmpty() ? root : volumeName);
        item.insert(QStringLiteral("path"), root);
        item.insert(QStringLiteral("device"), device);
        item.insert(QStringLiteral("filesystem"), QString::fromLocal8Bit(volume.fileSystemType()));
        item.insert(QStringLiteral("total"), humanSize(volume.bytesTotal()));
        item.insert(QStringLiteral("free"), humanSize(volume.bytesAvailable()));
        item.insert(QStringLiteral("usedPercent"),
                    volume.bytesTotal() > 0
                        ? qBound(0, static_cast<int>(100.0 * (volume.bytesTotal() - volume.bytesAvailable())
                                                     / volume.bytesTotal()), 100)
                        : 0);
        result.append(item);
    }
    return result;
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

void FileSystemModel::setSortMode(const QString &mode)
{
    const QString normalized = mode.compare(QStringLiteral("Modified"), Qt::CaseInsensitive) == 0
        ? QStringLiteral("Modified")
        : mode.compare(QStringLiteral("Size"), Qt::CaseInsensitive) == 0
            ? QStringLiteral("Size") : QStringLiteral("Name");
    if (m_sortMode == normalized)
        return;
    m_sortMode = normalized;
    emit sortModeChanged();
    reloadEntries();
}

bool FileSystemModel::navigate(const QString &path)
{
    if (path == trashVirtualPath()
        || path.compare(QStringLiteral("Trash"), Qt::CaseInsensitive) == 0) {
        if (m_currentPath != trashVirtualPath()) {
            m_currentPath = trashVirtualPath();
            m_searchQuery.clear();
            emit searchQueryChanged();
            emit currentPathChanged();
        }
        setError(QString());
        reloadEntries();
        return true;
    }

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

bool FileSystemModel::goHome() { return navigate(m_homePath); }

bool FileSystemModel::goUp()
{
    if (isTrash())
        return false;
    const QString parent = QDir(m_currentPath).absoluteFilePath(QStringLiteral(".."));
    if (parent == m_currentPath)
        return false;
    return navigate(parent);
}

void FileSystemModel::refresh()
{
    reloadEntries();
    emit storageVolumesChanged();
}

QString FileSystemModel::standardPath(const QString &place) const
{
    if (place.compare(QStringLiteral("Home"), Qt::CaseInsensitive) == 0)
        return m_homePath;
    if (place.compare(QStringLiteral("Root"), Qt::CaseInsensitive) == 0)
        return QStringLiteral("/");
    if (place.compare(QStringLiteral("Trash"), Qt::CaseInsensitive) == 0)
        return trashVirtualPath();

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
    return openPath(infoAt(row).absoluteFilePath());
}

QString FileSystemModel::pathAt(int row) const
{
    return infoAt(row).absoluteFilePath();
}

bool FileSystemModel::openPath(const QString &path)
{
    const QFileInfo info(path);
    if (!info.exists()) {
        setError(QStringLiteral("The selected item no longer exists."));
        return false;
    }
    if (info.isDir()) {
        if (isTrash()) {
            setError(QStringLiteral("Restore this folder before browsing its contents."));
            return false;
        }
        return navigate(info.absoluteFilePath());
    }

    const bool opened = QDesktopServices::openUrl(QUrl::fromLocalFile(info.absoluteFilePath()));
    if (!opened)
        setError(QStringLiteral("Could not open %1.").arg(info.fileName()));
    else
        setError(QString());
    return opened;
}

QUrl FileSystemModel::localFileUrl(const QString &path) const
{
    return QUrl::fromLocalFile(QFileInfo(path).absoluteFilePath());
}

QVariantMap FileSystemModel::detailsForPath(const QString &path) const
{
    const QFileInfo info(path);
    QVariantMap details;
    if (!info.exists())
        return details;

    details.insert(QStringLiteral("name"), info.fileName());
    details.insert(QStringLiteral("path"), info.absoluteFilePath());
    details.insert(QStringLiteral("type"), info.isDir() ? QStringLiteral("Folder") :
                   (info.isSymLink() ? QStringLiteral("Symbolic link") :
                    (info.suffix().isEmpty() ? QStringLiteral("File") : info.suffix().toUpper() + QStringLiteral(" file"))));
    details.insert(QStringLiteral("size"), info.isDir() ? QStringLiteral("—") : sizeText(info.size()));
    details.insert(QStringLiteral("modified"), info.lastModified().toString(QStringLiteral("yyyy-MM-dd hh:mm:ss")));
    details.insert(QStringLiteral("created"), info.birthTime().isValid()
                   ? info.birthTime().toString(QStringLiteral("yyyy-MM-dd hh:mm:ss")) : QStringLiteral("Unavailable"));
    details.insert(QStringLiteral("readable"), info.isReadable());
    details.insert(QStringLiteral("writable"), info.isWritable());
    details.insert(QStringLiteral("executable"), info.isExecutable());
    details.insert(QStringLiteral("hidden"), info.fileName().startsWith(QLatin1Char('.')));
    return details;
}

QString FileSystemModel::previewKind(const QString &path) const
{
    const QFileInfo info(path);
    if (!info.exists())
        return QStringLiteral("missing");
    if (info.isDir())
        return QStringLiteral("folder");

    const QString suffix = info.suffix().toLower();
    if (isImageSuffix(suffix))
        return QStringLiteral("image");
    if (suffix == QStringLiteral("pdf"))
        return QStringLiteral("pdf");
    if (suffix == QStringLiteral("mp4") || suffix == QStringLiteral("mkv")
        || suffix == QStringLiteral("webm") || suffix == QStringLiteral("mov"))
        return QStringLiteral("video");
    if (suffix == QStringLiteral("mp3") || suffix == QStringLiteral("wav")
        || suffix == QStringLiteral("ogg") || suffix == QStringLiteral("flac"))
        return QStringLiteral("audio");
    if (isTextSuffix(suffix))
        return QStringLiteral("text");
    return QStringLiteral("other");
}

QString FileSystemModel::readTextFile(const QString &path) const
{
    const QFileInfo info(path);
    if (!info.exists() || !info.isFile() || !isTextSuffix(info.suffix()))
        return QStringLiteral("Preview is not available for this file type.");
    constexpr qint64 maxPreviewBytes = 1024 * 1024;
    if (info.size() > maxPreviewBytes)
        return QStringLiteral("This text file is larger than 1 MB. Open it in an editor to view the full contents.");

    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return QStringLiteral("Cannot read this file. Check its permissions.");

    const QByteArray bytes = file.read(maxPreviewBytes + 1);
    if (bytes.contains('\0'))
        return QStringLiteral("This file appears to be binary and cannot be previewed as text.");
    return QString::fromUtf8(bytes);
}

bool FileSystemModel::createFolder(const QString &name)
{
    const QString cleanName = name.trimmed();
    if (!validLeafName(cleanName)) {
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

bool FileSystemModel::createTextFile(const QString &name)
{
    const QString cleanName = name.trimmed();
    if (!validLeafName(cleanName)) {
        setError(QStringLiteral("Enter a valid file name."));
        return false;
    }
    const QString path = QDir(m_currentPath).filePath(cleanName);
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::NewOnly)) {
        setError(QStringLiteral("Could not create file. It may already exist or the folder is read-only."));
        return false;
    }
    file.close();
    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Created file: %1").arg(cleanName));
    return true;
}

bool FileSystemModel::createDesktopFolder(const QString &name)
{
    const QString cleanName = name.trimmed();
    if (!validLeafName(cleanName)) {
        setError(QStringLiteral("Enter a valid folder name."));
        return false;
    }
    const QString desktopPath = standardPath(QStringLiteral("Desktop"));
    if (!QDir().mkpath(desktopPath) || !QDir(desktopPath).mkdir(cleanName)) {
        setError(QStringLiteral("Could not create the folder on Desktop. It may already exist or be read-only."));
        return false;
    }
    setError(QString());
    setStatus(QStringLiteral("Created desktop folder: %1").arg(cleanName));
    emit desktopItemsChanged();
    return true;
}

bool FileSystemModel::createDesktopTextFile(const QString &name)
{
    QString cleanName = name.trimmed();
    if (cleanName.isEmpty())
        cleanName = QStringLiteral("New document.txt");
    if (!validLeafName(cleanName)) {
        setError(QStringLiteral("Enter a valid document name."));
        return false;
    }
    if (QFileInfo(cleanName).suffix().isEmpty())
        cleanName += QStringLiteral(".txt");
    const QString desktopPath = standardPath(QStringLiteral("Desktop"));
    if (!QDir().mkpath(desktopPath)) {
        setError(QStringLiteral("Could not access the Desktop folder."));
        return false;
    }
    QFile file(QDir(desktopPath).filePath(cleanName));
    if (!file.open(QIODevice::WriteOnly | QIODevice::NewOnly)) {
        setError(QStringLiteral("Could not create the document. It may already exist or Desktop is read-only."));
        return false;
    }
    file.close();
    setError(QString());
    setStatus(QStringLiteral("Created desktop document: %1").arg(cleanName));
    emit desktopItemsChanged();
    return true;
}

bool FileSystemModel::renameItem(int row, const QString &newName)
{
    return renamePath(infoAt(row).absoluteFilePath(), newName);
}

bool FileSystemModel::renamePath(const QString &path, const QString &newName)
{
    const QFileInfo source(path);
    const QString cleanName = newName.trimmed();
    if (!source.exists()) {
        setError(QStringLiteral("The selected item no longer exists."));
        return false;
    }
    if (!validLeafName(cleanName)) {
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
    return copyPaths(QVariantList{source.absoluteFilePath()});
}

bool FileSystemModel::cutItem(int row)
{
    const QFileInfo source = infoAt(row);
    return cutPaths(QVariantList{source.absoluteFilePath()});
}

bool FileSystemModel::copyPaths(const QVariantList &paths)
{
    QStringList resolved;
    for (const QVariant &value : paths) {
        const QString path = QFileInfo(value.toString()).absoluteFilePath();
        if (QFileInfo::exists(path) && !resolved.contains(path))
            resolved.append(path);
    }
    if (resolved.isEmpty()) {
        setError(QStringLiteral("Select at least one existing file or folder."));
        return false;
    }
    m_clipboardPaths = resolved;
    m_clipboardIsCut = false;
    emit clipboardChanged();
    setError(QString());
    setStatus(QStringLiteral("Copied %1 item(s). Choose a destination and press Paste.").arg(resolved.size()));
    return true;
}

bool FileSystemModel::cutPaths(const QVariantList &paths)
{
    QStringList resolved;
    for (const QVariant &value : paths) {
        const QString path = QFileInfo(value.toString()).absoluteFilePath();
        if (QFileInfo::exists(path) && !resolved.contains(path))
            resolved.append(path);
    }
    if (resolved.isEmpty()) {
        setError(QStringLiteral("Select at least one existing file or folder."));
        return false;
    }
    m_clipboardPaths = resolved;
    m_clipboardIsCut = true;
    emit clipboardChanged();
    setError(QString());
    setStatus(QStringLiteral("Ready to move %1 item(s). Choose a destination and press Paste.").arg(resolved.size()));
    return true;
}

bool FileSystemModel::paste()
{
    if (m_clipboardPaths.isEmpty()) {
        setError(QStringLiteral("The ST clipboard is empty."));
        return false;
    }

    QStringList remaining;
    int completed = 0;
    const bool wasCut = m_clipboardIsCut;

    for (const QString &sourcePath : std::as_const(m_clipboardPaths)) {
        const QFileInfo sourceInfo(sourcePath);
        if (!sourceInfo.exists()) {
            remaining.append(sourcePath);
            continue;
        }

        if (QDir::cleanPath(sourceInfo.absolutePath()) == QDir::cleanPath(m_currentPath)) {
            if (wasCut) {
                remaining.append(sourcePath);
                continue;
            }
        }

        const QString sourceAbsolute = sourceInfo.absoluteFilePath();
        const QString sourcePrefix = sourceAbsolute.endsWith(QLatin1Char('/'))
            ? sourceAbsolute : sourceAbsolute + QLatin1Char('/');
        if (sourceInfo.isDir() && !sourceInfo.isSymLink()
            && (m_currentPath == sourceAbsolute || m_currentPath.startsWith(sourcePrefix))) {
            remaining.append(sourcePath);
            continue;
        }

        const QString destination = uniqueDestination(sourcePath);
        bool success = false;

        if (wasCut) {
            success = QDir().rename(sourcePath, destination);
            if (!success) {
                success = copyPathRecursively(sourcePath, destination);
                if (success && !removePath(sourcePath)) {
                    removePath(destination);
                    success = false;
                }
            }
        } else {
            success = copyPathRecursively(sourcePath, destination);
            if (!success)
                removePath(destination);
        }

        if (success)
            ++completed;
        else
            remaining.append(sourcePath);
    }

    if (wasCut) {
        m_clipboardPaths = remaining;
        if (m_clipboardPaths.isEmpty())
            m_clipboardIsCut = false;
        emit clipboardChanged();
    }

    if (completed == 0) {
        setError(QStringLiteral("Paste could not complete. Check permissions, free space and destination."));
        return false;
    }

    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("%1 %2 of %3 item(s).")
                  .arg(wasCut ? QStringLiteral("Moved") : QStringLiteral("Copied"))
                  .arg(completed)
                  .arg(completed + remaining.size()));
    return true;
}

bool FileSystemModel::moveToTrash(int row)
{
    const QFileInfo info = infoAt(row);
    return movePathsToTrash(QVariantList{info.absoluteFilePath()});
}

bool FileSystemModel::movePathsToTrash(const QVariantList &paths)
{
    if (isTrash()) {
        setError(QStringLiteral("Items already in Trash cannot be moved there again."));
        return false;
    }

    const QStorageInfo homeStorage(m_homePath);
    const QString homeVolumeRoot = QDir::cleanPath(homeStorage.rootPath());
    const QString volumeTrashName = QStringLiteral(".Trash-%1").arg(static_cast<qulonglong>(::getuid()));
    const QFileDevice::Permissions privatePermissions =
        QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner;

    int moved = 0;
    int failed = 0;

    for (const QVariant &value : paths) {
        const QFileInfo info(value.toString());
        if (!info.exists() || isProtectedPath(info.absoluteFilePath())) {
            ++failed;
            continue;
        }

        const QString sourcePath = info.absoluteFilePath();
        QString filesDirectory = trashFilesPath();
        QString infoDirectory = trashInfoPath();

        const QStorageInfo sourceStorage(info.absolutePath());
        if (!sourceStorage.isValid() || !sourceStorage.isReady()) {
            ++failed;
            continue;
        }

        const QString sourceVolumeRoot = QDir::cleanPath(sourceStorage.rootPath());
        if (!homeVolumeRoot.isEmpty() && sourceVolumeRoot != homeVolumeRoot) {
            const QString volumeTrashRoot = QDir(sourceVolumeRoot).filePath(volumeTrashName);
            filesDirectory = QDir(volumeTrashRoot).filePath(QStringLiteral("files"));
            infoDirectory = QDir(volumeTrashRoot).filePath(QStringLiteral("info"));

            if (!QDir().mkpath(filesDirectory) || !QDir().mkpath(infoDirectory)) {
                ++failed;
                continue;
            }

            QFile::setPermissions(volumeTrashRoot, privatePermissions);
            QFile::setPermissions(filesDirectory, privatePermissions);
            QFile::setPermissions(infoDirectory, privatePermissions);
        }

        const QString destination = uniqueDestination(sourcePath, filesDirectory);
        const QString metadataPath = QDir(infoDirectory)
            .filePath(QFileInfo(destination).fileName() + QStringLiteral(".trashinfo"));

        QFile metadata(metadataPath);
        if (!metadata.open(QIODevice::WriteOnly | QIODevice::NewOnly | QIODevice::Text)) {
            ++failed;
            continue;
        }

        QTextStream metadataStream(&metadata);
        metadataStream << "[Trash Info]\n";
        metadataStream << "Path=" << QString::fromLatin1(
            QUrl::toPercentEncoding(sourcePath, QByteArray("/"))) << "\n";
        metadataStream << "DeletionDate="
                       << QDateTime::currentDateTime().toString(Qt::ISODate) << "\n";
        metadataStream.flush();
        const bool metadataReady = metadata.error() == QFileDevice::NoError;
        metadata.close();
        if (!metadataReady) {
            QFile::remove(metadataPath);
            ++failed;
            continue;
        }

        // The per-volume Trash directory is on the source filesystem.
        if (!QDir().rename(sourcePath, destination)) {
            QFile::remove(metadataPath);
            ++failed;
            continue;
        }
        ++moved;
    }

    if (moved == 0) {
        setError(QStringLiteral("No selected item could be moved to Trash. Check volume permissions."));
        return false;
    }

    setError(QString());
    reloadEntries();
    setStatus(failed > 0
        ? QStringLiteral("Moved %1 item(s) to Trash; %2 could not be moved.").arg(moved).arg(failed)
        : QStringLiteral("Moved %1 item(s) to Trash.").arg(moved));
    emit storageVolumesChanged();
    return true;
}

bool FileSystemModel::restoreItem(int row)
{
    const QFileInfo item = infoAt(row);
    return restorePaths(QVariantList{item.absoluteFilePath()});
}

bool FileSystemModel::restorePaths(const QVariantList &paths)
{
    if (!isTrash()) {
        setError(QStringLiteral("Restore is available only inside Trash."));
        return false;
    }

    int restoredCount = 0;
    for (const QVariant &value : paths) {
        const QFileInfo item(value.toString());
        if (!item.exists())
            continue;

        const QString metadataPath = QDir(trashInfoPathForItem(item.absoluteFilePath()))
            .filePath(item.fileName() + QStringLiteral(".trashinfo"));
        QFile metadata(metadataPath);
        if (!metadata.open(QIODevice::ReadOnly | QIODevice::Text))
            continue;

        QString originalPath;
        while (!metadata.atEnd()) {
            const QString line = QString::fromUtf8(metadata.readLine()).trimmed();
            if (line.startsWith(QStringLiteral("Path="))) {
                originalPath = QUrl::fromPercentEncoding(line.mid(5).toUtf8());
                break;
            }
        }
        metadata.close();

        if (originalPath.isEmpty() || !QFileInfo(originalPath).isAbsolute())
            continue;

        const QFileInfo originalInfo(originalPath);
        if (!QDir(originalInfo.absolutePath()).exists())
            continue;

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

        if (!restored)
            continue;

        QFile::remove(metadataPath);
        ++restoredCount;
    }

    if (restoredCount == 0) {
        setError(QStringLiteral("No selected item could be restored."));
        return false;
    }

    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Restored %1 item(s).").arg(restoredCount));
    return true;
}

bool FileSystemModel::deletePermanently(int row)
{
    const QFileInfo item = infoAt(row);
    return deletePathsPermanently(QVariantList{item.absoluteFilePath()});
}

bool FileSystemModel::deletePathsPermanently(const QVariantList &paths)
{
    if (!isTrash()) {
        setError(QStringLiteral("Permanent deletion is available only inside Trash."));
        return false;
    }

    int deleted = 0;
    for (const QVariant &value : paths) {
        const QFileInfo item(value.toString());
        if (!item.exists())
            continue;

        const QString metadataPath = QDir(trashInfoPathForItem(item.absoluteFilePath()))
        .filePath(item.fileName() + QStringLiteral(".trashinfo"));
        if (!removePath(item.absoluteFilePath()))
            continue;
        QFile::remove(metadataPath);
        ++deleted;
    }

    if (deleted == 0) {
        setError(QStringLiteral("No selected item could be permanently deleted."));
        return false;
    }

    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Permanently deleted %1 item(s).").arg(deleted));
    return true;
}

bool FileSystemModel::emptyTrash()
{
    if (!isTrash()) {
        setError(QStringLiteral("Empty Trash is available only inside Trash."));
        return false;
    }

    int deleted = 0;
    for (const QString &filesDirectory : trashFilesDirectories()) {
        const QFileInfoList items = QDir(filesDirectory).entryInfoList(
            QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Hidden | QDir::System);
        for (const QFileInfo &item : items) {
            if (!removePath(item.absoluteFilePath()))
                continue;
            const QString metadataPath = QDir(trashInfoPathForItem(item.absoluteFilePath()))
                .filePath(item.fileName() + QStringLiteral(".trashinfo"));
            QFile::remove(metadataPath);
            ++deleted;
        }
    }

    setError(QString());
    reloadEntries();
    setStatus(QStringLiteral("Trash emptied: %1 item(s) removed.").arg(deleted));
    return true;
}

void FileSystemModel::clearClipboard()
{
    if (m_clipboardPaths.isEmpty())
        return;
    m_clipboardPaths.clear();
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
    return humanSize(bytes);
}

QString FileSystemModel::uniqueDestination(const QString &sourcePath,
                                                const QString &destinationDirectory) const
{
    const QFileInfo source(sourcePath);
    const QString targetDirectory = destinationDirectory.isEmpty()
        ? m_currentPath : destinationDirectory;
    const QString base = source.completeBaseName().isEmpty()
        ? source.fileName() : source.completeBaseName();
    const QString suffix = source.suffix();
    QString candidateName = source.fileName() + QStringLiteral(" copy");
    if (!source.isDir() && !suffix.isEmpty())
        candidateName = base + QStringLiteral(" copy.") + suffix;

    QString candidate = QDir(targetDirectory).filePath(candidateName);
    int copyNumber = 2;
    while (QFileInfo::exists(candidate)) {
        QString numbered = base + QStringLiteral(" copy %1").arg(copyNumber++);
        if (!source.isDir() && !suffix.isEmpty())
            numbered += QLatin1Char('.') + suffix;
        candidate = QDir(targetDirectory).filePath(numbered);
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

bool FileSystemModel::isProtectedPath(const QString &path) const
{
    const QString cleanPath = QDir::cleanPath(QFileInfo(path).absoluteFilePath());
    static const QStringList protectedRoots = {
        QStringLiteral("/"),
        QStringLiteral("/boot"),
        QStringLiteral("/dev"),
        QStringLiteral("/etc"),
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

    for (const QString &root : protectedRoots) {
        if (cleanPath == root || cleanPath.startsWith(root + QLatin1Char('/')))
            return true;
    }

    // Never move a mounted volume's root directory into Trash.
    for (const QStorageInfo &volume : QStorageInfo::mountedVolumes()) {
        if (volume.isValid() && volume.isReady()
            && cleanPath == QDir::cleanPath(volume.rootPath()))
            return true;
    }

    return cleanPath == QStringLiteral("/home");
}

QFileInfo FileSystemModel::infoAt(int row) const
{
    if (row < 0 || row >= m_entries.size())
        return {};
    return m_entries.at(row);
}

QFileInfoList FileSystemModel::fileInfoList(const QString &path) const
{
    QDir::Filters filters = QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Readable;
    if (m_showHidden)
        filters |= QDir::Hidden | QDir::System;

    QFileInfoList entries;
    if (path == trashVirtualPath()) {
        for (const QString &directoryPath : trashFilesDirectories()) {
            const QFileInfoList volumeEntries = QDir(directoryPath).entryInfoList(filters, QDir::NoSort);
            for (const QFileInfo &entry : volumeEntries)
                entries.append(entry);
        }
    } else {
        entries = QDir(path).entryInfoList(filters, QDir::NoSort);
    }

    std::stable_sort(entries.begin(), entries.end(), [this](const QFileInfo &left, const QFileInfo &right) {
        if (left.isDir() != right.isDir())
            return left.isDir();

        if (m_sortMode == QStringLiteral("Modified")) {
            if (left.lastModified() != right.lastModified())
                return left.lastModified() > right.lastModified();
        } else if (m_sortMode == QStringLiteral("Size")) {
            if (left.size() != right.size())
                return left.size() > right.size();
        }

        return QString::localeAwareCompare(left.fileName(), right.fileName()) < 0;
    });
    return entries;
}

void FileSystemModel::reloadEntries()
{
    if (!isTrash()) {
        QDir directory(m_currentPath);
        if (!directory.exists() || !directory.isReadable()) {
            beginResetModel();
            m_entries.clear();
            endResetModel();
            emit countChanged();
            setError(QStringLiteral("Cannot read this folder."));
            return;
        }
    }

    setError(QString());
    QFileInfoList allEntries = fileInfoList(m_currentPath);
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


QString FileSystemModel::trashVirtualPath() const
{
    return QStringLiteral("st-trash:///");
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

QString FileSystemModel::trashInfoPathForItem(const QString &itemPath) const
{
    const QString filesDirectory = QFileInfo(itemPath).absolutePath();
    return QDir::cleanPath(QDir(filesDirectory).filePath(QStringLiteral("../info")));
}

QStringList FileSystemModel::trashFilesDirectories() const
{
    QStringList result;
    result.append(trashFilesPath());

    const QStorageInfo homeStorage(m_homePath);
    const QString homeRoot = QDir::cleanPath(homeStorage.rootPath());
    const QString volumeTrashName = QStringLiteral(".Trash-%1").arg(static_cast<qulonglong>(::getuid()));

    for (const QStorageInfo &volume : QStorageInfo::mountedVolumes()) {
        if (!volume.isValid() || !volume.isReady())
            continue;

        const QString root = QDir::cleanPath(volume.rootPath());
        if (root.isEmpty() || root == homeRoot)
            continue;

        const QString filesPath = QDir(QDir(root).filePath(volumeTrashName))
            .filePath(QStringLiteral("files"));
        if (QFileInfo(filesPath).isDir() && !result.contains(filesPath))
            result.append(filesPath);
    }

    return result;
}
