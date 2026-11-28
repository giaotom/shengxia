import Foundation
import Security
import ShengXiaCore
import UIKit

struct PluginSettingField: Codable, Equatable, Identifiable, Sendable {
    var key: String
    var label: String
    var help: String
    var id: String { key }
}

struct PluginRecord: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var pluginID: String
    var name: String
    var version: String
    var author: String
    var repository: String
    var source: String
    var summary: String
    var license: String
    var enabled: Bool
    var entry: String
    var network: [String]
    var settings: [PluginSettingField]
    var values: [String: String]
    var phrases: [String: String]
    var lastError: String?

    init(id: String, pluginID: String, name: String, version: String, author: String, repository: String, source: String, summary: String, license: String, enabled: Bool, entry: String, network: [String], settings: [PluginSettingField], values: [String: String], phrases: [String: String], lastError: String? = nil) {
        self.id = id
        self.pluginID = pluginID
        self.name = name
        self.version = version
        self.author = author
        self.repository = repository
        self.source = source
        self.summary = summary
        self.license = license
        self.enabled = enabled
        self.entry = entry
        self.network = network
        self.settings = settings
        self.values = values
        self.phrases = phrases
        self.lastError = lastError
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        pluginID = try container.decode(String.self, forKey: .pluginID)
        name = try container.decode(String.self, forKey: .name)
        version = try container.decode(String.self, forKey: .version)
        author = try container.decode(String.self, forKey: .author)
        repository = try container.decode(String.self, forKey: .repository)
        source = try container.decode(String.self, forKey: .source)
        summary = try container.decode(String.self, forKey: .summary)
        license = try container.decode(String.self, forKey: .license)
        enabled = try container.decode(Bool.self, forKey: .enabled)
        entry = try container.decode(String.self, forKey: .entry)
        network = try container.decode([String].self, forKey: .network)
        settings = try container.decode([PluginSettingField].self, forKey: .settings)
        values = try container.decode([String: String].self, forKey: .values)
        phrases = try container.decode([String: String].self, forKey: .phrases)
        lastError = try container.decodeIfPresent(String.self, forKey: .lastError)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(pluginID, forKey: .pluginID)
        try container.encode(name, forKey: .name)
        try container.encode(version, forKey: .version)
        try container.encode(author, forKey: .author)
        try container.encode(repository, forKey: .repository)
        try container.encode(source, forKey: .source)
        try container.encode(summary, forKey: .summary)
        try container.encode(license, forKey: .license)
        try container.encode(enabled, forKey: .enabled)
        try container.encode(entry, forKey: .entry)
        try container.encode(network, forKey: .network)
        try container.encode(settings, forKey: .settings)
        try container.encode(values, forKey: .values)
        try container.encode(phrases, forKey: .phrases)
        try container.encodeIfPresent(lastError, forKey: .lastError)
    }

    private enum CodingKeys: String, CodingKey {
        case id, pluginID, name, version, author, repository, source, summary, license, enabled, entry, network, settings, values, phrases, lastError
    }
}

struct PluginSong: Identifiable, Equatable, Sendable {
    var id: String
    var name: String
    var artist: String
    var duration: TimeInterval
    var pageURL: String?
    var coverURL: String?
}

struct PluginCallLog: Identifiable, Equatable {
    var id = UUID()
    var at = Date()
    var plugin: String
    var pluginID: String
    var method: String
    var ok: Bool
    var detail: String
    var seconds: TimeInterval
    var json: String?
    var timeout: TimeInterval
    var query: String?
}

struct PluginSearchPage: Equatable, Sendable {
    var tracks: [PluginSong] = []
    var playlists: [PluginSong] = []
    var message: String?
    var loading: Bool = false
    var loadingMore: Bool = false
    var more: Bool = false
    var offset: Int = 0
}

struct PluginCatalogItem: Identifiable {
    var repo: String
    var name: String
    var note: String
    var id: String { repo }
    var source: String { "https://github.com/\(repo)" }
}

enum PluginCatalog {
    static let verified: [PluginCatalogItem] = [
        .init(repo: "hubandad/mygo-music-netease", name: "网易云音乐", note: "匿名搜索可用。原唱有时会要登录，同一次结果里的公开版本能拿到 mp3。"),
        .init(repo: "AkinoKaede/mygo-music-netease-cloud-music", name: "网易云音乐（另一只）", note: "仓库本身是 TypeScript，声匣会下 GitHub Release 里编好的包。搜索参数现在会带上。和上一只 id 相同，会分开安装。"),
        .init(repo: "dddaniel1/mygo-plugin-qqmusic", name: "QQ 音乐", note: "《晴天》在未登录时拿到了 mp3。超出账号权限时，插件自己会变成 60 秒试听。"),
        .init(repo: "Lorpaves/mygo-music-qqmusic", name: "QQ 音乐（另一只）", note: "有的歌要登录。匿名时《晴天（超盛大弦乐）》能播。"),
        .init(repo: "dddaniel1/mygo-plugin-kugou", name: "酷狗", note: "第一条常要求登录，后面的公开版本能拿到 mp3。"),
        .init(repo: "bitbyte404/mygo-music-kugou-lite", name: "酷狗概念版", note: "公开版本能播。设置里的每日 VIP 是插件自己去问酷狗，声匣不加额外权限。"),
        .init(repo: "amqsy/mygo-music-bodian", name: "波点", note: "前几条可能被拒绝，同一次搜索里靠后的公开版本能播。"),
        .init(repo: "GentleM4dman/mygo-music-bilibili", name: "哔哩哔哩", note: "标准音质是直接的 m4a，播放会带上 Referer 和 User-Agent。需要 ffmpeg 的音质不会播，声匣不启动外部程序。"),
        .init(repo: "popeyelau/mygo-queyue", name: "雀乐", note: "搜索要登录。没登录时，首页每日推荐可以播。"),
        .init(repo: "djyde/mygo-lizhi", name: "李志", note: "不用登录。曲目来自公开的歌曲仓库。"),
        .init(repo: "GYRYEZ/mygo-music-roamdial", name: "RoamDial", note: "电台，不是曲库。搜索电台名可以拿到直播流。")
    ]
}

