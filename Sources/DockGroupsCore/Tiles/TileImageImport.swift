import AppKit

/// Turns a picture the user chose into the PNG a tile keeps (`TileAppearance.imageData`).
public enum TileImageImport {
    /// Longest side of the stored picture, in pixels; the largest tile is drawn at 1024.
    static let maximumSide = 512

    /// The picture at `url` (any image format macOS reads, including PDF and SVG), fitted into
    /// `maximumSide` pixels and encoded as PNG; `nil` when it can't be read as a picture.
    public static func pngData(from url: URL) -> Data? {
        guard let picture = NSImage(contentsOf: url), picture.size.width > 0, picture.size.height > 0 else { return nil }
        let scale = CGFloat(maximumSide) / max(picture.size.width, picture.size.height)
        let width = max(1, Int((picture.size.width * scale).rounded()))
        let height = max(1, Int((picture.size.height * scale).rounded()))
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ), let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        context.imageInterpolation = .high
        picture.draw(in: NSRect(x: 0, y: 0, width: width, height: height), from: .zero, operation: .copy, fraction: 1)
        NSGraphicsContext.restoreGraphicsState()
        return bitmap.representation(using: .png, properties: [:])
    }
}
