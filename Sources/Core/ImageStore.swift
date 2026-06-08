import UIKit

/// Garment images: real cut-outs live in Documents/garments/{name}.png; sample items load from the asset bundle.
enum ImageStore {
    static var dir: URL {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("garments")
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }
    static func save(_ image: UIImage, name: String) {
        if let d = image.pngData() { try? d.write(to: dir.appendingPathComponent("\(name).png")) }
    }
    static func load(_ name: String) -> UIImage? {
        if let bundled = UIImage(named: name) { return bundled }          // sample assets
        return UIImage(contentsOfFile: dir.appendingPathComponent("\(name).png").path)
    }
    static func delete(_ name: String) { try? FileManager.default.removeItem(at: dir.appendingPathComponent("\(name).png")) }
}