@MainActor
final class PluginCenter: ObservableObject {
    @Published private(set) var records: [PluginRecord] = []
    @Published var pages: [String: PluginSearchPage] = [:]
    @Published var notice: String?
    @Published var searchNotice: String?
    @Published var busy: String?
    @Published var installProgress: Double?
    @Published var logs: [PluginCallLog] = []
    @Published var history: [String] = []
    @Published var lastQuery = ""
    @Published var savingKey: String?
    @Published var saveProgress: Double?
    @Published var prompt: String?
    @Published var webJob: WebJob?

    let library: LibraryStore
    let player: PlayerModel
    private var engines: [String: PluginEngine] = [:]
    private var memories: [String: PluginMemory] = [:]
    private let vault = PluginVault()

    init(library: LibraryStore, player: PlayerModel) {
        self.library = library
        self.player = player
        records = (try? Self.loadIndex()) ?? []
        history = UserDefaults.standard.stringArray(forKey: Self.historyKey) ?? []
    }

    func install(from raw: String) async {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        busy = "正在下载插件…"
        installProgress = 0
        defer {
            busy = nil
            installProgress = nil
        }
        do {
            let bundle = try await PluginFetcher.fetch(text) { [weak self] fraction in
                Task { @MainActor in
                    self?.installProgress = fraction
                    self?.busy = fraction < 1 ? "正在下载插件…" : "正在装上…"
                }
            }
            busy = "正在装上…"
            installProgress = 1
            let fresh = records.first {
                $0.source == text || (bundle.repository.contains("/") && $0.repository == bundle.repository)
            } == nil
            adopt(bundle, source: text)
            notice = fresh
                ? "已安装并打开「\(bundle.manifest.name)」。到底部「搜索」里搜。"
                : "已更新「\(bundle.manifest.name)」。开关保持原样。"
        } catch {
            notice = Self.spoken(error, plugin: "")
        }
    }

    func setEnabled(_ id: String, _ enabled: Bool) {
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        records[index].enabled = enabled
        if !enabled {
            engines[id] = nil
            memories[id] = nil
        }
        saveIndex()
    }

    func uninstall(_ id: String) {
        engines[id] = nil
        memories[id] = nil
        vault.delete(id)
        try? FileManager.default.removeItem(at: Self.directory(id))
        records.removeAll { $0.id == id }
        pages[id] = nil
        saveIndex()
    }

    func update(_ record: PluginRecord) async {
        busy = "正在检查 \(record.name)…"
        installProgress = 0
        defer {
            busy = nil
            installProgress = nil
        }
        do {
            let bundle = try await PluginFetcher.fetch(record.source) { [weak self] fraction in
                Task { @MainActor in
                    self?.installProgress = fraction
                    self?.busy = fraction < 1 ? "正在下载 \(record.name)…" : "正在装上…"
                }
            }
            let same = bundle.manifest.version == record.version
            adopt(bundle, source: record.source)
            remember(record.id, error: nil)
            notice = same ? "「\(record.name)」已经是 \(record.version)。" : "「\(record.name)」更新到 \(bundle.manifest.version)。"
        } catch {
            let text = Self.spoken(error, plugin: record.name)
            remember(record.id, error: text)
            notice = text
        }
    }

    func test(_ record: PluginRecord) async {
        busy = "正在试 \(record.name)…"
        defer { busy = nil }
        let (_, page) = await page(for: record, query: "晴天")
        if page.tracks.isEmpty && page.playlists.isEmpty {
            let text = page.message ?? PluginMessages.userFacing("没有结果。", plugin: record.name)
            if text.contains("没有结果") {
                remember(record.id, error: nil)
            } else {
                remember(record.id, error: text)
            }
            notice = text
            return
        }
        remember(record.id, error: nil)
        notice = "「\(record.name)」试搜「晴天」，有 \(page.tracks.count) 首。"
    }

    func setValue(_ id: String, key: String, value: String) {
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        records[index].values[key] = value
        memories[id]?.setSetting(key, value)
        saveIndex()
    }

    func search(query: String) async {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let enabled = records.filter(\.enabled)
        guard !enabled.isEmpty else {
            searchNotice = "先打开至少一个插件。设置里可以安装和打开。"
            return
        }
        searchNotice = nil
        lastQuery = text
        rememberQuery(text)
        var seeded: [String: PluginSearchPage] = [:]
        for record in enabled {
            seeded[record.id] = PluginSearchPage(loading: true)
        }
        pages = seeded
        busy = "正在搜…"
        defer { busy = nil }
        await withTaskGroup(of: (String, PluginSearchPage).self) { group in
            for record in enabled {
                group.addTask { @MainActor in
                    await self.page(for: record, query: text)
                }
            }
            for await (id, page) in group {
                pages[id] = page
                if page.tracks.isEmpty && page.playlists.isEmpty, let message = page.message, !message.contains("没有结果") {
                    remember(id, error: message)
                } else if !page.tracks.isEmpty || !page.playlists.isEmpty {
                    remember(id, error: nil)
                }
            }
        }
    }

    func playHome(_ record: PluginRecord) async {
        busy = "正在打开 \(record.name)…"
        defer { busy = nil }
        do {
            let engine = try engine(for: record)
            guard engine.exports().contains("home") else {
                let text = PluginMessages.userFacing("没有首页。", plugin: record.name)
                remember(record.id, error: text)
                notice = text
                return
            }
            let json = try await traced(record, engine, "home", timeout: 25)
            let tracks = PluginJSON.songs(in: json, key: "tracks")
            guard let song = tracks.first else {
                let text = PluginMessages.userFacing("首页没有可以直接播的曲目。", plugin: record.name)
                pages[record.id] = PluginSearchPage(message: text)
                remember(record.id, error: text)
                return
            }
            pages[record.id] = PluginSearchPage(tracks: tracks)
            try await play(song, on: record, queue: tracks)
        } catch {
            let text = Self.spoken(error, plugin: record.name)
            remember(record.id, error: text)
            notice = text
        }
    }

    func play(_ song: PluginSong, on record: PluginRecord, queue songs: [PluginSong]? = nil) async throws {
        let list = (songs?.isEmpty == false) ? songs! : [song]
        var tracks: [Track] = []
        var covers: [UUID: String] = [:]
        for item in list {
            let key = Self.sourceKey(record, item)
            if let existing = library.tracks.first(where: { $0.sourceKey == key }) {
                tracks.append(existing)
            } else {
                let id = remoteID(key)
                tracks.append(Track(
                    id: id,
                    title: item.name,
                    artist: item.artist,
                    sourceName: record.name,
                    sourceURL: item.pageURL,
                    relativePath: "",
                    duration: item.duration,
                    formatLabel: "",
                    byteCount: 0,
                    sourceKey: key
                ))
                if let cover = item.coverURL { covers[id] = cover }
            }
        }
        guard let start = tracks.first(where: { $0.sourceKey == Self.sourceKey(record, song) }) else {
            throw PluginInstallError.message("没有这首")
        }
        let snapshot = covers
        player.playRemote(tracks, start: start) { [weak self] track in
            guard let self else { throw PluginInstallError.message("插件已经卸掉了") }
            return try await self.resolve(track, covers: snapshot)
        }
    }

