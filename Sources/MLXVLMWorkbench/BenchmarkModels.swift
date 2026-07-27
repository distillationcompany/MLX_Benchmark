import CryptoKit
import Foundation

enum BenchmarkScope: String, CaseIterable, Identifiable {
    case standardSuite
    case singleSample

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standardSuite: return "Standard Suite · 10"
        case .singleSample: return "Single Sample"
        }
    }
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }

    var systemImage: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.stars.fill"
        }
    }
}

struct StandardSample: Identifiable, Hashable {
    enum Kind: String, Codable {
        case image
        case spreadsheet

        var title: String {
            switch self {
            case .image: return "Test Image"
            case .spreadsheet: return "Test Spreadsheet"
            }
        }
    }

    let id: String
    let kind: Kind
    let displayName: String
    let detail: String
    let filename: String
    let previewFilename: String
    let prompt: String

    static let imagePrompt = """
    Read this work artifact using visible evidence only. Answer under five short headings: OBSERVED, TEXT, NUMBERS, RELATIONSHIPS, and UNCERTAIN. Use one compact line per heading and keep the entire answer under 90 words. Do not invent hidden context.
    """

    static let spreadsheetPrompt = """
    Read this spreadsheet dashboard preview using visible evidence only. Answer under five short headings: OBSERVED, TEXT, NUMBERS, RELATIONSHIPS, and UNCERTAIN. Use one compact line per heading and keep the entire answer under 90 words. Preserve metric names and values; do not invent missing cells.
    """

    static let images: [StandardSample] = [
        StandardSample(
            id: "image-block-puzzle",
            kind: .image,
            displayName: "Block Puzzle Gameplay",
            detail: "Game-state recognition",
            filename: "01-block-puzzle-gameplay.png",
            previewFilename: "01-block-puzzle-gameplay.png",
            prompt: imagePrompt
        ),
        StandardSample(
            id: "image-color-sort",
            kind: .image,
            displayName: "Color Sort Gameplay",
            detail: "Objects and spatial state",
            filename: "02-color-sort-gameplay.png",
            previewFilename: "02-color-sort-gameplay.png",
            prompt: imagePrompt
        ),
        StandardSample(
            id: "image-ua-chat",
            kind: .image,
            displayName: "UA Team Chat",
            detail: "Messages, metrics, and actions",
            filename: "03-ua-team-chat.png",
            previewFilename: "03-ua-team-chat.png",
            prompt: imagePrompt
        ),
        StandardSample(
            id: "image-creative-dashboard",
            kind: .image,
            displayName: "Creative Dashboard",
            detail: "Charts and performance KPIs",
            filename: "04-creative-performance-dashboard.png",
            previewFilename: "04-creative-performance-dashboard.png",
            prompt: imagePrompt
        ),
        StandardSample(
            id: "image-qa-chat",
            kind: .image,
            displayName: "QA Release Chat",
            detail: "Bug triage and ownership",
            filename: "05-qa-release-chat.png",
            previewFilename: "05-qa-release-chat.png",
            prompt: imagePrompt
        )
    ]

    static let spreadsheets: [StandardSample] = [
        StandardSample(
            id: "spreadsheet-block-puzzle",
            kind: .spreadsheet,
            displayName: "Block Puzzle UA 30D",
            detail: "Dashboard preview · XLSX",
            filename: "01-block-puzzle-ua-30d.xlsx",
            previewFilename: "01-block-puzzle-ua-30d-dashboard.png",
            prompt: spreadsheetPrompt
        ),
        StandardSample(
            id: "spreadsheet-color-sort",
            kind: .spreadsheet,
            displayName: "Color Sort UA 30D",
            detail: "Dashboard preview · XLSX",
            filename: "02-color-sort-ua-30d.xlsx",
            previewFilename: "02-color-sort-ua-30d-dashboard.png",
            prompt: spreadsheetPrompt
        ),
        StandardSample(
            id: "spreadsheet-word-puzzle",
            kind: .spreadsheet,
            displayName: "Word Puzzle UA 30D",
            detail: "Dashboard preview · XLSX",
            filename: "03-word-puzzle-ua-30d.xlsx",
            previewFilename: "03-word-puzzle-ua-30d-dashboard.png",
            prompt: spreadsheetPrompt
        ),
        StandardSample(
            id: "spreadsheet-merge-game",
            kind: .spreadsheet,
            displayName: "Merge Game UA 30D",
            detail: "Dashboard preview · XLSX",
            filename: "04-merge-game-ua-30d.xlsx",
            previewFilename: "04-merge-game-ua-30d-dashboard.png",
            prompt: spreadsheetPrompt
        ),
        StandardSample(
            id: "spreadsheet-number-puzzle",
            kind: .spreadsheet,
            displayName: "Number Puzzle UA 30D",
            detail: "Dashboard preview · XLSX",
            filename: "05-number-puzzle-ua-30d.xlsx",
            previewFilename: "05-number-puzzle-ua-30d-dashboard.png",
            prompt: spreadsheetPrompt
        )
    ]

