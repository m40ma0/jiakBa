import Foundation

enum ResourceLocator {
    static func url(_ relativePath: String, subdirectory: String? = nil) -> URL? {
        let path = relativePath as NSString
        let folder = subdirectory ?? (path.deletingLastPathComponent == "." ? nil : path.deletingLastPathComponent)
        let name = path.lastPathComponent as NSString
        let resourceName = name.deletingPathExtension
        let ext = name.pathExtension.isEmpty ? nil : name.pathExtension
        if let url = Bundle.main.url(forResource: resourceName, withExtension: ext, subdirectory: folder) { return url }
        if let url = Bundle.main.url(forResource: relativePath, withExtension: nil) { return url }
        #if SWIFT_PACKAGE
        if let url = Bundle.module.url(forResource: resourceName, withExtension: ext, subdirectory: folder) { return url }
        if let url = Bundle.module.url(forResource: relativePath, withExtension: nil) { return url }
        #endif
        return nil
    }
}