    private var remoteIDs: [String: UUID] = [:]

    private func remoteID(_ key: String) -> UUID {
        if let id = remoteIDs[key] { return id }
        let id = UUID()
        remoteIDs[key] = id
        return id
    }

    private func resolve(_ track: Track, covers: [UUID: String]) async throws -> RemoteAsset {
        guard let key = track.sourceKey, key.hasPrefix("plugin:") else {
            throw PluginInstallError.message("这首不是插件曲目")
        }
        let rest = key.dropFirst("plugin:".count)
        guard let split = rest.firstIndex(of: ":") else {
            throw PluginInstallError.message("这首没有插件编号")
        }
        let installID = String(rest[..<split])
        let songID = String(rest[rest.index(after: split)...])
        guard let record = records.first(where: { $0.id == installID }) else {
            throw PluginInstallError.message("这只插件已经卸掉了")
        }
        do {
            let engine = try engine(for: record)
            let stream = try await stream(engine: engine, record: record, id: songID, preferred: record.values["quality"])
            guard let url = URL(string: stream.url) else { throw PluginInstallError.message("播放地址打不开") }
            let lyrics = await lyrics(engine: engine, record: record, id: songID)
            var artwork: UIImage?
            if let cover = covers[track.id], let link = URL(string: cover) {
                var request = URLRequest(url: link)
                request.timeoutInterval = 12
                if let (data, response) = try? await URLSession.shared.data(for: request),
                   let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) {
                    artwork = UIImage(data: data)
                }
            }
            remember(record.id, error: nil)
            return RemoteAsset(url: url, headers: stream.headers, format: stream.format, lyrics: lyrics, artwork: artwork)
        } catch {
            let text = Self.spoken(error, plugin: record.name)
            remember(record.id, error: text)
            throw PluginInstallError.message(text)
        }
    }

    func save(_ song: PluginSong, on record: PluginRecord, fromSearch: Bool = false) async {
        let key = Self.sourceKey(record, song)
        if library.tracks.contains(where: { $0.sourceKey == key }) {
            publish("「\(DisplayTitle.shortened(song.name))」已经在资料库里，没有再存一份。", fromSearch: fromSearch)
            return
        }
        guard savingKey == nil else {
            publish("正在保存另一首，稍等一下。", fromSearch: fromSearch)
            return
        }
        savingKey = key
        saveProgress = 0
        busy = "正在保存 \(song.name)…"
        defer {
            busy = nil
            savingKey = nil
            saveProgress = nil
        }
        do {
            let engine = try engine(for: record)
            let stream = try await stream(engine: engine, record: record, id: song.id, preferred: record.values["quality"])
            guard let url = URL(string: stream.url) else { throw PluginInstallError.message("播放地址打不开") }
            let file = try library.reserveAudioFile(title: song.name, extension: stream.fileExtension)
            var request = URLRequest(url: url, timeoutInterval: 60)
            stream.headers.forEach { request.setValue($1, forHTTPHeaderField: $0) }
            let download = PluginDownload()
            download.onProgress = { [weak self] fraction in
                Task { @MainActor in self?.saveProgress = fraction }
            }
            let (data, type) = try await download.fetch(request)
            guard Self.looksLikeAudio(data, type: type) else {
                throw PluginInstallError.message("下到的不是音频。")
            }
            try data.write(to: file, options: .atomic)
            if let lyrics = await lyrics(engine: engine, record: record, id: song.id) {
                let sidecar = file.deletingPathExtension().appendingPathExtension("lrc")
                try? lyrics.write(to: sidecar, atomically: true, encoding: .utf8)
            }
            let cover = await Self.coverFile(song.coverURL, headers: stream.headers, beside: file)
            _ = try await library.commit(
                audioURL: file,
                coverURL: cover,
                title: DisplayTitle.shortened(song.name),
                artist: song.artist.isEmpty ? "未知歌手" : song.artist,
                sourceName: record.name,
                sourceURL: song.pageURL ?? stream.url,
                formatLabel: stream.format,
                duration: song.duration,
                sourceKey: key
            )
            publish("已保存「\(DisplayTitle.shortened(song.name))」。", fromSearch: fromSearch)
            remember(record.id, error: nil)
        } catch {
            let text = Self.spoken(error, plugin: record.name)
            remember(record.id, error: text)
            publish(text, fromSearch: fromSearch)
        }
    }

    private func publish(_ text: String, fromSearch: Bool) {
        if fromSearch { searchNotice = text } else { notice = text }
    }

    func importPlaylist(id rawID: String, on record: PluginRecord, fromSearch: Bool = false) async {
        let playlistID = rawID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !playlistID.isEmpty else { return }
        busy = "正在导入歌单…"
        defer { busy = nil }
        do {
            let engine = try engine(for: record)
            guard engine.exports().contains("playlist") else {
                publish("这个插件不能按编号导入歌单。", fromSearch: fromSearch)
                return
            }
            let json = try await traced(record, engine, "playlist", json: PluginJSON.text(["id": playlistID]), timeout: 30)
            let songs = Array(PluginJSON.songs(in: json, key: "tracks").prefix(12))
            guard !songs.isEmpty else {
                publish("这个歌单里没有曲目。", fromSearch: fromSearch)
                return
            }
            var saved: [UUID] = []
            for song in songs {
                await save(song, on: record, fromSearch: fromSearch)
                if let track = library.tracks.first(where: { $0.sourceKey == Self.sourceKey(record, song) }) {
                    saved.append(track.id)
                }
            }
            guard !saved.isEmpty else { return }
            let name = PluginJSON.title(in: json) ?? record.name
            let playlist = library.createPlaylist(name: name)
            library.add(saved, to: playlist.id)
            publish("已把 \(saved.count) 首放进歌单「\(playlist.name)」。", fromSearch: fromSearch)
        } catch {
            publish(Self.spoken(error, plugin: record.name), fromSearch: fromSearch)
        }
    }

    func finishWeb(_ result: Result<String, Error>) {
        webJob?.finish(result)
        webJob = nil
    }

    func loadMore(_ record: PluginRecord) async {
        let text = lastQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, var current = pages[record.id], current.more, !current.loading, !current.loadingMore else { return }
        current.loadingMore = true
        pages[record.id] = current
        let (_, next) = await page(for: record, query: text, offset: current.tracks.count)
        var merged = pages[record.id] ?? current
        merged.loadingMore = false
        if next.tracks.isEmpty && next.playlists.isEmpty {
            merged.more = false
            if let message = next.message, !message.contains("没有结果") {
                merged.message = message
            }
        } else {
            let known = Set(merged.tracks.map(\.id))
            merged.tracks.append(contentsOf: next.tracks.filter { !known.contains($0.id) })
            merged.playlists.append(contentsOf: next.playlists.filter { !merged.playlists.contains($0) })
            merged.more = next.more
            merged.offset = current.tracks.count
            merged.message = nil
        }
        pages[record.id] = merged
    }

    private func page(for record: PluginRecord, query: String, offset: Int = 0) async -> (String, PluginSearchPage) {
        do {
            let engine = try engine(for: record)
            guard engine.exports().contains("search") else {
                return (record.id, PluginSearchPage(message: PluginMessages.userFacing("没有搜索。可以试首页。", plugin: record.name)))
            }
            let payload = PluginJSON.text(["query": query, "kind": "tracks", "offset": offset])
            let json = try await traced(record, engine, "search", json: payload, timeout: 30, query: query)
            var tracks = PluginJSON.songs(in: json, key: "tracks")
            if tracks.isEmpty {
                tracks = PluginJSON.songs(in: json, key: "shows")
            }
            let playlists = PluginJSON.songs(in: json, key: "playlists")
            let more = PluginJSON.hasMore(json)
            if tracks.isEmpty && playlists.isEmpty {
                let empty = offset > 0 ? "没有更多了。" : "没有结果。"
                return (record.id, PluginSearchPage(message: PluginMessages.userFacing(empty, plugin: record.name), offset: offset))
            }
            return (record.id, PluginSearchPage(tracks: tracks, playlists: playlists, more: more, offset: offset))
        } catch {
            let message: String
            if let error = error as? PluginCallError, case .timeout = error {
                message = PluginMessages.userFacing("超时了，稍后再试。（30 秒）", plugin: record.name)
            } else {
                message = Self.spoken(error, plugin: record.name)
            }
            return (record.id, PluginSearchPage(message: message))
        }
    }

    private func engine(for record: PluginRecord) throws -> PluginEngine {
        if let engine = engines[record.id] { return engine }
        let files = try Self.scripts(in: Self.directory(record.id))
        let memory = PluginMemory(storage: vault.load(record.id), settings: record.values, phrases: record.phrases)
        let installID = record.id
        let vault = self.vault
        memory.onStorage = { snapshot in
            vault.save(installID, snapshot)
        }
        let engine = try PluginEngine(
            files: files,
            entry: record.entry,
            network: record.network,
            directory: Self.directory(record.id).path,
            memory: memory
        )
        engine.webSignInHandler = { [weak self] request in
            guard let self else { throw PluginInstallError.message("插件页已经关了") }
            return try await self.waitForWeb(request)
        }
        engine.signInPromptHandler = { [weak self] json in
            Task { @MainActor in self?.prompt = json }
        }
        engine.openURLHandler = { url in
            guard let link = URL(string: url), link.scheme == "https" || link.scheme == "http" else { return }
            Task { @MainActor in
                UIApplication.shared.open(link)
            }
        }
        engines[record.id] = engine
        memories[record.id] = memory
        return engine
    }

    private func waitForWeb(_ request: PluginWebSignIn) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            Task { @MainActor in
                self.webJob = WebJob(request: request) { result in
                    continuation.resume(with: result)
                }
            }
        }
    }

    private func adopt(_ bundle: FetchedPlugin, source: String) {
        let owner = bundle.repository.split(separator: "/").first.map(String.init) ?? "custom"
        let existing = records.first {
            $0.source == source || (bundle.repository.contains("/") && $0.repository == bundle.repository)
        }
        let collided = records.contains { $0.pluginID == bundle.manifest.id && $0.repository != bundle.repository && $0.id != existing?.id }
        let installID = existing?.id ?? (collided ? "\(bundle.manifest.id)@\(owner)" : bundle.manifest.id)
        let folder = Self.directory(installID)
        try? FileManager.default.removeItem(at: folder)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for (path, data) in bundle.files {
            let url = folder.appendingPathComponent(path)
            try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? data.write(to: url, options: .atomic)
        }
        engines[installID] = nil
        memories[installID] = nil
        var values = existing?.values ?? [:]
        for field in bundle.manifest.settings where values[field.key] == nil {
            values[field.key] = ""
        }
        let record = PluginRecord(
            id: installID,
            pluginID: bundle.manifest.id,
            name: bundle.manifest.name,
            version: bundle.manifest.version,
            author: bundle.author,
            repository: bundle.repository,
            source: source,
            summary: bundle.manifest.summary,
            license: bundle.license,
            enabled: existing?.enabled ?? true,
            entry: bundle.manifest.entry,
            network: bundle.manifest.network,
            settings: bundle.manifest.settings,
            values: values,
            phrases: bundle.phrases
        )
        if let index = records.firstIndex(where: { $0.id == installID }) {
            records[index] = record
        } else {
            records.insert(record, at: 0)
        }
        saveIndex()
    }

    func reload(_ record: PluginRecord, query: String) async {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        pages[record.id] = PluginSearchPage(loading: true)
        let (_, page) = await page(for: record, query: text)
        pages[record.id] = page
        if page.tracks.isEmpty && page.playlists.isEmpty, let message = page.message, !message.contains("没有结果") {
            remember(record.id, error: message)
        } else if !page.tracks.isEmpty || !page.playlists.isEmpty {
            remember(record.id, error: nil)
        }
    }

    func retry(_ entry: PluginCallLog) async {
        guard let record = records.first(where: { $0.id == entry.pluginID }) else {
            notice = "这只插件已经不在了。"
            return
        }
        if entry.method == "search" {
            await reload(record, query: entry.query ?? "晴天")
            notice = pages[record.id]?.message ?? "「\(record.name)」重试完成。"
            return
        }
        busy = "正在重试 \(entry.method)…"
        defer { busy = nil }
        do {
            let engine = try engine(for: record)
            _ = try await traced(record, engine, entry.method, json: entry.json, timeout: entry.timeout)
            notice = "「\(record.name)」的 \(entry.method) 重试完成。"
        } catch {
            let text = Self.spoken(error, plugin: record.name)
            remember(record.id, error: text)
            notice = text
        }
    }

    private func traced(
        _ record: PluginRecord,
        _ engine: PluginEngine,
        _ method: String,
        json: String? = nil,
        timeout: TimeInterval,
        query: String? = nil
    ) async throws -> String {
        let start = Date()
        do {
            let result = try await engine.call(method, json: json, timeout: timeout)
            noteCall(record, method: method, ok: true, detail: "完成", seconds: Date().timeIntervalSince(start), json: json, timeout: timeout, query: query)
            return result
        } catch {
            var detail = Self.spoken(error, plugin: record.name)
            if let error = error as? PluginCallError, case .timeout = error {
                detail = PluginMessages.userFacing("超时了，稍后再试。（\(Int(timeout)) 秒）", plugin: record.name)
            }
            noteCall(record, method: method, ok: false, detail: detail, seconds: Date().timeIntervalSince(start), json: json, timeout: timeout, query: query)
            throw error
        }
    }

    private func noteCall(
        _ record: PluginRecord,
        method: String,
        ok: Bool,
        detail: String,
        seconds: TimeInterval,
        json: String?,
        timeout: TimeInterval,
        query: String?
    ) {
        logs.insert(PluginCallLog(
            plugin: record.name,
            pluginID: record.id,
            method: method,
            ok: ok,
            detail: PluginMessages.isJunk(detail) ? "出错了，没有返回可以阅读的说明。" : detail,
            seconds: seconds,
            json: json,
            timeout: timeout,
            query: query
        ), at: 0)
        if logs.count > 40 { logs.removeLast(logs.count - 40) }
    }

    private func remember(_ id: String, error: String?) {
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        let text = error.flatMap { PluginMessages.isJunk($0) ? nil : $0 }
        guard records[index].lastError != text else { return }
        records[index].lastError = text
        saveIndex()
    }

    private func stream(engine: PluginEngine, record: PluginRecord, id: String, preferred: String?) async throws -> RemoteStream {
        var order = ["standard", "high", "128", "320", "flac", "higher", "exhigh", "lossless", "hires", "low"]
        if let preferred, !preferred.isEmpty {
            order.removeAll { $0 == preferred }
            order.insert(preferred, at: 0)
        }
        var last = "没有拿到播放地址"
        var tried: [String] = []
        for quality in order {
            let name = Self.qualityName(quality)
            do {
                let json = try await traced(record, engine, "stream", json: PluginJSON.text(["id": id, "quality": quality]), timeout: 25)
                if let stream = RemoteStream(json: json) { return stream }
                tried.append(name)
                last = "「\(name)」这一档没有播放地址，换下一档。"
            } catch {
                tried.append(name)
                last = "「\(name)」没有播成：\(Self.spoken(error, plugin: record.name))"
                if Self.stopsQualityFallback(error) { break }
            }
        }
        let list = tried.joined(separator: "、")
        throw PluginInstallError.message(list.isEmpty ? last : "试过\(list)。\(last)")
    }

    private static func qualityName(_ quality: String) -> String {
        switch quality {
        case "standard": return "标准"
        case "high", "higher": return "较高"
        case "exhigh": return "极高"
        case "lossless", "flac": return "无损"
        case "hires": return "Hi-Res"
        case "low": return "流畅"
        case "128": return "128"
        case "320": return "320"
        default: return quality
        }
    }

    private static func stopsQualityFallback(_ error: Error) -> Bool {
        guard let error = error as? PluginCallError, case .failed(_, let code) = error else { return false }
        return code == "unsupported" || code == "noFFmpeg" || code == "setup" || code == "brokenFFmpeg"
    }

    private static let historyKey = "shengxia.search.history"

    private func rememberQuery(_ text: String) {
        var next = history.filter { $0 != text }
        next.insert(text, at: 0)
        if next.count > 8 { next = Array(next.prefix(8)) }
        history = next
        UserDefaults.standard.set(next, forKey: Self.historyKey)
    }

    private static func looksLikeAudio(_ data: Data, type: String) -> Bool {
        let lower = type.lowercased()
        if lower.contains("text/html") || lower.contains("application/json") || lower.contains("text/plain") { return false }
        return data.count >= 128
    }

    private static func coverFile(_ raw: String?, headers: [String: String], beside audio: URL) async -> URL? {
        guard let raw, let link = URL(string: raw), link.scheme == "https" || link.scheme == "http" else { return nil }
        var request = URLRequest(url: link, timeoutInterval: 15)
        headers.forEach { request.setValue($1, forHTTPHeaderField: $0) }
        if request.value(forHTTPHeaderField: "User-Agent") == nil {
            request.setValue("Mozilla/5.0", forHTTPHeaderField: "User-Agent")
        }
        guard let (data, type) = try? await PluginDownload().fetch(request), data.count > 32 else { return nil }
        if type.lowercased().contains("text/html") || type.lowercased().contains("application/json") { return nil }
        let bytes: Data
        let ext: String
        if let image = UIImage(data: data), let jpeg = image.jpegData(compressionQuality: 0.86) {
            bytes = jpeg
            ext = "jpg"
        } else {
            bytes = data
            let rawExt = link.pathExtension.lowercased()
            ext = ["jpg", "jpeg", "png", "webp"].contains(rawExt) ? rawExt : "jpg"
        }
        let dest = audio.deletingPathExtension().appendingPathExtension(ext)
        do {
            try bytes.write(to: dest, options: .atomic)
            return dest
        } catch {
            return nil
        }
    }

    private func lyrics(engine: PluginEngine, record: PluginRecord, id: String) async -> String? {
        guard engine.exports().contains("lyrics") else { return nil }
        guard let json = try? await traced(record, engine, "lyrics", json: PluginJSON.text(["id": id]), timeout: 15) else { return nil }
        return PluginJSON.lyrics(json)
    }

    private static func sourceKey(_ record: PluginRecord, _ song: PluginSong) -> String {
        "plugin:\(record.id):\(song.id)"
    }

    static func spoken(_ error: Error, plugin: String) -> String {
        PluginMessages.userFacing(plain(error), plugin: plugin)
    }

    private static func plain(_ error: Error) -> String {
        let text: String
        if let error = error as? PluginCallError {
            switch error {
            case .timeout: text = "超时了，稍后再试。"
            case .script(let message): text = message
            case .failed(let message, _): text = message
            }
        } else if let error = error as? LocalizedError, let description = error.errorDescription, !description.isEmpty {
            text = description
        } else {
            text = error.localizedDescription
        }
        return PluginMessages.isJunk(text) ? "出错了，没有返回可以阅读的说明。" : text
    }

    private static func scripts(in folder: URL) throws -> [String: String] {
        var files: [String: String] = [:]
        guard let enumerator = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: [.isRegularFileKey]) else {
            throw PluginInstallError.message("插件文件不在了")
        }
        for case let url as URL in enumerator {
            guard url.pathExtension.lowercased() == "js" else { continue }
            let root = folder.standardizedFileURL.path
            let full = url.standardizedFileURL.path
            guard full.hasPrefix(root + "/") else { continue }
            let relative = String(full.dropFirst(root.count + 1))
            guard let text = try? String(contentsOf: url, encoding: .utf8) else { continue }
            files[relative] = text
        }
        if files.isEmpty { throw PluginInstallError.message("插件里没有可以运行的脚本") }
        return files
    }

    private func saveIndex() {
        do {
            try FileManager.default.createDirectory(at: Self.supportURL, withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(records)
            try data.write(to: Self.indexURL, options: .atomic)
        } catch {
            notice = "插件列表没有写下来：\(Self.spoken(error, plugin: ""))"
        }
    }

    private static func loadIndex() throws -> [PluginRecord] {
        let data = try Data(contentsOf: indexURL)
        return try JSONDecoder().decode([PluginRecord].self, from: data)
    }

    private static var supportURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ShengXia", isDirectory: true)
    }

    private static var indexURL: URL { supportURL.appendingPathComponent("plugins.json") }
    private static func directory(_ id: String) -> URL { supportURL.appendingPathComponent("Plugins/\(id)", isDirectory: true) }
}