    static let all = images + spreadsheets
}

struct VLMModel: Identifiable, Hashable {
    let id: String
    let family: String
    let displayName: String
    let detail: String
    let downloadSize: String
    let memoryTier: String
    let minimumMemoryGB: Int
    let recommendedMemoryGB: Int

    static let catalog: [VLMModel] = [
        VLMModel(
            id: "mlx-community/Qwen2-VL-2B-Instruct-4bit",
            family: "Qwen",
            displayName: "Qwen2-VL 2B",
            detail: "Fast baseline · 4-bit",
            downloadSize: "≈ 1.3 GB",
            memoryTier: "16 GB+",
            minimumMemoryGB: 16,
            recommendedMemoryGB: 16
        ),
        VLMModel(
            id: "mlx-community/Qwen2.5-VL-3B-Instruct-4bit",
            family: "Qwen",
            displayName: "Qwen2.5-VL 3B",
            detail: "Balanced default · 4-bit",
            downloadSize: "≈ 3.1 GB",
            memoryTier: "16 GB+",
            minimumMemoryGB: 16,
            recommendedMemoryGB: 16
        ),
        VLMModel(
            id: "mlx-community/Qwen2.5-VL-7B-Instruct-4bit",
            family: "Qwen",
            displayName: "Qwen2.5-VL 7B",
            detail: "Higher quality · 4-bit",
            downloadSize: "≈ 5.7 GB",
            memoryTier: "16 GB+",
            minimumMemoryGB: 16,
            recommendedMemoryGB: 24
        ),
        VLMModel(
            id: "mlx-community/Llama-3.2-11B-Vision-Instruct-4bit",
            family: "Llama",
            displayName: "Llama 3.2 Vision 11B",
            detail: "Large vision model · 4-bit",
            downloadSize: "≈ 6.1 GB",
            memoryTier: "16 GB+",
            minimumMemoryGB: 16,
            recommendedMemoryGB: 24
        ),
        VLMModel(
            id: "mlx-community/Qwen3-VL-30B-A3B-Instruct-4bit",
            family: "Qwen",
            displayName: "Qwen3-VL 30B-A3B",
            detail: "Efficient MoE · 4-bit",
            downloadSize: "≈ 18.3 GB",
            memoryTier: "32 GB+",
            minimumMemoryGB: 32,
            recommendedMemoryGB: 48
        ),
        VLMModel(
            id: "mlx-community/Qwen2.5-VL-32B-Instruct-4bit",
            family: "Qwen",
            displayName: "Qwen2.5-VL 32B",
            detail: "Dense high-quality model · 4-bit",
            downloadSize: "≈ 19.8 GB",
            memoryTier: "32 GB+",
            minimumMemoryGB: 32,
            recommendedMemoryGB: 48
        ),
        VLMModel(
            id: "mlx-community/Qwen3-VL-30B-A3B-Instruct-8bit",
            family: "Qwen",
            displayName: "Qwen3-VL 30B-A3B 8-bit",
            detail: "Higher precision MoE · 8-bit",
            downloadSize: "≈ 33.5 GB",
            memoryTier: "64 GB+",
            minimumMemoryGB: 64,
            recommendedMemoryGB: 64
        ),
        VLMModel(
            id: "mlx-community/Qwen2.5-VL-72B-Instruct-4bit",
            family: "Qwen",
            displayName: "Qwen2.5-VL 72B",
            detail: "Large dense vision model · 4-bit",
            downloadSize: "≈ 42.3 GB",
            memoryTier: "64–96 GB+",
            minimumMemoryGB: 64,
            recommendedMemoryGB: 96
        ),
        VLMModel(
            id: "mlx-community/Llama-3.2-90B-Vision-Instruct-4bit",
            family: "Llama",
            displayName: "Llama 3.2 Vision 90B",
            detail: "Largest Llama vision model · 4-bit",
            downloadSize: "≈ 49.9 GB",
            memoryTier: "64–96 GB+",
            minimumMemoryGB: 64,
            recommendedMemoryGB: 96
        ),
        VLMModel(
            id: "mlx-community/Qwen3-VL-235B-A22B-Thinking-3bit",
            family: "Qwen",
            displayName: "Qwen3-VL 235B-A22B Thinking",
            detail: "Frontier MoE reasoning · 3-bit",
            downloadSize: "≈ 104 GB",
            memoryTier: "128 GB+",
            minimumMemoryGB: 128,
            recommendedMemoryGB: 128
        ),
        VLMModel(
            id: "mlx-community/Qwen3-VL-235B-A22B-Instruct-4bit",
            family: "Qwen",
            displayName: "Qwen3-VL 235B-A22B",
            detail: "Frontier MoE quality · 4-bit",
            downloadSize: "≈ 133 GB",
            memoryTier: "192–256 GB+",
            minimumMemoryGB: 192,
            recommendedMemoryGB: 256
        )
    ]

