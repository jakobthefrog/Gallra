import SwiftUI
import GallraCore

/// Scrollable thumbnail grid. Single click selects; double click opens the viewer.
struct GridView: View {
    let tab: FolderTab
    private let gap: Double = 3
    @State private var pinchBase: Double?
    @AppStorage("showCardDetails") private var showCardDetails = false

    var body: some View {
        GeometryReader { geo in
            let cols = max(1, Int((geo.size.width - gap) / (tab.cellSize + gap)))
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 8) {
                        if tab.groupingActive { NewGroupZone(tab: tab) }
                        LazyVGrid(columns: Array(repeating: GridItem(.fixed(tab.cellSize), spacing: gap), count: cols),
                                  spacing: gap) {
                            if tab.sections.isEmpty {
                                ForEach(cells(0..<tab.photos.count), id: \.id) { cell($0.index, in: nil) }
                            } else {
                                ForEach(tab.sections) { section in
                                    Section {
                                        ForEach(cells(section.range), id: \.id) { cell($0.index, in: section) }
                                    } header: {
                                        SceneHeader(section: section, openFolder: section.folderPath.map { path in { tab.openFolderInNewTab(path) } }, toggle: { tab.toggleCollapsed(section.id) },
                                                    drop: { items in section.sceneID.map { tab.drop(items, into: $0) } ?? false })
                                    }
                                }
                            }
                        }
                        .padding(gap)
                        .frame(maxWidth: .infinity)
                    }
                    .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .top)
                    // Clicks on empty space deselect. This is an AppKit view behind the cells on purpose:
                    // a SwiftUI tap gesture also fires on cell clicks and wipes the selection before
                    // Shift-click can use it.
                    .background { FileDragOverlay(urls: { [] }) { _, _ in tab.deselect() } }
                }
                .contextMenu { FinderMenu(folder: tab.folderPath) }
                // The grid is rebuilt when you come back from the large view or compare, so scroll
                // to the current photo again. The Task waits until the grid has been laid out.
                .onAppear {
                    guard tab.selection > 0, tab.photos.indices.contains(tab.selection) else { return }
                    let id = tab.photos[tab.selection].id
                    Task { proxy.scrollTo(id, anchor: .center) }
                }
                .onChange(of: tab.selection) { _, new in
                    if tab.photos.indices.contains(new) { proxy.scrollTo(tab.photos[new].id) }
                }
            }
            .onChange(of: cols, initial: true) { _, new in tab.columns = new }
            .gesture(MagnifyGesture()
                .onChanged { value in
                    let base = pinchBase ?? tab.cellSize
                    pinchBase = base
                    tab.cellSize = min(400, max(80, base * value.magnification))
                }
                .onEnded { _ in pinchBase = nil })
        }
        .background(Theme.canvas)
    }
}

extension GridView {
    /// Cells for a range of photos, identified by photo (not by position), so that after a reject
    /// SwiftUI drops exactly that cell and keeps updating the others.
    fileprivate func cells(_ range: Range<Int>) -> [(index: Int, id: PhotoID)] {
        range.clamped(to: 0..<tab.photos.count).map { (index: $0, id: tab.photos[$0].id) }
    }

    @ViewBuilder fileprivate func cell(_ index: Int, in section: FolderTab.SceneSection?) -> some View {
        if tab.photos.indices.contains(index) {
            let photo = tab.photos[index]
            VStack(spacing: 3) {
                ThumbnailView(photo: photo, size: tab.cellSize, isSelected: tab.isSelected(index))
                if showCardDetails { CardCaption(photo: photo, width: tab.cellSize) }
            }
                .id(photo.id)
                // One tap handler, not a separate double-tap one: SwiftUI would hold back the single
                // click until the double-click window passed. The click count tells us which it is.
                .overlay {
                    FileDragOverlay(urls: { tab.dragURLs(for: photo) }) { clicks, flags in
                        if clicks >= 2 { tab.select(index); tab.openViewer() }
                        else if flags.contains(.shift) { tab.selectRange(to: index) }
                        else if flags.contains(.command) { tab.toggleMark(index) }
                        else { tab.select(index) }
                    }
                }
                .contextMenu { FinderMenu(photo: photo.id.path, folder: tab.folderPath) }
                .dropDestination(for: String.self) { items, _ in
                    guard let section else { return false }
                    return tab.drop(items, into: section.id)
                }
        }
    }
}

/// Thin header above a scene or a folder: "Scene · 5 photos · 14:32", best rating, collapse arrow.
private struct SceneHeader: View {
    let section: FolderTab.SceneSection
    let openFolder: (() -> Void)?
    let toggle: () -> Void
    let drop: ([String]) -> Bool
    @State private var targeted = false

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: section.collapsed ? "chevron.right" : "chevron.down").font(.system(size: 9))
            if section.isFolder { Image(systemName: "folder").font(.system(size: 10)) }
            Text(section.title).fontWeight(section.isFolder ? .medium : .regular)
            if section.best > 0 { Text(String(repeating: "★", count: section.best)).foregroundStyle(Theme.star) }
            Spacer()
        }
        .font(.system(size: 11).monospacedDigit()).foregroundStyle(Theme.textSecondary)
        .padding(.horizontal, 4).frame(height: 18).frame(maxWidth: .infinity)
        .background(targeted ? Theme.accent.opacity(0.35) : Theme.canvas)
        .contentShape(Rectangle())
        .onTapGesture(perform: toggle)
        .contextMenu {
            if let openFolder { Button("Open folder in new tab", action: openFolder) }
            FinderMenu(folder: section.folderPath)
        }
        .dropDestination(for: String.self) { items, _ in drop(items) } isTargeted: { targeted = $0 }
    }
}

/// Drop target at the top of the grouped grid: drag photos here to start a group of your own.
private struct NewGroupZone: View {
    let tab: FolderTab
    @State private var targeted = false

    var body: some View {
        Text("Drop photos here to start a new group")
            .font(.system(size: 11)).foregroundStyle(Theme.textSecondary)
            .frame(maxWidth: .infinity).frame(height: 26)
            .overlay { RoundedRectangle(cornerRadius: 4).strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4]))
                .foregroundStyle(targeted ? Theme.accent : Theme.line) }
            .background(targeted ? Theme.accent.opacity(0.2) : .clear)
            .padding(.horizontal, 4).padding(.top, 4)
            .dropDestination(for: String.self) { items, _ in tab.drop(items, into: nil) } isTargeted: { targeted = $0 }
    }
}
