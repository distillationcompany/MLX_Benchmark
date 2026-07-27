import XCTest
@testable import MLXVLMWorkbench

final class BenchmarkModelsTests: XCTestCase {
    func testBackendResultSchemaDecodes() throws {
        let json = """
        {
          "schema_version": 4,
          "timestamp": "2026-07-26T09:02:43+00:00",
          "model_id": "mlx-community/Qwen2-VL-2B-Instruct-4bit",
          "model_load_seconds": 1.25,
          "model_load_reused": false,
          "suite_item_index": 1,
          "suite_item_count": 10,
          "warmup_enabled": true,
          "requested_runs": 1,
          "max_tokens": 8,
          "prompt": "Describe this image.",
          "image_path": "/tmp/image.png",
          "input": {
            "kind": "spreadsheet",
            "label": "Block Puzzle UA 30D",
            "source_path": "/tmp/source.xlsx",
            "preview_path": "/tmp/image.png",
            "source_sha256": "sourcehash",
            "preview_sha256": "imagehash"
          },
          "system": {
            "chip": "arm64",
            "macos": "14.0",
            "physical_memory_gb": 16.0,
            "python": "3.12.13",
            "mlx_version": "0.32.0",
            "mlx_vlm_version": "0.6.3"
          },
          "averages": {
            "duration_seconds": 1.0,
            "time_to_first_token_seconds": 0.5,
            "prompt_tokens_per_second": 100.0,
            "generation_tokens_per_second": 25.0,
            "peak_memory_gb": 2.0
          },
          "score": {
            "name": "MLX Work Index",
            "version": "1.1",
            "total": 88.5,
            "prefill_component": 20.0,
            "decode_component": 50.0,
            "ttft_component": 200.0,
            "stability_component": 100.0,
            "decode_coefficient_of_variation": 0.0,
            "profile_id": "0123456789abcdef",
            "image_sha256": "imagehash",
            "prompt_sha256": "prompthash",
            "leaderboard_eligible": true,
            "comparison_note": "Compare only matching profiles."
          },
          "runs": [{
            "index": 1,
            "duration_seconds": 1.0,
            "time_to_first_token_seconds": 0.5,
            "prompt_tokens": 64,
            "generation_tokens": 8,
            "prompt_tokens_per_second": 100.0,
            "generation_tokens_per_second": 25.0,
            "peak_memory_gb": 2.0,
            "output": "A test image."
          }]
        }
        """

        let result = try JSONDecoder().decode(BenchmarkResult.self, from: Data(json.utf8))
        XCTAssertEqual(result.schemaVersion, 4)
        XCTAssertEqual(result.modelLoadReused, false)
        XCTAssertEqual(result.suiteItemIndex, 1)
        XCTAssertEqual(result.input?.kind, .spreadsheet)
        XCTAssertEqual(result.input?.sourceSHA256, "sourcehash")
        XCTAssertEqual(result.system.chip, "arm64")
        XCTAssertEqual(result.runs.first?.generationTokens, 8)
        XCTAssertEqual(result.averages.peakMemoryGB, 2.0)
        XCTAssertEqual(result.score?.total, 88.5)
        XCTAssertEqual(result.score?.profileID, "0123456789abcdef")

        let reusedJSON = json
            .replacingOccurrences(of: "\"model_load_seconds\": 1.25", with: "\"model_load_seconds\": 0.0")
            .replacingOccurrences(of: "\"model_load_reused\": false", with: "\"model_load_reused\": true")
            .replacingOccurrences(of: "\"suite_item_index\": 1", with: "\"suite_item_index\": 2")
        let reusedResult = try JSONDecoder().decode(
            BenchmarkResult.self,
            from: Data(reusedJSON.utf8)
        )
        let suite = BenchmarkSuiteResult.make(
            results: [result] + Array(repeating: reusedResult, count: 9),
            modelID: result.modelID,
            timestamp: "2026-07-26T10:00:00Z"
        )
        XCTAssertEqual(suite.schemaVersion, 2)
        XCTAssertEqual(suite.sampleCount, 10)
        XCTAssertEqual(suite.totalMeasuredPasses, 10)
        XCTAssertEqual(suite.aggregateScore, 88.5)
        XCTAssertEqual(suite.spreadsheetScore, 88.5)
        XCTAssertNil(suite.imageScore)
        XCTAssertTrue(suite.leaderboardEligible)
        XCTAssertTrue(suite.persistentModelSession)
        XCTAssertEqual(suite.modelLoadCount, 1)
        XCTAssertEqual(suite.modelReuseCount, 9)
        XCTAssertEqual(suite.profileID.count, 16)
    }