    var menuTitle: String {
        "\(displayName) · \(memoryTier)"
    }
}

struct BenchmarkRun: Codable, Identifiable {
    let index: Int
    let durationSeconds: Double
    let timeToFirstTokenSeconds: Double
    let promptTokens: Int
    let generationTokens: Int
    let promptTokensPerSecond: Double
    let generationTokensPerSecond: Double
    let peakMemoryGB: Double
    let output: String

    var id: Int { index }

    enum CodingKeys: String, CodingKey {
        case index
        case durationSeconds = "duration_seconds"
        case timeToFirstTokenSeconds = "time_to_first_token_seconds"
        case promptTokens = "prompt_tokens"
        case generationTokens = "generation_tokens"
        case promptTokensPerSecond = "prompt_tokens_per_second"
        case generationTokensPerSecond = "generation_tokens_per_second"
        case peakMemoryGB = "peak_memory_gb"
        case output
    }
}

struct BenchmarkResult: Codable {
    let schemaVersion: Int
    let timestamp: String
    let modelID: String
    let modelLoadSeconds: Double
    let modelLoadReused: Bool?
    let suiteItemIndex: Int?
    let suiteItemCount: Int?
    let warmupEnabled: Bool
    let requestedRuns: Int
    let maxTokens: Int
    let prompt: String
    let imagePath: String
    let input: InputResult?
    let system: SystemResult
    let averages: AverageResult
    let score: ScoreResult?
    let runs: [BenchmarkRun]

    struct InputResult: Codable {
        let kind: StandardSample.Kind
        let label: String
        let sourcePath: String
        let previewPath: String
        let sourceSHA256: String
        let previewSHA256: String

        enum CodingKeys: String, CodingKey {
            case kind
            case label
            case sourcePath = "source_path"
            case previewPath = "preview_path"
            case sourceSHA256 = "source_sha256"
            case previewSHA256 = "preview_sha256"
        }
    }

    struct SystemResult: Codable {
        let chip: String
        let macOS: String
        let physicalMemoryGB: Double
        let python: String
        let mlxVersion: String
        let mlxVLMVersion: String

        enum CodingKeys: String, CodingKey {
            case chip
            case macOS = "macos"
            case physicalMemoryGB = "physical_memory_gb"
            case python
            case mlxVersion = "mlx_version"
            case mlxVLMVersion = "mlx_vlm_version"
        }
    }

    struct AverageResult: Codable {
        let durationSeconds: Double
        let timeToFirstTokenSeconds: Double
        let promptTokensPerSecond: Double
        let generationTokensPerSecond: Double
        let peakMemoryGB: Double

        enum CodingKeys: String, CodingKey {
            case durationSeconds = "duration_seconds"
            case timeToFirstTokenSeconds = "time_to_first_token_seconds"
            case promptTokensPerSecond = "prompt_tokens_per_second"
            case generationTokensPerSecond = "generation_tokens_per_second"
            case peakMemoryGB = "peak_memory_gb"
        }
    }

