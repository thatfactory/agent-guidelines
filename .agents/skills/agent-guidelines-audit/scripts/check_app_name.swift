#!/usr/bin/env swift
import Foundation

// Verify the built product against independently established names. Localized overrides need a separate check.
let arguments = CommandLine.arguments
guard (3...4).contains(arguments.count), arguments.dropFirst().allSatisfy({ !$0.isEmpty }) else {
    print("Usage: check_app_name.swift <built.app> <expected name> [expected short name]")
    exit(1)
}

let app = URL(fileURLWithPath: arguments[1], isDirectory: true)
let expected = arguments[2]
let shortName = arguments.count == 4 ? arguments[3] : expected

do {
    let filename = try app.resourceValues(forKeys: [.nameKey]).name
    let candidates = ["Contents/Info.plist", "Info.plist"].map { app.appendingPathComponent($0) }
    let files = candidates.filter { FileManager.default.fileExists(atPath: $0.path) }
    guard let filename, files.count == 1, let file = files.first else {
        print("\(app.path): expected a bundle filename and exactly one Info.plist")
        exit(1)
    }

    let data = try Data(contentsOf: file)
    let plist = try PropertyListSerialization.propertyList(from: data, format: nil)
    guard let info = plist as? [String: Any], let name = info["CFBundleName"] as? String,
        let display = (info["CFBundleDisplayName"] ?? name) as? String
    else {
        print("\(file.path): expected a string CFBundleName and a string CFBundleDisplayName if present")
        exit(1)
    }
    print("Filename = \(filename), CFBundleName = \(name), effective CFBundleDisplayName = \(display)")
    guard filename == "\(expected).app", name == shortName, display == expected else {
        print("Expected \(expected).app, short name \(shortName) and display name \(expected)")
        exit(1)
    }
} catch {
    print("\(app.path): \(error.localizedDescription)")
    exit(1)
}
