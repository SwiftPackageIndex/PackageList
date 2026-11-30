import Foundation

func loadPackages(at path: String) throws -> [URL] {
    let data = try Data(contentsOf: URL(fileURLWithPath: path))
    return try JSONDecoder().decode([URL].self, from: data)
}

func savePackages(_ packages: [URL], to path: String) throws {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes]
    let data = try encoder.encode(packages)
    try data.write(to: URL(fileURLWithPath: path))
}

func loadDenyList() throws -> [URL] {
    struct Item: Decodable { var packageUrl: URL }
    let data = try Data(contentsOf: URL(fileURLWithPath: "denylist.json"))
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return try decoder.decode([Item].self, from: data).map(\.packageUrl)
}

func sanitise(_ input: String) -> String {
    let allowedPunctuation = Set(" .,:/_@-")

    let filtered = input.unicodeScalars.filter { scalar in
        guard scalar.isASCII else { return false }
        let character = Character(scalar)

        return character.isLetter || character.isNumber || allowedPunctuation.contains(character)
    }

    return String(String.UnicodeScalarView(filtered).prefix(200))
}

func appendOutputLine(_ line: String, to filePath: String) {
    guard let fileHandle = FileHandle(forUpdatingAtPath: filePath) else {
        print("Unable to open output file for updating.")
        exit(1)
    }

    guard let _ = try? fileHandle.seekToEnd() else {
        print("Failed to seek to the end of the output file.")
        exit(1)
    }

    let sanitisedLine = sanitise(line)
    if sanitisedLine.isEmpty {
        print("Line sanitisation failed.")
        exit(1)
    }

    guard let updatedLine = (sanitisedLine + "\n").data(using: .utf8) else {
        print("Unable to encode line.")
        exit(1)
    }

    fileHandle.write(updatedLine)

    guard let _ = try? fileHandle.close() else {
        print("Failed to close file handle and write data.")
        exit(1)
    }
}

extension URL {
    var normalized: Self? {
        guard var components = URLComponents(url: self, resolvingAgainstBaseURL: false) else { return nil }
        if components.scheme == "http" {
            components.scheme = "https"
        }
        if !components.path.hasSuffix(".git") {
            components.path = components.path + ".git"
        }
        return components.url!
    }
}

func main() throws {
    guard let body = ProcessInfo.processInfo.environment["GH_BODY"] else {
        print("Body (GH_BODY) not set")
        exit(1)
    }

    guard let output = ProcessInfo.processInfo.environment["GITHUB_OUTPUT"] else {
        print("Output (GITHUB_OUTPUT) not set")
        exit(1)
    }

    var packages = try loadPackages(at: "packages.json")
    let denyList = try Set(loadDenyList().map { $0.absoluteString.lowercased() })

    for line in body.split(whereSeparator: \.isWhitespace) {
        guard let url = URL(string: String(line)),
              let scheme = url.scheme,
              scheme.starts(with: "http")
        else {
            continue
        }

        guard let normalizedUrl = url.normalized else {
            print("Failed to normalize URL")
            exit(1)
        }

        guard normalizedUrl.host?.lowercased() == "github.com" else {
            print("Invalid url:", normalizedUrl)
            print("Only packages hosted on github.com are currently supported.")
            exit(1)
        }

        if !packages.contains(normalizedUrl) {
            packages.append(normalizedUrl)
            print("+ \(normalizedUrl)")
        } else {
            appendOutputLine("packagelist.json already contains \(normalizedUrl)", to: output)
            exit(1)
        }

        if denyList.contains(normalizedUrl.absoluteString.lowercased()) {
            appendOutputLine("\(normalizedUrl) is present in the denylist", to: output)
            exit(1)
        }
    }

    let filtered = packages
        .filter { !denyList.contains($0.absoluteString.lowercased()) }
        .sorted { $0.absoluteString.lowercased() < $1.absoluteString.lowercased() }
    try savePackages(filtered, to: "packages.json")
}

try main()