final class WebJob: Identifiable {
    let id = UUID()
    let request: PluginWebSignIn
    private let resume: (Result<String, Error>) -> Void
    private var finished = false

    init(request: PluginWebSignIn, resume: @escaping (Result<String, Error>) -> Void) {
        self.request = request
        self.resume = resume
    }

    func finish(_ result: Result<String, Error>) {
        guard !finished else { return }
        finished = true
        resume(result)
    }
}

private struct RemoteStream {
    var url: String
    var format: String
    var headers: [String: String]
    var fileExtension: String {
        switch format.lowercased() {
        case "mp3": return "mp3"
        case "flac": return "flac"
        case "wav": return "wav"
        case "aac": return "aac"
        case "ogg": return "ogg"
        default: return "m4a"
        }
    }

    init?(json: String) {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let url = object["url"] as? String, !url.isEmpty else { return nil }
        self.url = url
        let type = (object["type"] as? String)?.lowercased() ?? ""
        if type.isEmpty, let ext = URL(string: url)?.pathExtension.lowercased(), !ext.isEmpty {
            format = ext
        } else {
            format = type.isEmpty ? "m4a" : type
        }
        headers = Self.playbackHeaders(url: url, raw: object["headers"] as? [String: Any])
    }

    private static func playbackHeaders(url: String, raw: [String: Any]?) -> [String: String] {
        var headers: [String: String] = [:]
        if let raw {
            for (key, value) in raw {
                let text = String(describing: value)
                if text.isEmpty || text == "undefined" || text == "null" || text == "[object Object]" { continue }
                headers[key] = text
            }
        }
        func contains(_ name: String) -> Bool {
            headers.keys.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
        }
        if !contains("User-Agent") {
            headers["User-Agent"] = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        }
        if !contains("Referer"), let host = URL(string: url)?.host?.lowercased() {
            if host.contains("bilibili") || host.contains("bilivideo") || host.contains("hdslb") {
                headers["Referer"] = "https://www.bilibili.com/"
            } else if host.contains("music.163.com") || host.contains("126.net") {
                headers["Referer"] = "https://music.163.com/"
            }
        }
        return headers
    }
}

