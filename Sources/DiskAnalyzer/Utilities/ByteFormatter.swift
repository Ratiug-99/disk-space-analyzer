import Foundation

enum ByteFormatter {
    private static let units = ["B", "KB", "MB", "GB", "TB", "PB"]

    static func format(_ bytes: UInt64) -> String {
        if bytes == 0 { return "0 B" }

        let value = Double(bytes)
        let exponent = min(Int(log(value) / log(1024)), units.count - 1)
        let converted = value / pow(1024, Double(exponent))

        if exponent == 0 {
            return "\(bytes) B"
        } else if converted >= 100 {
            return String(format: "%.0f %@", converted, units[exponent])
        } else if converted >= 10 {
            return String(format: "%.1f %@", converted, units[exponent])
        } else {
            return String(format: "%.2f %@", converted, units[exponent])
        }
    }

    static func formatDetailed(_ bytes: UInt64) -> String {
        let formatted = format(bytes)
        if bytes >= 1024 {
            let numberFormatter = NumberFormatter()
            numberFormatter.numberStyle = .decimal
            let exactBytes = numberFormatter.string(from: NSNumber(value: bytes)) ?? "\(bytes)"
            return "\(formatted) (\(exactBytes) bytes)"
        }
        return formatted
    }
}
