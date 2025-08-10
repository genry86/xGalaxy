# xGalaxy

A macOS application for organizing information into **Chains**, **Tags**, and **Notes**, built with **SwiftUI**, **Combine**, and **SwiftData**.  
The app uses an **offline-first** approach and a **modular MVVM** architecture for maximum code reuse and scalability.

<p align="center">
  <img src="images/1.png" alt="Empty state" width="800"/>
  <br/>
  <em>Empty application screen</em>
</p>

---

## ✨ Features

- **Three-pane layout** via `NavigationSplitView`:
  - **Sidebar** — Tags management and filtering
  - **Content** — Chains overview
  - **Detail** — Notes within a selected chain
- **Offline storage** with SwiftData and Codable
- **Many-to-many** relationship between Tags and Chains
- **Six note types**: Text, Code, Image, Audio, Video, URL (with offline caching for URLs)
- **Favorites** for Tags, Chains, and Notes
- **Search and filter** in every pane
- **Sorting** by creation and update dates
- **Hover-based controls** to insert notes above or below
- **Modular architecture** with reusable components and utilities

<p align="center">
  <img src="images/2.png" alt="Populated data" width="800"/>
  <br/>
  <em>Tags, chains, and notes populated</em>
</p>

---

## 🧭 User Interface

### Sidebar — Tags
- Create, delete, assign colors
- Search by partial name
- Show count of related chains
- Mark as favorite and filter favorites
- Sorted by update date (priority) and creation date
- Fixed narrow width

### Content — Chains
- Display name, description, dates, optional icon
- Create, delete, mark as favorite
- Search and filter
- Fixed narrow width

### Detail — Notes
- Show all notes of the selected chain
- Dedicated views for each note type
- Search notes, mark favorites
- Add notes via **Note Type Picker** (hover-based insert above/below)
- Each note has edit/delete controls
- Resizable area for user convenience

<p align="center">
  <img src="images/3.png" alt="Adding note" width="800"/>
  <br/>
  <em>Adding a note using the Note Type Picker</em>
</p>

---

## 🧱 Architecture

- **MVVM + Combine** — reactive UI updates with thin `View` layers
- **Manager classes** encapsulate business logic
- **SwiftData models** for persistence:
  - `Tag`: name, color, favorite flag, timestamps
  - `Chain`: name, description, icon, favorite flag, timestamps
  - `Note`: type, content, favorite flag, timestamps
- **Feature-based folder structure**: each feature contains `View`, `ViewModel`, and child views in one folder
- **Reusable components** (SearchBar, FavoriteButton, EmptyStateView, etc.)
- **Utilities and extensions** for colors, files, and strings

---

## 📁 Project Structure

```
xGalaxy/
    images/
        1.png
        2.png
        3.png
    xGalaxy.xcodeproj/
    xGalaxy/
        xGalaxyApp.swift
        Scenes/
            Settings/
            Tags/
            Notes/
        Models/
        Managers/
        Components/
        Utilities/
        Extensions/
```

---

## 🚀 Getting Started

### Requirements
- macOS 14+
- Xcode 15+

### Installation
```bash
git clone https://github.com/genry86/xGalaxy.git
cd xGalaxy
open xGalaxy.xcodeproj
```

### Run
- Select a macOS target in Xcode
- Press **Run** (⌘R)

---

## 💡 Future Improvements
- Syntax highlighting for code notes
- Drag-and-drop reordering
- Rich media previews
- iCloud sync
- Import/export functionality

---

## 📜 License
This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
