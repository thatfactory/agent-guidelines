#!/usr/bin/env swift
import Foundation

// Check the bundle layout only. Xcode validates the contents during the build.
guard CommandLine.arguments.count == 2, URL(fileURLWithPath: CommandLine.arguments[1]).pathExtension == "xcodeproj"
else {
    print("Usage: check_xcode_project_format.swift <path.xcodeproj>")
    exit(1)
}

let bundle = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let names = ["project.xcproj", "project.pbxproj"]
do {
    let entries = try FileManager.default.contentsOfDirectory(atPath: bundle.path)
    let matches = names.filter(entries.contains)
    guard matches.count == 1, let name = matches.first else {
        print("\(bundle.path): expected exactly one of project.xcproj or project.pbxproj, found \(matches.count)")
        exit(1)
    }
    let file = bundle.appendingPathComponent(name)
    let values = try file.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
    guard values.isRegularFile == true, (values.fileSize ?? 0) > 0 else {
        print("\(file.path): expected a nonempty configuration file")
        exit(1)
    }
    if name == "project.pbxproj" {
        print("\(file.path): legacy format requires a documented exception for a new project")
        exit(2)
    }
    print("\(file.path): JSON configuration file present")
} catch {
    print("\(bundle.path): \(error.localizedDescription)")
    exit(1)
}
