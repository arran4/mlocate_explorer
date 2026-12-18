# <div align="center">mlocate Explorer</div>

<div align="center">
  <strong>A cross-platform graphical user interface (GUI) designed to parse and explore `mlocate.db` files.</strong>
</div>
<br/>

<div align="center">
  <img src="assets/demo.gif" alt="mlocate Explorer Demo" />
</div>

<br/>

## 🚀 Overview

**mlocate Explorer** is a high-performance Flutter application built for system administrators, developers, and power users who need to analyze and search through `mlocate` databases efficiently.

The `mlocate.db` file is typically used by the `locate` command-line utility on Unix-like systems to quickly find files. This application reads the raw binary format directly, allowing you to visually browse the filesystem snapshot, perform instant global searches, and analyze directory compositions—all without needing command-line tools.

## ✨ Features

*   **⚡ Native Binary Parsing:** The core `MlocateDBParser` interprets the `mlocate.db` binary format directly, verifying magic numbers and decoding raw filesystem bytes (including full support for malformed UTF-8/legacy encodings).
*   **🗂️ Intuitive File Browser:** Navigate the parsed database as a hierarchical tree. View detailed file and folder counts (both shallow and deep) for any directory instantly.
*   **🔍 High-Speed Locate Mode:** Perform global searches across the entire database. The app uses an optimized, non-blocking queue-based DFS to ensure the UI remains buttery smooth even with massive databases.
*   **📱 Cross-Platform & Responsive:** Built with Flutter, it works seamlessly as a Desktop application (Linux/macOS/Windows) and scales perfectly to mobile viewports.
*   **🐞 Detailed Error Diagnostics:** Built-in error reporting with hex dumps to help diagnose corrupted or incompatible database files.
*   **🔀 Advanced Sorting & Filtering:** Group directories first, sort by name or modification time, or instantly filter the current view using the fast local search.
*   **📤 Export Capabilities:** Export directory listings or full directory trees directly to text files for external analysis.

## 📸 Screenshots

<div align="center">
  <div style="display: flex; flex-wrap: wrap; justify-content: center; gap: 20px;">
    <div>
      <h4>Exploring Directories</h4>
      <img src="assets/bin_dir.png" width="400" alt="Directory View" />
    </div>
    <div>
      <h4>Filtering Files</h4>
      <img src="assets/filter.png" width="400" alt="Filtering Files" />
    </div>
  </div>
</div>

### Locate search results

![Desktop locate search with matching demo report file and directory paths](assets/locate-results-report.png)

### Mobile Experience
The application is fully responsive and supports mobile viewports perfectly.

<div align="center">
  <div style="display: flex; flex-direction: row; justify-content: center; gap: 15px;">
    <img src="assets/android_home.png" width="220" alt="Mobile Home" style="border-radius: 10px;" />
    <img src="assets/android_dir.png" width="220" alt="Mobile Directory" style="border-radius: 10px;" />
    <img src="assets/mobile-locate-results.png" width="220" alt="Mobile locate search with matching demo report paths" style="border-radius: 10px;" />
  </div>
</div>

---

## 📥 Installation

### Flatpak (Linux)

Install [Flatpak](https://flatpak.org/setup/) 1.17.1 or newer for signed OCI remote support. Add Flathub for runtime dependencies and the [signed Arran Flatpak repository](https://arran4.github.io/flatpak-repo/):

```sh
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remote-add --user --if-not-exists arran4-flatpak https://arran4.github.io/flatpak-repo/arran4-flatpak.flatpakrepo
flatpak install --user arran4-flatpak com.arran4.mlocate_explorer.mlocate_explorer//stable
flatpak run --user --branch=stable com.arran4.mlocate_explorer.mlocate_explorer
```

Available for x86_64 Linux. Update with `flatpak update --user`. Use the application's file picker to select an accessible mlocate database.

### Scoop (Windows x64)

With [Scoop](https://scoop.sh/) and Git installed, add the [Arran bucket](https://github.com/arran4/scoop-bucket) once, then install:

```powershell
scoop bucket add arran4 https://github.com/arran4/scoop-bucket
scoop install arran4/mlocate-explorer
```

Update using `scoop update mlocate-explorer`.

### Chocolatey (Windows x64)

The [Chocolatey recipe collection](https://github.com/arran4/chocolatey-packages) is not an online package feed. Install [Chocolatey](https://docs.chocolatey.org/en-us/choco/setup/) and Git, then run the following in an elevated PowerShell terminal after reviewing the package recipe:

```powershell
git clone https://github.com/arran4/chocolatey-packages.git
cd chocolatey-packages/packages/mlocate-explorer
choco pack
choco install mlocate-explorer --source . --yes
```

To update, pull the latest recipe from the collection, run `choco pack` again and use `choco upgrade mlocate-explorer --source . --yes`.

### Direct downloads

Pre-compiled binaries will be automatically uploaded to **GitHub Releases** for each platform.

1. Navigate to the [Releases page](../../releases).
2. Download the appropriate bundle for your operating system.
3. Extract and run the executable.

*(To build from source, ensure you have Flutter installed and run `flutter run` or `flutter build <platform>` from the repository root).*

## 🛠️ Architecture Notes

*   **Asynchronous Parsing:** Uses Dart Isolates to offload the heavy lifting of reading and interpreting the binary database, preventing any UI stutter.
*   **Smart Rendering:** Utilizes Flutter's standard `ListView.builder` for highly efficient, lazy-rendered dynamic lists.
*   **State Management:** Decouples navigation state (`_navigationStack`) from view state, paired with robust scroll memory to retain your exact position when navigating back and forth through deep directory trees.
