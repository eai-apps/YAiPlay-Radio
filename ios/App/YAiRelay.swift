import CryptoKit
import Foundation

/// Запасной путь к нашим сервисам, когда Cloudflare недоступен: тот же запрос через ретрансляторы (как YAiRelay.java).
/// У ретранслятора нет домена, поэтому доверяем ровно его сертификату (SHA-256).
enum YAiRelay {
    static let relays: [(base: String, sha256: String)] = [
        ("https://194.26.203.2:8443", "1311c85f3584b8627cf6434355338982486a5cf59cee06c8ebe0a5d243fdefe9"),
        ("https://130.49.185.16:8443", "771205b3c5f3f4ac42964970916926e5c20cff0c5d3fd2c44922351205213e40"),
        ("https://143.246.223.135:9443", "19c36be67ba4ee96d079c21987cff457668face6db5e803aee7c24376d5fa3b9"),
    ]
    static let hosts = [
        "yaiplay-radio.pages.dev": "/radio-site",
        "yaiplay-radio-api.yai-media-player.workers.dev": "/radio-api",
        "de1.api.radio-browser.info": "/radio-rb",
    ]

    struct Answer {
        let status: Int
        let body: String
        let contentType: String
    }

    static func fetch(url: String, method: String, headers: [String: String], body: String?) async throws -> Answer {
        guard let c = URLComponents(string: url), let host = c.host, let prefix = hosts[host] else { throw URLError(.unsupportedURL) }
        let tail = c.percentEncodedPath + (c.percentEncodedQuery.map { "?" + $0 } ?? "")
        var last: Error = URLError(.cannotConnectToHost)
        for r in relays {
            guard let target = URL(string: r.base + prefix + tail) else { continue }
            var q = URLRequest(url: target, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
            q.httpMethod = method
            headers.forEach { q.setValue($1, forHTTPHeaderField: $0) }
            if let b = body, !b.isEmpty { q.httpBody = b.data(using: .utf8) }
            let session = URLSession(configuration: .ephemeral, delegate: Pinned(r.sha256), delegateQueue: nil)
            defer { session.finishTasksAndInvalidate() }
            do {
                let (d, resp) = try await session.data(for: q)
                let h = resp as? HTTPURLResponse
                return Answer(status: h?.statusCode ?? 0, body: String(decoding: d, as: UTF8.self), contentType: h?.value(forHTTPHeaderField: "Content-Type") ?? "")
            } catch {
                last = error
            }
        }
        throw last
    }

    private final class Pinned: NSObject, URLSessionDelegate {
        let sha256: String
        init(_ s: String) { sha256 = s }

        func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
            guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust, let trust = challenge.protectionSpace.serverTrust else {
                return completionHandler(.performDefaultHandling, nil)
            }
            let leaf = (SecTrustCopyCertificateChain(trust) as? [SecCertificate])?.first
            let hash = leaf.map { SHA256.hash(data: SecCertificateCopyData($0) as Data).map { String(format: "%02x", $0) }.joined() }
            if hash == sha256 { completionHandler(.useCredential, URLCredential(trust: trust)) } else { completionHandler(.cancelAuthenticationChallenge, nil) }
        }
    }
}
