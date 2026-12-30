import Foundation

@main
struct VersionGenTool {
    static func main() throws {
        let args = CommandLine.arguments
        guard args.count == 3 else {
            throw ToolError.usage
        }

        let versionFilePath = args[1]
        let outputFilePath = args[2]

        let rawVersion = try String(contentsOfFile: versionFilePath, encoding: .utf8)
        guard let firstLine = rawVersion.split(whereSeparator: \.isNewline).first else {
            throw ToolError.invalidVersion("VERSION file is empty")
        }

        let version = String(firstLine).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !version.isEmpty else {
            throw ToolError.invalidVersion("VERSION file is empty")
        }

        guard isValidReleaseVersion(version) else {
            throw ToolError.invalidVersion("VERSION must match HEAD.YEARWEEK.PATCH (e.g. 2.2653.0)")
        }

        let generated = """
        import Foundation

        enum BuildVersion {
            static let current = "\(escapeForSwiftLiteral(version))"
        }
        """

        let outputURL = URL(fileURLWithPath: outputFilePath)
        try FileManager.default.createDirectory(
            at: outputURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try generated.write(to: outputURL, atomically: true, encoding: .utf8)
    }

    private static func isValidReleaseVersion(_ version: String) -> Bool {
        // {head}.{yearweek}.{patch}: head >= 1, yearweek is two year digits and a week of 01 to 53.
        let pattern = #"^[1-9][0-9]*\.[0-9]{2}(0[1-9]|[1-4][0-9]|5[0-3])\.(0|[1-9][0-9]*)$"#
        return version.range(of: pattern, options: .regularExpression) != nil
    }

    private static func escapeForSwiftLiteral(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }
}

enum ToolError: LocalizedError {
    case usage
    case invalidVersion(String)

    var errorDescription: String? {
        switch self {
        case .usage:
            return "Usage: VersionGenTool <VERSION file> <output swift file>"
        case .invalidVersion(let message):
            return message
        }
    }
}