    struct ScoreResult: Codable {
        let name: String
        let version: String
        let total: Double
        let prefillComponent: Double
        let decodeComponent: Double
        let timeToFirstTokenComponent: Double
        let stabilityComponent: Double
        let decodeCoefficientOfVariation: Double
        let profileID: String
        let imageSHA256: String
        let promptSHA256: String
        let leaderboardEligible: Bool
        let comparisonNote: String

        enum CodingKeys: String, CodingKey {
            case name
            case version
            case total
            case prefillComponent = "prefill_component"
            case decodeComponent = "decode_component"
            case timeToFirstTokenComponent = "ttft_component"
            case stabilityComponent = "stability_component"
            case decodeCoefficientOfVariation = "decode_coefficient_of_variation"
            case profileID = "profile_id"
            case imageSHA256 = "image_sha256"
            case promptSHA256 = "prompt_sha256"
            case leaderboardEligible = "leaderboard_eligible"
            case comparisonNote = "comparison_note"
        }
    }

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case timestamp
        case modelID = "model_id"
        case modelLoadSeconds = "model_load_seconds"
        case modelLoadReused = "model_load_reused"
        case suiteItemIndex = "suite_item_index"
        case suiteItemCount = "suite_item_count"
        case warmupEnabled = "warmup_enabled"
        case requestedRuns = "requested_runs"
        case maxTokens = "max_tokens"
        case prompt
        case imagePath = "image_path"
        case input
        case system
        case averages
        case score
        case runs
    }
}

struct BenchmarkSuiteResult: Codable {
    let schemaVersion: Int
    let timestamp: String
    let modelID: String
    let profileID: String
    let aggregateScore: Double
    let imageScore: Double?
    let spreadsheetScore: Double?
    let sampleCount: Int
    let totalMeasuredPasses: Int
    let totalElapsedSeconds: Double
    let persistentModelSession: Bool
    let modelLoadCount: Int
    let modelReuseCount: Int
    let leaderboardEligible: Bool
    let comparisonNote: String
    let results: [BenchmarkResult]

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case timestamp
        case modelID = "model_id"
        case profileID = "profile_id"
        case aggregateScore = "aggregate_score"
        case imageScore = "image_score"
        case spreadsheetScore = "spreadsheet_score"
        case sampleCount = "sample_count"
        case totalMeasuredPasses = "total_measured_passes"
        case totalElapsedSeconds = "total_elapsed_seconds"
        case persistentModelSession = "persistent_model_session"
        case modelLoadCount = "model_load_count"
        case modelReuseCount = "model_reuse_count"
        case leaderboardEligible = "leaderboard_eligible"
        case comparisonNote = "comparison_note"
        case results
    }

    static func make(
        results: [BenchmarkResult],
        modelID: String,
        timestamp: String = ISO8601DateFormatter().string(from: Date())
    ) -> BenchmarkSuiteResult {
        let scoredResults = results.compactMap { result -> (BenchmarkResult, Double)? in
            guard let score = result.score?.total else { return nil }
            return (result, score)
        }
        let allScores = scoredResults.map(\.1)
        let imageScores = scoredResults.compactMap {
            $0.0.input?.kind == .image ? $0.1 : nil
        }
        let spreadsheetScores = scoredResults.compactMap {
            $0.0.input?.kind == .spreadsheet ? $0.1 : nil
        }
        let persistentModelSession = results.count == StandardSample.all.count
            && results.first?.modelLoadReused == false
            && results.dropFirst().allSatisfy { $0.modelLoadReused == true }
        let modelLoadCount = persistentModelSession
            ? 1
            : results.filter { $0.modelLoadSeconds > 0 }.count
        let modelReuseCount = persistentModelSession ? max(results.count - 1, 0) : 0
        let componentProfiles = results.compactMap(\.score?.profileID).joined(separator: "|")
        let suiteProtocol = persistentModelSession
            ? "suite-1.1-persistent-model"
            : "suite-1.0-multi-process"
        let profileMaterial = "\(suiteProtocol)|\(modelID)|\(componentProfiles)"
        let digest = SHA256.hash(data: Data(profileMaterial.utf8))
        let profileID = digest.prefix(8).map { String(format: "%02x", $0) }.joined()
        let elapsed = results.reduce(0.0) { partial, result in
            partial
                + result.modelLoadSeconds
                + result.averages.durationSeconds * Double(result.requestedRuns)
        }

        return BenchmarkSuiteResult(
            schemaVersion: 2,
            timestamp: timestamp,
            modelID: modelID,
            profileID: profileID,
            aggregateScore: roundedMean(allScores),
            imageScore: imageScores.isEmpty ? nil : roundedMean(imageScores),
            spreadsheetScore: spreadsheetScores.isEmpty ? nil : roundedMean(spreadsheetScores),
            sampleCount: results.count,
            totalMeasuredPasses: results.reduce(0) { $0 + $1.requestedRuns },
            totalElapsedSeconds: elapsed,
            persistentModelSession: persistentModelSession,
            modelLoadCount: modelLoadCount,
            modelReuseCount: modelReuseCount,
            leaderboardEligible: results.count == StandardSample.all.count
                && results.allSatisfy { $0.score?.leaderboardEligible == true },
            comparisonNote: (
                "Compare devices only when the Suite Profile ID matches. "
                    + "The suite score is the arithmetic mean of all 10 fixed sample scores. "
                    + "Version 1.6 uses one persistent model load for the complete suite."
            ),
            results: results
        )
    }

    private static func roundedMean(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let value = values.reduce(0, +) / Double(values.count)
        return (value * 100).rounded() / 100
    }
}