private enum PluginJSON {
    static func text(_ object: [String: Any]) -> String {
        (try? String(data: JSONSerialization.data(withJSONObject: object), encoding: .utf8)) ?? "{}"
    }

    static func songs(in json: String, key: String) -> [PluginSong] {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [] }
        var rows = object[key] as? [[String: Any]] ?? []
        if rows.isEmpty, let sections = object["sections"] as? [[String: Any]] {
            rows = sections.flatMap { $0[key] as? [[String: Any]] ?? [] }
        }
        var seen = Set<String>()
        return rows.compactMap { row in
            guard let item = song(row), seen.insert(item.id).inserted else { return nil }
            return item
        }
    }

    static func lyrics(_ json: String) -> String? {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        if let lrc = object["lrc"] as? String, !lrc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return lrc
        }
        if let lines = object["lines"] as? [[String: Any]] {
            let text = lines.compactMap { $0["text"] as? String }.joined(separator: "\n")
            return text.isEmpty ? nil : text
        }
        return nil
    }

    static func title(in json: String) -> String? {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        if let playlist = object["playlist"] as? [String: Any], let name = playlist["name"] as? String { return name }
        return object["name"] as? String
    }

    private static func song(_ object: [String: Any]) -> PluginSong? {
        let name = (object["name"] as? String) ?? (object["title"] as? String) ?? ""
        guard !name.isEmpty else { return nil }
        let id = string(object["id"]) ?? name
        let artists = (object["artists"] as? [[String: Any]])?.compactMap { $0["name"] as? String } ?? []
        let milliseconds = (object["duration"] as? NSNumber)?.doubleValue ?? 0
        return PluginSong(
            id: id,
            name: name,
            artist: artists.joined(separator: "、"),
            duration: milliseconds > 0 ? milliseconds / 1000 : 0,
            pageURL: object["url"] as? String,
            coverURL: cover(of: object)
        )
    }

    private static func cover(of object: [String: Any]) -> String? {
        let keys = ["cover", "artwork", "pic", "picUrl", "coverUrl", "image", "imageUrl"]
        if let direct = httpString(object, keys: keys) {
            return direct.replacingOccurrences(of: "{size}", with: "200")
        }
        if let album = object["album"] as? [String: Any], let nested = httpString(album, keys: keys) {
            return nested.replacingOccurrences(of: "{size}", with: "200")
        }
        return nil
    }

    static func hasMore(_ json: String) -> Bool {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return false }
        if let flag = object["more"] as? Bool { return flag }
        if let flag = object["hasMore"] as? Bool { return flag }
        return false
    }

    private static func httpString(_ object: [String: Any], keys: [String]) -> String? {
        for key in keys {
            guard let text = object[key] as? String else { continue }
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") { return trimmed }
        }
        return nil
    }

    private static func string(_ value: Any?) -> String? {
        if let text = value as? String, !text.isEmpty { return text }
        if let number = value as? NSNumber { return number.stringValue }
        return nil
    }
}

