import Foundation
import ImageIO

/// Shooting details of one photo, read from its EXIF data (read-only).
public struct CameraInfo: Sendable, Equatable {
    public var camera: String?
    public var lens: String?
    public var aperture: Double?
    public var shutter: Double?      // seconds
    public var iso: Int?
    public var focalLength: Double?  // mm

    public init(camera: String? = nil, lens: String? = nil, aperture: Double? = nil, shutter: Double? = nil,
                iso: Int? = nil, focalLength: Double? = nil) {
        self.camera = camera; self.lens = lens; self.aperture = aperture; self.shutter = shutter
        self.iso = iso; self.focalLength = focalLength
    }

    /// "1/200 · f/2.8 · ISO 400 · 85 mm", leaving out whatever the file doesn't have (no lens).
    public var summary: String {
        var parts: [String] = []
        if let shutter, shutter > 0 {
            parts.append(shutter >= 1 ? Self.number(shutter) + " s" : "1/\(Int((1 / shutter).rounded()))")
        }
        if let aperture { parts.append("f/" + Self.number(aperture)) }
        if let iso { parts.append("ISO \(iso)") }
        if let focalLength { parts.append("\(Int(focalLength.rounded())) mm") }
        return parts.joined(separator: " · ")
    }

    /// Hasselblad lenses report "XCD 35-100E@35"; drop the "@35" since focal length is shown separately.
    static func cleanLens(_ name: String) -> String {
        name.replacingOccurrences(of: #"\s*@\s*[\d.,]+$"#, with: "", options: .regularExpression)
    }

    private static func number(_ value: Double) -> String {
        value == value.rounded() ? String(Int(value)) : String(format: "%.1f", value)
    }
}

extension PhotoMetadataReader {
    /// Camera, lens, aperture, shutter, ISO and focal length of `url`; nil fields when missing.
    public func cameraInfo(_ url: URL) -> CameraInfo {
        let options = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(url as CFURL, options),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let exif = props[kCGImagePropertyExifDictionary] as? [CFString: Any] else { return CameraInfo() }
        let tiff = props[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        return CameraInfo(
            camera: tiff?[kCGImagePropertyTIFFModel] as? String,
            lens: (exif[kCGImagePropertyExifLensModel] as? String).map(CameraInfo.cleanLens),
            aperture: (exif[kCGImagePropertyExifFNumber] as? NSNumber)?.doubleValue,
            shutter: (exif[kCGImagePropertyExifExposureTime] as? NSNumber)?.doubleValue,
            iso: ((exif[kCGImagePropertyExifISOSpeedRatings] as? [NSNumber])?.first ?? exif[kCGImagePropertyExifISOSpeed] as? NSNumber)?.intValue,
            focalLength: (exif[kCGImagePropertyExifFocalLength] as? NSNumber)?.doubleValue)
    }
}
