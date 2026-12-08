// Modafin — Copyright (c) 2026 Essam (EssamSoft). MIT License.

import Foundation

enum SleepSetting: Int {
    case allowed = 0
    case blocked = 1

    enum ChangeResult: String {
        case applied
        case cancelled
        case failed
    }

    static func parse(_ output: String) -> SleepSetting? {
        for line in output.split(whereSeparator: \.isNewline) {
            let fields = line.split(whereSeparator: \.isWhitespace)
            guard fields.first == "SleepDisabled" else { continue }
            guard fields.count == 2, let value = Int(fields[1]) else { return nil }
            return SleepSetting(rawValue: value)
        }

        // macOS can omit the default value from a successful settings listing.
        let isSettingsListing = output.contains("System-wide power settings:")
            || output.contains("Currently in use:")
        return isSettingsListing ? .allowed : nil
    }

    static func read() -> SleepSetting? {
        run("/usr/bin/pmset", arguments: ["-g"]).flatMap(parse)
    }

    var authorizationScript: String {
        """
        try
            do shell script "/usr/bin/pmset -a disablesleep \(rawValue)" with administrator privileges
            return "applied"
        on error number -128
            return "cancelled"
        end try
        """
    }

    func apply() -> ChangeResult {
        let result = Self.run("/usr/bin/osascript", arguments: ["-e", authorizationScript])?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return result.flatMap(ChangeResult.init(rawValue:)) ?? .failed
    }

    private static func run(_ executable: String, arguments: [String]) -> String? {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
            let data = output.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else { return nil }
            return String(data: data, encoding: .utf8)
        } catch {
            return nil
        }
    }
}
