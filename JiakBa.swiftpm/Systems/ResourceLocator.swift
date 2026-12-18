import Foundation

/// Finds bundled files in Swift Playground builds (resources sit in the main bundle; there is no
/// Bundle.module) and in Xcode builds (SwiftPM puts them in a nested .bundle inside the app).
enum ResourceLocator {
    static func url(_ relativePath: String, subdirectory: String? = nil) -> URL? {
        let path = relativePath as NSString
        let folder = subdirectory ?? (path.deletingLastPathComponent == "." ? nil : path.deletingLastPathComponent)
        let name = path.lastPathComponent as NSString
        let resourceName = name.deletingPathExtension
        let ext = name.pathExtension.isEmpty ? nil : name.pathExtension
        for bundle in searchBundles {
            if let url = bundle.url(forResource: resourceName, withExtension: ext, subdirectory: folder) { return url }
            if let url = bundle.url(forResource: resourceName, withExtension: ext) { return url }
        }
        return index[name as String]
    }

    /// The main bundle plus any resource bundles nested inside it.
    private static let searchBundles: [Bundle] = {
        var bundles = [Bundle.main]
        if let root = Bundle.main.resourceURL,
           let items = try? FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil) {
            bundles += items.filter { $0.pathExtension == "bundle" }.compactMap(Bundle.init(url:))
        }
        return bundles
    }()

    /// Last resort: every file under the app's resources, by file name. Built once.
    private static let index: [String: URL] = {
        var result: [String: URL] = [:]
        guard let root = Bundle.main.resourceURL,
              let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else { return result }
        for case let url as URL in walker where result[url.lastPathComponent] == nil {
            result[url.lastPathComponent] = url
        }
        return result
    }()
}
