import QtQuick
import Qt.labs.folderlistmodel

// QML stand-in for Caelestia's C++ FileSystemModel: the entries of one folder, folders
// first, as plain objects with FileSystemEntry's fields.
Item {
  id: root

  property string path
  property bool recursive: false
  property bool watchChanges: true
  property bool showHidden: false
  property bool sortReverse: false
  property list<string> nameFilters
  readonly property var imageSuffixes: ["jpg", "jpeg", "png", "webp", "tif", "tiff", "svg", "gif", "bmp"]
  property var entries: []

  function rebuild() {
    const out = []
    for (let i = 0; i < folder.count; i++) {
      const filePath = folder.get(i, "filePath")
      const suffix = String(folder.get(i, "fileSuffix")).toLowerCase()
      out.push({
        path: filePath,
        relativePath: filePath.startsWith(root.path + "/") ? filePath.slice(root.path.length + 1) : filePath,
        name: folder.get(i, "fileName"),
        baseName: folder.get(i, "fileBaseName"),
        parentDir: root.path,
        suffix: suffix,
        size: folder.get(i, "fileSize"),
        isDir: folder.get(i, "fileIsDir"),
        isImage: !folder.get(i, "fileIsDir") && imageSuffixes.indexOf(suffix) >= 0,
        mimeType: ""
      })
    }
    entries = out
  }

  FolderListModel {
    id: folder

    folder: root.path === "" ? "" : "file://" + root.path
    showHidden: root.showHidden
    showDirsFirst: true
    sortReversed: root.sortReverse
    nameFilters: root.nameFilters
    onStatusChanged: if (status === FolderListModel.Ready) root.rebuild()
    onCountChanged: if (status === FolderListModel.Ready) root.rebuild()
  }
}
