import ShengXiaCore
import SwiftUI

struct PluginSearchView: View {
    @EnvironmentObject private var plugins: PluginCenter
    @EnvironmentObject private var shell: ShellState
    @State private var query = ""
    @State private var selected = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if enabled.isEmpty {
                        emptyPlugins
                    } else {
                        searchCard
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .refreshable {
                let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { return }
                await plugins.search(query: text)
            }
            .background(SXBackground())
            .scrollDismissesKeyboard(.interactively)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { SettingsButton() }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") { focused = false }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("搜索")
                .font(.system(size: 40, weight: .semibold, design: .serif))
                .foregroundStyle(SX.ink)
            Text("在已打开的音乐插件里找歌。点一行就播放，右边可以保存。")
                .font(.subheadline)
                .foregroundStyle(SX.ink.opacity(0.68))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var emptyPlugins: some View {
        card {
            Text("还没有打开的插件")
                .font(.headline)
                .foregroundStyle(SX.ink)
            Text("到设置里安装插件，打开开关，再回到这里搜。")
                .font(.footnote)
                .foregroundStyle(SX.ink.opacity(0.72))
            Button("打开设置") { shell.showSettings = true }
                .sxGlassButton()
        }
    }

    private var searchCard: some View {
        card {
            HStack(spacing: 8) {
                TextField("歌名、歌手或电台", text: $query)
                    .focused($focused)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit { runSearch() }
                if !query.isEmpty {
                    Button { query = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(SX.ink.opacity(0.4))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("清除")
                }
            }
            .padding(12)
            .background(SX.paper, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            if !plugins.history.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(plugins.history, id: \.self) { item in
                            Button(item) {
                                query = item
                                runSearch()
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .foregroundStyle(SX.ink)
                            .background(SX.paper, in: Capsule())
                            .overlay(Capsule().strokeBorder(SX.ink.opacity(0.18), lineWidth: 1))
                        }
                    }
                }
            }
            Button(plugins.busy == "正在搜…" ? "正在搜…" : "搜索") { runSearch() }
                .sxGlassButton()
                .disabled(plugins.busy != nil || query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if let notice = plugins.searchNotice {
                Text(PluginMessages.userFacing(notice, plugin: ""))
                    .font(.footnote)
                    .foregroundStyle(SX.ink.opacity(0.75))
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    allTab
                    ForEach(enabled) { record in
                        pluginTab(record)
                    }
                }
            }
            results
        }
    }

    private var allTab: some View {
        let on = showingAll
        return Button { selected = "" } label: {
            Text("全部")
                .font(.footnote.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(on ? SX.ink : Color.white, in: Capsule())
                .foregroundStyle(on ? Color.white : SX.ink)
                .overlay(Capsule().strokeBorder(SX.ink.opacity(on ? 0 : 0.2), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("全部插件")
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func pluginTab(_ record: PluginRecord) -> some View {
        let on = !showingAll && currentID == record.id
        let loading = plugins.pages[record.id]?.loading == true
        return Button { selected = record.id } label: {
            HStack(spacing: 6) {
                if loading {
                    ProgressView()
                        .controlSize(.small)
                        .tint(on ? Color.white : SX.ink)
                }
                Text(record.name)
            }
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(on ? SX.ink : Color.white, in: Capsule())
            .foregroundStyle(on ? Color.white : SX.ink)
            .overlay(Capsule().strokeBorder(SX.ink.opacity(on ? 0 : 0.2), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(record.name)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    @ViewBuilder
    private var results: some View {
        let shown = showingAll ? enabled : enabled.filter { $0.id == currentID }
        if shown.isEmpty {
            Text("输入歌名，搜已打开的插件。")
                .font(.footnote)
                .foregroundStyle(SX.ink.opacity(0.7))
        } else if plugins.pages.isEmpty {
            Text("输入歌名，搜已打开的插件。键盘上的搜索也会开始。")
                .font(.footnote)
                .foregroundStyle(SX.ink.opacity(0.7))
        } else {
            ForEach(shown) { record in
                pluginBlock(record)
            }
        }
    }

    @ViewBuilder
    private func pluginBlock(_ record: PluginRecord) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if showingAll {
                Text(record.name)
                    .font(.headline)
                    .foregroundStyle(SX.ink)
            }
            if let page = plugins.pages[record.id] {
                if page.loading {
                    HStack(spacing: 8) {
                        ProgressView().tint(SX.ink)
                        Text("正在搜「\(record.name)」…")
                            .font(.footnote)
                            .foregroundStyle(SX.ink.opacity(0.7))
                    }
                } else if page.tracks.isEmpty && page.playlists.isEmpty {
                    Text(PluginMessages.userFacing(page.message ?? "没有结果。", plugin: record.name))
                        .font(.footnote)
                        .foregroundStyle(SX.ink.opacity(0.7))
                    Button("再试一次") {
                        let text = query
                        Task { await plugins.reload(record, query: text) }
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(SX.ink)
                } else {
                    if let message = page.message, !page.tracks.isEmpty {
                        Text(PluginMessages.userFacing(message, plugin: record.name))
                            .font(.caption)
                            .foregroundStyle(SX.ink.opacity(0.65))
                    }
                    ForEach(page.tracks) { song in
                        songRow(song, record: record)
                    }
                    ForEach(page.playlists) { playlist in
                        Button("导入歌单 \(playlist.name)") {
                            Task { await plugins.importPlaylist(id: playlist.id, on: record, fromSearch: true) }
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(SX.ink)
                    }
                    if page.more || page.loadingMore {
                        Button(page.loadingMore ? "正在加载…" : "再看看") {
                            Task { await plugins.loadMore(record) }
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(SX.ink)
                        .disabled(page.loadingMore)
                    }
                }
            }
        }
        .padding(.top, 4)
    }

    private func songRow(_ song: PluginSong, record: PluginRecord) -> some View {
        HStack(spacing: 12) {
            Button { play(song, record: record) } label: {
                HStack(spacing: 12) {
                    PluginCover(url: song.coverURL)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(song.name)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(SX.ink)
                            .lineLimit(2)
                            .truncationMode(.tail)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(song.artist.isEmpty ? "未知歌手" : song.artist)
                            .font(.subheadline)
                            .foregroundStyle(SX.ink.opacity(0.62))
                            .lineLimit(1)
                        Text(song.duration > 0 ? Clock.string(song.duration) : "时长未知")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(SX.brass)
                            .lineLimit(1)
                    }
                }
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("播放 \(song.name)，\(song.artist)")
            Button { save(song, record: record) } label: {
                saveMark(song, record: record)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("保存 \(song.name)")
        }
        .padding(.vertical, 6)
    }

    private var enabled: [PluginRecord] { plugins.records.filter(\.enabled) }

    private var showingAll: Bool { selected.isEmpty || !enabled.contains(where: { $0.id == selected }) }

    private var currentID: String {
        if enabled.contains(where: { $0.id == selected }) { return selected }
        return enabled.first?.id ?? ""
    }

    @ViewBuilder
    private func saveMark(_ song: PluginSong, record: PluginRecord) -> some View {
        let key = "plugin:\(record.id):\(song.id)"
        if plugins.savingKey == key {
            if let progress = plugins.saveProgress, progress > 0 {
                ProgressView(value: progress)
                    .tint(SX.ink)
                    .frame(width: 36, height: 36)
            } else {
                ProgressView()
                    .tint(SX.ink)
                    .frame(width: 36, height: 36)
            }
        } else {
            Image(systemName: "square.and.arrow.down")
                .font(.body.weight(.semibold))
                .foregroundStyle(SX.ink)
                .frame(width: 36, height: 36)
        }
    }

    private func runSearch() {
        focused = false
        let text = query
        Task { await plugins.search(query: text) }
    }

    private func play(_ song: PluginSong, record: PluginRecord) {
        let songs = plugins.pages[record.id]?.tracks ?? [song]
        Task {
            do {
                try await plugins.play(song, on: record, queue: songs)
                shell.showPlayer = true
            } catch {
                plugins.searchNotice = PluginCenter.spoken(error, plugin: record.name)
            }
        }
    }

    private func save(_ song: PluginSong, record: PluginRecord) {
        Task { await plugins.save(song, on: record, fromSearch: true) }
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10, content: content)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .environment(\.colorScheme, .light)
    }
}

private struct PluginCover: View {
    var url: String?

    var body: some View {
        Group {
            if let url, let link = URL(string: url), link.scheme == "https" || link.scheme == "http" {
                AsyncImage(url: link) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: 56, height: 56)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(SX.ink.opacity(0.08), lineWidth: 1)
        )
    }

    private var placeholder: some View {
        ZStack {
            SX.paper
            Image(systemName: "music.note")
                .font(.body.weight(.semibold))
                .foregroundStyle(SX.ink.opacity(0.55))
        }
    }
}
