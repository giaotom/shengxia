import XCTest
import ShengXiaCore

/// Bundles each catalog plugin's real source in JavaScriptCore and searches for 晴天.
/// 2.2.0 turned a missing `__sxLinkError` into the word "undefined" before search ran.
final class PluginCatalogTests: XCTestCase {
    func testCatalogSearchForQingTianNeverShowsUndefined() async throws {
        continueAfterFailure = true
        let items = [
            Item(name: "网易云音乐", repo: "hubandad/mygo-music-netease"),
            Item(name: "网易云音乐（另一只）", repo: "AkinoKaede/mygo-music-netease-cloud-music"),
            Item(name: "QQ 音乐", repo: "dddaniel1/mygo-plugin-qqmusic"),
            Item(name: "QQ 音乐（另一只）", repo: "Lorpaves/mygo-music-qqmusic"),
            Item(name: "酷狗", repo: "dddaniel1/mygo-plugin-kugou"),
            Item(name: "酷狗概念版", repo: "bitbyte404/mygo-music-kugou-lite"),
            Item(name: "波点", repo: "amqsy/mygo-music-bodian"),
            Item(name: "哔哩哔哩", repo: "GentleM4dman/mygo-music-bilibili"),
            Item(name: "雀乐", repo: "popeyelau/mygo-queyue"),
            Item(name: "李志", repo: "djyde/mygo-lizhi"),
            Item(name: "RoamDial", repo: "GYRYEZ/mygo-music-roamdial")
        ]
        var outcomes: [Outcome] = []
        await withTaskGroup(of: Outcome.self) { group in
            for item in items {
                group.addTask { await self.probe(item) }
            }
            for await outcome in group { outcomes.append(outcome) }
        }
        outcomes.sort { $0.name < $1.name }
        for outcome in outcomes {
            print("shengxia-catalog \(outcome.detail)")
            XCTAssertFalse(PluginMessages.isJunk(outcome.shown), outcome.detail)
            XCTAssertTrue(PluginMessages.containsChinese(outcome.shown), outcome.detail)
            XCTAssertTrue(outcome.shown.contains(outcome.name), outcome.detail)
            if let raw = outcome.raw {
                XCTAssertFalse(PluginMessages.isJunk(raw), "\(outcome.name) 原始说明是 \(raw)")
            }
            XCTAssertTrue(outcome.tracks > 0 || outcome.raw != nil || outcome.emptyValid, outcome.detail)
        }
        let found = outcomes.filter { $0.tracks > 0 }.count
        XCTAssertGreaterThan(found, 0, outcomes.map(\.detail).joined(separator: "\n"))
    }

    private func probe(_ item: Item) async -> Outcome {
        do {
            let loaded = try await Self.load(item.repo)
            let engine = try PluginEngine(
                files: loaded.files,
                entry: loaded.entry,
                network: loaded.network,
                directory: "/tmp/shengxia-probe-\(item.repo.replacingOccurrences(of: "/", with: "-"))",
                memory: PluginMemory(phrases: loaded.phrases)
            )
            let json = try await engine.call(
                "search",
                json: #"{"query":"晴天","kind":"tracks","offset":0}"#,
                timeout: 24
            )
            if PluginMessages.isJunk(json) {
                return finish(item, tracks: 0, raw: json, emptyValid: false, note: "结果文本无法阅读")
            }
            let count = Self.count(json)
            if count < 0 {
                return finish(item, tracks: 0, raw: "返回的不是搜索结果", emptyValid: false, note: String(json.prefix(160)))
            }
            let streamNote = await Self.probeStream(engine, json: json)
            return finish(item, tracks: count, raw: nil, emptyValid: true, note: Self.firstName(json) + (streamNote.isEmpty ? "" : "｜\(streamNote)"))
        } catch {
            let raw = Self.plain(error)
            return finish(item, tracks: 0, raw: raw, emptyValid: false, note: raw)
        }
    }