enum ModelCacheInspector {
    private static let cachedExtensions: Set<String> = [
        "json", "safetensors", "py", "model", "tiktoken", "txt", "jinja"
    ]

    static func completeSnapshot(for modelID: String, in modelDirectory: URL) -> URL? {
        let repositoryDirectory = modelDirectory
            .appendingPathComponent("hub", isDirectory: true)
            .appendingPathComponent("models--\(modelID.replacingOccurrences(of: "/", with: "--"))", isDirectory: true)
        let snapshotsDirectory = repositoryDirectory.appendingPathComponent("snapshots", isDirectory: true)

        var candidates: [URL] = []
        let mainReference = repositoryDirectory.appendingPathComponent("refs/main")
        if let revision = try? String(contentsOf: mainReference, encoding: .utf8)
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !revision.isEmpty {
            candidates.append(snapshotsDirectory.appendingPathComponent(revision, isDirectory: true))
        }

        if let snapshots = try? FileManager.default.contentsOfDirectory(
            at: snapshotsDirectory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) {
            candidates.append(contentsOf: snapshots)
        }

        for snapshot in candidates {
            if isComplete(snapshot: snapshot, repositoryDirectory: repositoryDirectory) {
                return snapshot
            }
        }
        return nil
    }

    private static func isComplete(snapshot: URL, repositoryDirectory: URL) -> Bool {
        let manager = FileManager.default
        guard manager.fileExists(atPath: snapshot.appendingPathComponent("config.json").path) else {
            return false
        }

        let revision = snapshot.lastPathComponent
        let treeURL = repositoryDirectory
            .appendingPathComponent("trees", isDirectory: true)
            .appendingPathComponent("\(revision).json")
        if let data = try? Data(contentsOf: treeURL),
           let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let files = object["files"] as? [String: Any] {
            let required = files.keys.filter {
                cachedExtensions.contains(URL(fileURLWithPath: $0).pathExtension.lowercased())
            }
            let includesWeights = required.contains { $0.hasSuffix(".safetensors") }
            return includesWeights && required.allSatisfy {
                manager.fileExists(atPath: snapshot.appendingPathComponent($0).path)
            }
        }

        let indexURL = snapshot.appendingPathComponent("model.safetensors.index.json")
        if let data = try? Data(contentsOf: indexURL),
           let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let weightMap = object["weight_map"] as? [String: String] {
            let files = Set(weightMap.values)
            return !files.isEmpty && files.allSatisfy {
                manager.fileExists(atPath: snapshot.appendingPathComponent($0).path)
            }
        }

        let weights = (try? manager.contentsOfDirectory(
            at: snapshot,
            includingPropertiesForKeys: nil
        ))?.filter { $0.pathExtension == "safetensors" } ?? []
        return !weights.isEmpty
    }
}

enum EngineState: Equatable {
    case checking
    case notPrepared
    case preparing(String)
    case ready
    case failed(String)

    var title: String {
        switch self {
        case .checking: return "Checking Engine"
        case .notPrepared: return "Engine Setup Required"
        case .preparing: return "Preparing Engine"
        case .ready: return "Engine Ready"
        case .failed: return "Engine Needs Attention"
        }
    }
}