    func testStandardSampleSuiteHasFiveImagesAndFiveSpreadsheets() {
        XCTAssertEqual(StandardSample.images.count, 5)
        XCTAssertEqual(StandardSample.spreadsheets.count, 5)
        XCTAssertEqual(StandardSample.all.count, 10)
        XCTAssertEqual(Set(StandardSample.all.map(\.id)).count, 10)
        XCTAssertEqual(Set(StandardSample.all.map(\.filename)).count, 10)
        XCTAssertTrue(StandardSample.images.allSatisfy { $0.kind == .image })
        XCTAssertTrue(StandardSample.spreadsheets.allSatisfy {
            $0.kind == .spreadsheet
                && $0.filename.hasSuffix(".xlsx")
                && $0.previewFilename.hasSuffix(".png")
        })
    }

    func testDefaultScopeAndAppearanceOptions() {
        XCTAssertEqual(BenchmarkScope.standardSuite.title, "Standard Suite · 10")
        XCTAssertEqual(AppAppearance.allCases, [.system, .light, .dark])
        XCTAssertEqual(AppAppearance.system.systemImage, "circle.lefthalf.filled")
    }

    func testCatalogContainsBothRequestedFamilies() {
        XCTAssertTrue(VLMModel.catalog.contains { $0.family == "Qwen" })
        XCTAssertTrue(VLMModel.catalog.contains { $0.family == "Llama" })
        XCTAssertEqual(Set(VLMModel.catalog.map(\.id)).count, VLMModel.catalog.count)
        XCTAssertEqual(VLMModel.catalog.count, 11)
        XCTAssertTrue(VLMModel.catalog.contains { $0.recommendedMemoryGB == 128 })
        XCTAssertTrue(VLMModel.catalog.contains { $0.recommendedMemoryGB == 256 })
        XCTAssertTrue(VLMModel.catalog.allSatisfy { $0.minimumMemoryGB <= $0.recommendedMemoryGB })
    }

    func testModelCacheInspectorRequiresEveryCachedModelFile() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let modelID = "mlx-community/Test-VLM-4bit"
        let revision = "abc123"
        let repository = root
            .appendingPathComponent("hub/models--mlx-community--Test-VLM-4bit", isDirectory: true)
        let snapshot = repository.appendingPathComponent("snapshots/\(revision)", isDirectory: true)
        let trees = repository.appendingPathComponent("trees", isDirectory: true)
        let refs = repository.appendingPathComponent("refs", isDirectory: true)
        try FileManager.default.createDirectory(at: snapshot, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: trees, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: refs, withIntermediateDirectories: true)
        try Data(revision.utf8).write(to: refs.appendingPathComponent("main"))
        try Data("{}".utf8).write(to: snapshot.appendingPathComponent("config.json"))
        try Data(
            """
            {"format_version":1,"files":{"config.json":{"size":2},"model.safetensors":{"size":4}}}
            """.utf8
        ).write(to: trees.appendingPathComponent("\(revision).json"))

        XCTAssertNil(ModelCacheInspector.completeSnapshot(for: modelID, in: root))

        try Data("test".utf8).write(to: snapshot.appendingPathComponent("model.safetensors"))
        XCTAssertEqual(
            ModelCacheInspector.completeSnapshot(for: modelID, in: root)?.path,
            snapshot.path
        )
    }
}