    private func finish(_ item: Item, tracks: Int, raw: String?, emptyValid: Bool, note: String) -> Outcome {
        let shown: String
        if tracks > 0 {
            shown = PluginMessages.userFacing("搜到 \(tracks) 首。", plugin: item.name)
        } else if let raw {
            shown = PluginMessages.userFacing(raw, plugin: item.name)
        } else {
            shown = PluginMessages.userFacing("没有结果。", plugin: item.name)
        }
        return Outcome(
            name: item.name,
            tracks: tracks,
            raw: raw,
            shown: shown,
            emptyValid: emptyValid,
            detail: "\(item.name)：\(shown)｜\(note)"
        )
    }

    private static func plain(_ error: Error) -> String {
        if let error = error as? PluginCallError {
            switch error {
            case .timeout: return "超时了，稍后再试。"
            case .script(let message): return message
            case .failed(let message, _): return message
            }
        }
        if let error = error as? LocalizedError, let text = error.errorDescription, !text.isEmpty { return text }
        return error.localizedDescription
    }

    private static func count(_ json: String) -> Int {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return -1 }
        return ["tracks", "shows", "playlists", "albums", "artists"].reduce(0) { sum, key in
            sum + ((object[key] as? [Any])?.count ?? 0)
        }
    }

    private static func firstName(_ json: String) -> String {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let tracks = object["tracks"] as? [[String: Any]],
              let name = tracks.first?["name"] as? String else { return "" }
        return name
    }

    private struct Item { var name: String; var repo: String }
    private struct Outcome {
        var name: String
        var tracks: Int
        var raw: String?
        var shown: String
        var emptyValid: Bool
        var detail: String
    }
    private struct Loaded {
        var files: [String: String]
        var entry: String
        var network: [String]
        var phrases: [String: String]
    }
    private struct Manifest {
        var entry: String
        var network: [String]
    }
    private struct ProbeFailure: Error, LocalizedError {
        var message: String
        var errorDescription: String? { message }
        init(_ message: String) { self.message = message }
    }

    private static func load(_ repo: String) async throws -> Loaded {
        do {
            return try await release(repo)
        } catch {
            let releaseError = (error as? LocalizedError)?.errorDescription ?? "Release 没有下到"
            do {
                return try await source(repo)
            } catch {
                let sourceError = (error as? LocalizedError)?.errorDescription ?? "源码没有下到"
                throw ProbeFailure("\(repo) 没有装上。Release：\(releaseError)。源码：\(sourceError)")
            }
        }
    }

    private static func probeStream(_ engine: PluginEngine, json: String) async -> String {
        guard let songID = firstID(json), !songID.isEmpty else { return "" }
        let payload: String
        if let data = try? JSONSerialization.data(withJSONObject: ["id": songID, "quality": "standard"]),
           let text = String(data: data, encoding: .utf8) {
            payload = text
        } else {
            return "播放请求组不起来"
        }
        do {
            let streamed = try await engine.call("stream", json: payload, timeout: 16)
            return await audioStatus(streamed)
        } catch {
            return "播放：\(plain(error))"
        }
    }

    private static func firstID(_ json: String) -> String? {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        let rows = (object["tracks"] as? [[String: Any]]) ?? (object["shows"] as? [[String: Any]]) ?? []
        guard let id = rows.first?["id"] else { return nil }
        if let text = id as? String, !text.isEmpty { return text }
        if let number = id as? NSNumber { return number.stringValue }
        return nil
    }

    private static func audioStatus(_ json: String) async -> String {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let urlString = object["url"] as? String,
              let url = URL(string: urlString) else { return "播放结果没有地址" }
        var headers: [String: String] = [:]
        if let raw = object["headers"] as? [String: Any] {
            for (key, value) in raw {
                let text = String(describing: value)
                if !text.isEmpty && text != "undefined" && text != "null" { headers[key] = text }
            }
        }
        var request = URLRequest(url: url, timeoutInterval: 12)
        request.setValue("bytes=0-1", forHTTPHeaderField: "Range")
        for (key, value) in headers { request.setValue(value, forHTTPHeaderField: key) }
        if request.value(forHTTPHeaderField: "User-Agent") == nil {
            request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        }
        let host = url.host?.lowercased() ?? ""
        if request.value(forHTTPHeaderField: "Referer") == nil,
           host.contains("bilibili") || host.contains("bilivideo") || host.contains("hdslb") {
            request.setValue("https://www.bilibili.com/", forHTTPHeaderField: "Referer")
        }
        let referer = request.value(forHTTPHeaderField: "Referer") ?? "无"
        do {
            let (status, type) = try await HeaderPeek.peek(request)
            return "\(status) \(type) \(host) Referer=\(referer)"
        } catch {
            return "地址没连上 \(host) Referer=\(referer) \((error as? LocalizedError)?.errorDescription ?? error.localizedDescription)"
        }
    }

    private static func release(_ repo: String) async throws -> Loaded {
        let api = URL(string: "https://api.github.com/repos/\(repo)/releases/latest")!
        let body = try await data(api)
        guard let object = try JSONSerialization.jsonObject(with: body) as? [String: Any],
              let assets = object["assets"] as? [[String: Any]] else {
            throw ProbeFailure("没有 Release")
        }
        let zips = assets.compactMap { asset -> (String, String)? in
            guard let name = asset["name"] as? String,
                  name.lowercased().hasSuffix(".zip"),
                  !name.lowercased().hasSuffix(".sha256"),
                  let link = asset["browser_download_url"] as? String else { return nil }
            return (name.lowercased(), link)
        }
        let preferred = zips.first { name, _ in
            !name.contains("darwin") && !name.contains("windows") && !name.contains("linux") && !name.contains("macos")
        }
        guard let link = preferred?.1, let fileURL = URL(string: link) else {
            throw ProbeFailure("Release 里没有通用 zip")
        }
        return try loaded(from: try PluginZip.extract(try await data(fileURL)))
    }

    private static func source(_ repo: String) async throws -> Loaded {
        var last = ProbeFailure("没有下到 \(repo)")
        for branch in ["main", "master"] {
            do {
                guard let manifestURL = rawURL(repo: repo, branch: branch, path: "plugin.json") else { continue }
                let parsed = try manifest(from: try await data(manifestURL))
                if parsed.entry.hasSuffix(".ts") || parsed.entry.hasSuffix(".tsx") {
                    throw ProbeFailure("入口还是 TypeScript")
                }
                var files: [String: String] = [:]
                var pending = [parsed.entry]
                var seen = Set<String>()
                while let path = pending.popLast() {
                    if seen.contains(path) || files.count >= 40 { continue }
                    seen.insert(path)
                    guard let url = rawURL(repo: repo, branch: branch, path: path) else { continue }
                    let text = String(data: try await data(url), encoding: .utf8) ?? ""
                    guard !text.isEmpty else { throw ProbeFailure("脚本是空的") }
                    files[path] = text
                    pending.append(contentsOf: imports(in: text, from: path))
                }
                guard files[parsed.entry] != nil else { throw ProbeFailure("找不到入口 \(parsed.entry)") }
                var phrases: [String: String] = [:]
                if let localeURL = rawURL(repo: repo, branch: branch, path: "locales/zh-CN.json"),
                   let locale = try? await data(localeURL) {
                    phrases = localePhrases(locale)
                }
                return Loaded(files: files, entry: parsed.entry, network: parsed.network, phrases: phrases)
            } catch {
                last = ProbeFailure((error as? LocalizedError)?.errorDescription ?? "没有下到 \(repo)")
            }
        }
        throw last
    }

    private static func loaded(from archive: [String: Data]) throws -> Loaded {
        let manifests = archive.keys.filter { $0.hasSuffix("plugin.json") }.sorted { $0.count < $1.count }
        guard let manifestPath = manifests.first(where: { path in
            guard let parsed = try? manifest(from: archive[path] ?? Data()) else { return false }
            let root = (path as NSString).deletingLastPathComponent
            let entry = root.isEmpty ? parsed.entry : root + "/" + parsed.entry
            return archive[entry] != nil
        }) else {
            throw ProbeFailure("压缩包里没有可用的 plugin.json")
        }
        let parsed = try manifest(from: archive[manifestPath] ?? Data())
        let root = (manifestPath as NSString).deletingLastPathComponent
        var files: [String: String] = [:]
        var phrases: [String: String] = [:]
        for (path, bytes) in archive {
            let relative: String
            if root.isEmpty { relative = path }
            else if path.hasPrefix(root + "/") { relative = String(path.dropFirst(root.count + 1)) }
            else { continue }
            if relative.hasSuffix(".js"), let text = String(data: bytes, encoding: .utf8) {
                files[relative] = text
            }
            if (relative as NSString).lastPathComponent == "zh-CN.json" {
                phrases = localePhrases(bytes)
            }
        }
        guard files[parsed.entry] != nil else { throw ProbeFailure("找不到入口 \(parsed.entry)") }
        return Loaded(files: files, entry: parsed.entry, network: parsed.network, phrases: phrases)
    }

    private static func manifest(from data: Data) throws -> Manifest {
        guard let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ProbeFailure("plugin.json 读不了")
        }
        let permissions = object["permissions"] as? [String: Any]
        let entry = ((object["main"] as? String) ?? "index.js")
            .replacingOccurrences(of: "^\\./", with: "", options: .regularExpression)
        return Manifest(entry: entry, network: permissions?["network"] as? [String] ?? [])
    }

    private static func localePhrases(_ data: Data) -> [String: String] {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [:] }
        var phrases: [String: String] = [:]
        for (key, value) in object {
            if let text = value as? String { phrases[key] = text }
        }
        return phrases
    }

    private static func imports(in source: String, from file: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: #"(?:from|import)\s+["'](\.[^"']+)["']"#) else { return [] }
        let range = NSRange(source.startIndex..., in: source)
        return regex.matches(in: source, range: range).compactMap { match in
            guard let specRange = Range(match.range(at: 1), in: source) else { return nil }
            return join(file, String(source[specRange]))
        }
    }

    private static func join(_ file: String, _ spec: String) -> String {
        var parts = file.split(separator: "/").map(String.init)
        if !parts.isEmpty { parts.removeLast() }
        for piece in spec.split(separator: "/") {
            if piece == "." || piece.isEmpty { continue }
            if piece == ".." { if !parts.isEmpty { parts.removeLast() } }
            else { parts.append(String(piece)) }
        }
        var path = parts.joined(separator: "/")
        if !path.hasSuffix(".js") && !path.hasSuffix(".mjs") && !path.hasSuffix(".json") { path += ".js" }
        return path
    }

    private static func rawURL(repo: String, branch: String, path: String) -> URL? {
        let encoded = path.split(separator: "/").map { segment in
            String(segment).addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? String(segment)
        }.joined(separator: "/")
        return URL(string: "https://raw.githubusercontent.com/\(repo)/\(branch)/\(encoded)")
    }

    private static func data(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url, timeoutInterval: 25)
        request.setValue("ShengXia", forHTTPHeaderField: "User-Agent")
        let (body, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else { throw ProbeFailure("插件包下载失败（\(status)）") }
        return body
    }
}