private struct PluginManifest {
    var id: String
    var name: String
    var version: String
    var summary: String
    var entry: String
    var network: [String]
    var settings: [PluginSettingField]
}

private struct FetchedPlugin {
    var files: [String: Data]
    var manifest: PluginManifest
    var repository: String
    var author: String
    var license: String
    var phrases: [String: String]
}

private enum PluginInstallError: LocalizedError {
    case message(String)
    var errorDescription: String? {
        if case .message(let text) = self { return text }
        return nil
    }
}

private enum PluginFetcher {
    static func fetch(_ raw: String, onProgress: (@Sendable (Double) -> Void)? = nil) async throws -> FetchedPlugin {
        if raw.lowercased().hasSuffix(".js"), let url = URL(string: raw), url.scheme == "https" {
            return try await script(url, onProgress: onProgress)
        }
        if raw.lowercased().hasSuffix(".zip"), let url = URL(string: raw) {
            return try unpack(try await data(url, onProgress: onProgress), repository: url.host ?? "zip")
        }
        guard let repo = repository(raw) else { throw PluginInstallError.message("认不出这个地址。可以是 GitHub 仓库、zip 或 .js 链接。") }
        if let release = try? await releaseZip(repo, onProgress: onProgress) {
            return try unpack(release, repository: repo)
        }
        for branch in ["main", "master"] {
            let url = URL(string: "https://codeload.github.com/\(repo)/zip/refs/heads/\(branch)")!
            if let body = try? await data(url, onProgress: onProgress) {
                return try unpack(body, repository: repo)
            }
        }
        throw PluginInstallError.message("没有下到 \(repo)。")
    }