private final class HeaderPeek: NSObject, URLSessionDataDelegate {
    private var continuation: CheckedContinuation<(Int, String), Error>?

    static func peek(_ request: URLRequest) async throws -> (Int, String) {
        let probe = HeaderPeek()
        let session = URLSession(configuration: .ephemeral, delegate: probe, delegateQueue: nil)
        return try await withCheckedThrowingContinuation { continuation in
            probe.continuation = continuation
            session.dataTask(with: request).resume()
        }
    }

    func urlSession(
        _ session: URLSession,
        dataTask: URLSessionDataTask,
        didReceive response: URLResponse,
        completionHandler: @escaping (URLSession.ResponseDisposition) -> Void
    ) {
        let http = response as? HTTPURLResponse
        let status = http?.statusCode ?? 0
        let type = http?.value(forHTTPHeaderField: "Content-Type") ?? ""
        continuation?.resume(returning: (status, type))
        continuation = nil
        completionHandler(.cancel)
        session.invalidateAndCancel()
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let continuation else { return }
        let message = (error as NSError?)?.localizedDescription ?? "没有响应头"
        continuation.resume(throwing: NSError(domain: "shengxia.probe", code: 1, userInfo: [NSLocalizedDescriptionKey: message]))
        self.continuation = nil
    }
}