    private static func script(_ url: URL, onProgress: (@Sendable (Double) -> Void)?) async throws -> FetchedPlugin {
        let body = try await data(url, onProgress: onProgress)
        guard let source = String(data: body, encoding: .utf8), !source.isEmpty else {
            throw PluginInstallError.message("脚本是空的")
        }
        let name = url.deletingPathExtension().lastPathComponent
        let manifest = PluginManifest(
            id: name.isEmpty ? "custom" : name,
            name: name.isEmpty ? "自定义插件" : name,
            version: "0",
            summary: "从链接安装的单个脚本",
            entry: "index.js",
            network: ["*"],
            settings: []
        )
        return FetchedPlugin(
            files: ["index.js": body, "plugin.json": Data("{}".utf8)],
            manifest: manifest,
            repository: url.host ?? "script",
            author: url.host ?? "未知",
            license: "见原链接",
            phrases: [:]
        )
    }

    private static func releaseZip(_ repo: String, onProgress: (@Sendable (Double) -> Void)?) async throws -> Data {
        let url = URL(string: "https://api.github.com/repos/\(repo)/releases/latest")!
        let body = try await data(url, onProgress: nil)
        guard let object = try JSONSerialization.jsonObject(with: body) as? [String: Any],
              let assets = object["assets"] as? [[String: Any]] else {
            throw PluginInstallError.message("没有 Release")
        }
        let zips = assets.compactMap { asset -> (String, String)? in
            guard let name = asset["name"] as? String, name.hasSuffix(".zip"), !name.hasSuffix(".sha256"),
                  let link = asset["browser_download_url"] as? String else { return nil }
            return (name.lowercased(), link)
        }
        let preferred = zips.first { name, _ in
            !name.contains("darwin") && !name.contains("windows") && !name.contains("linux") && !name.contains("macos")
        } ?? zips.first
        guard let link = preferred?.1, let fileURL = URL(string: link) else {
            throw PluginInstallError.message("Release 里没有通用 zip")
        }
        return try await data(fileURL, onProgress: onProgress)
    }

    private static func unpack(_ data: Data, repository: String) throws -> FetchedPlugin {
        let archive = try PluginZip.extract(data)
        let manifests = archive.keys.filter { $0.hasSuffix("plugin.json") }.sorted { $0.count < $1.count }
        guard let manifestPath = manifests.first(where: { path in
            guard let manifest = try? manifest(from: archive[path] ?? Data()) else { return false }
            let root = (path as NSString).deletingLastPathComponent
            let entry = root.isEmpty ? manifest.entry : root + "/" + manifest.entry
            return archive[entry] != nil
        }) ?? manifests.first else {
            throw PluginInstallError.message("压缩包里没有 plugin.json")
        }
        let parsed = try manifest(from: archive[manifestPath] ?? Data())
        let root = (manifestPath as NSString).deletingLastPathComponent
        var files: [String: Data] = [:]
        for (path, bytes) in archive {
            let relative: String
            if root.isEmpty { relative = path }
            else if path == root { continue }
            else if path.hasPrefix(root + "/") { relative = String(path.dropFirst(root.count + 1)) }
            else { continue }
            guard keep(relative) else { continue }
            files[relative] = bytes
        }
        let entryPath = parsed.entry
        guard files[entryPath] != nil else {
            throw PluginInstallError.message("找不到入口 \(entryPath)。如果仓库还是源码，等作者发 Release 再装。")
        }
        let license = licenseText(in: files)
        let phrases = phrases(in: files)
        let author = repository.split(separator: "/").first.map(String.init) ?? "未知"
        return FetchedPlugin(files: files, manifest: parsed, repository: repository, author: author, license: license, phrases: phrases)
    }

    private static func manifest(from data: Data) throws -> PluginManifest {
        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw PluginInstallError.message("plugin.json 读不了")
        }
        let id = (object["id"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !id.isEmpty else { throw PluginInstallError.message("插件没有 id") }
        let permissions = object["permissions"] as? [String: Any]
        let settings = (object["settings"] as? [[String: Any]] ?? []).compactMap { item -> PluginSettingField? in
            guard let key = item["key"] as? String, !key.isEmpty else { return nil }
            return PluginSettingField(
                key: key,
                label: (item["label"] as? String) ?? key,
                help: (item["help"] as? String) ?? ""
            )
        }
        return PluginManifest(
            id: id,
            name: (object["name"] as? String) ?? id,
            version: (object["version"] as? String) ?? "0",
            summary: (object["description"] as? String) ?? "",
            entry: (object["main"] as? String)?.replacingOccurrences(of: "^\\./", with: "", options: .regularExpression) ?? "index.js",
            network: permissions?["network"] as? [String] ?? [],
            settings: settings
        )
    }

    private static func keep(_ path: String) -> Bool {
        let file = (path as NSString).lastPathComponent.lowercased()
        if file.contains("..") || path.contains("..") { return false }
        let ext = (file as NSString).pathExtension
        if ["js", "json", "md", "txt", "png", "jpg", "jpeg", "svg"].contains(ext) { return true }
        return file.contains("license") || file.contains("notice") || file == "copying"
    }

    private static func licenseText(in files: [String: Data]) -> String {
        let key = files.keys.first { ($0 as NSString).lastPathComponent.lowercased().contains("license") }
        guard let key, let text = String(data: files[key] ?? Data(), encoding: .utf8) else { return "见原仓库" }
        let line = text.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.first { !$0.isEmpty } ?? "见原仓库"
        return String(line.prefix(80))
    }

    private static func phrases(in files: [String: Data]) -> [String: String] {
        let key = files.keys.first { $0.hasSuffix("locales/zh-CN.json") || $0 == "zh-CN.json" }
        guard let key, let object = try? JSONSerialization.jsonObject(with: files[key] ?? Data()) as? [String: Any] else { return [:] }
        return object.compactMapValues { $0 as? String }
    }

    private static func repository(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\.git$", with: "", options: .regularExpression)
        if trimmed.contains("github.com") {
            guard let url = URL(string: trimmed), let host = url.host, host.contains("github.com") else { return nil }
            let parts = url.path.split(separator: "/").map(String.init)
            guard parts.count >= 2 else { return nil }
            return "\(parts[0])/\(parts[1])"
        }
        let parts = trimmed.split(separator: "/").map(String.init)
        guard parts.count == 2, !parts[1].contains(".") else { return nil }
        return trimmed
    }

    private static func data(_ url: URL, onProgress: (@Sendable (Double) -> Void)?) async throws -> Data {
        let download = PluginDownload()
        download.onProgress = onProgress
        return try await download.fetch(url)
    }
}

private final class PluginDownload: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {
    var onProgress: (@Sendable (Double) -> Void)?
    private var continuation: CheckedContinuation<(Data, String), Error>?
    private var result: Result<(Data, String), Error>?

    func fetch(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.setValue("shengxia", forHTTPHeaderField: "User-Agent")
        return try await fetch(request).0
    }

    func fetch(_ request: URLRequest) async throws -> (Data, String) {
        var request = request
        if request.value(forHTTPHeaderField: "User-Agent") == nil {
            request.setValue("shengxia", forHTTPHeaderField: "User-Agent")
        }
        let session = URLSession(configuration: .ephemeral, delegate: self, delegateQueue: nil)
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            session.downloadTask(with: request).resume()
        }
    }

    func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didWriteData bytesWritten: Int64,
        totalBytesWritten: Int64,
        totalBytesExpectedToWrite: Int64
    ) {
        guard totalBytesExpectedToWrite > 0 else { return }
        onProgress?(min(1, Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)))
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        let http = downloadTask.response as? HTTPURLResponse
        let status = http?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            result = .failure(PluginInstallError.message("下载失败（\(status)）"))
            return
        }
        let type = http?.value(forHTTPHeaderField: "Content-Type") ?? ""
        do {
            result = .success((try Data(contentsOf: location), type))
        } catch {
            result = .failure(error)
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error {
            continuation?.resume(throwing: error)
        } else if let result {
            continuation?.resume(with: result)
        } else {
            continuation?.resume(throwing: PluginInstallError.message("下载没有完成"))
        }
        continuation = nil
        session.finishTasksAndInvalidate()
    }
}

private final class PluginVault: @unchecked Sendable {
    private let lock = NSLock()
    private let service = "com.giaotom.shengxia.plugins"

    func load(_ id: String) -> [String: String] {
        lock.lock()
        defer { lock.unlock() }
        if let values = keychain(id) { return values }
        return file(id) ?? [:]
    }

    func save(_ id: String, _ values: [String: String]) {
        lock.lock()
        defer { lock.unlock() }
        if !writeKeychain(id, values) { writeFile(id, values) }
    }

    func delete(_ id: String) {
        lock.lock()
        defer { lock.unlock() }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: id
        ]
        SecItemDelete(query as CFDictionary)
        try? FileManager.default.removeItem(at: fileURL(id))
    }

    private func keychain(_ id: String) -> [String: String]? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: id,
            kSecReturnData as String: true
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data,
              let values = try? JSONDecoder().decode([String: String].self, from: data) else { return nil }
        return values
    }

    private func writeKeychain(_ id: String, _ values: [String: String]) -> Bool {
        guard let data = try? JSONEncoder().encode(values) else { return false }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: id
        ]
        let status = SecItemCopyMatching(query as CFDictionary, nil)
        if status == errSecSuccess {
            return SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary) == errSecSuccess
        }
        var add = query
        add[kSecValueData as String] = data
        let result = SecItemAdd(add as CFDictionary, nil)
        return result == errSecSuccess
    }

    private func file(_ id: String) -> [String: String]? {
        guard let data = try? Data(contentsOf: fileURL(id)) else { return nil }
        return try? JSONDecoder().decode([String: String].self, from: data)
    }

    private func writeFile(_ id: String, _ values: [String: String]) {
        guard let data = try? JSONEncoder().encode(values) else { return }
        try? FileManager.default.createDirectory(at: fileURL(id).deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: fileURL(id), options: .atomic)
    }

    private func fileURL(_ id: String) -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ShengXia/Plugins/\(id)/storage.json")
    }
}
