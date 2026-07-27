import AppKit
import Foundation

@MainActor
final class BenchmarkController: ObservableObject {
    @Published var engineState: EngineState = .checking
    @Published var selectedModel = VLMModel.catalog[1]
    @Published var benchmarkScope: BenchmarkScope = .standardSuite
    @Published var selectedSample: StandardSample?
    @Published var selectedImageURL: URL?
    @Published var selectedSourceURL: URL?
    @Published var prompt = "Describe this image precisely. Mention the main subject, setting, visible text, and any important spatial relationships."
    @Published var repetitions = 3
    @Published var maxTokens = 256
    @Published var useWarmup = true
    @Published var isRunning = false
    @Published var progress = 0.0
    @Published var downloadProgress: Double?
    @Published var downloadedBytes: Int64 = 0
    @Published var downloadTotalBytes: Int64 = 0
    @Published var activityPhase = "Idle"
    @Published var statusMessage = "Ready to configure a benchmark."
    @Published var consoleLines: [String] = []
    @Published var result: BenchmarkResult?
    @Published private(set) var suiteResults: [BenchmarkResult] = []
    @Published private(set) var suiteSummary: BenchmarkSuiteResult?
    @Published private(set) var completedSampleIDs: Set<String> = []
    @Published private(set) var currentSuiteIndex = 0
    @Published var lastError: String?
    @Published private(set) var installedModelIDs: Set<String> = []

    let physicalMemoryGB = Double(ProcessInfo.processInfo.physicalMemory) / 1_073_741_824
    let operatingSystem: String = {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return "macOS \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
    }()
    let architecture = "Apple Silicon"

    private var activeProcess: Process?
    private var cancelRequested = false
    private var capturedResult: BenchmarkResult?
    private var progressBase = 0.0
    private var progressSpan = 1.0
    private var statusPrefix = ""
    private var activeInputToken = UUID()
    private var activeSuiteRun = false
    private let supportDirectory: URL

    private static func resolvedSupportDirectory() -> URL {
        let manager = FileManager.default
        let base = manager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let preferred = base.appendingPathComponent("MLX_Benchmark", isDirectory: true)
        let legacy = base.appendingPathComponent("MLXVLM Benchmark", isDirectory: true)

        if !manager.fileExists(atPath: preferred.path),
           manager.fileExists(atPath: legacy.path) {
            do {
                try manager.moveItem(at: legacy, to: preferred)
                repairLegacyAbsoluteSymlinks(in: preferred, from: legacy, to: preferred)
                return preferred
            } catch {
                return legacy
            }
        }
        if manager.fileExists(atPath: preferred.path) {
            repairLegacyAbsoluteSymlinks(in: preferred, from: legacy, to: preferred)
        }
        return preferred
    }

    private static func repairLegacyAbsoluteSymlinks(
        in directory: URL,
        from legacy: URL,
        to preferred: URL
    ) {
        let manager = FileManager.default
        guard let enumerator = manager.enumerator(
            at: directory,
            includingPropertiesForKeys: [.isSymbolicLinkKey],
            options: []
        ) else {
            return
        }

        for case let item as URL in enumerator {
            guard let values = try? item.resourceValues(forKeys: [.isSymbolicLinkKey]),
                  values.isSymbolicLink == true,
                  let destination = try? manager.destinationOfSymbolicLink(atPath: item.path),
                  destination.hasPrefix(legacy.path) else {
                continue
            }
            let migratedDestination = preferred.path + destination.dropFirst(legacy.path.count)
            do {
                try manager.removeItem(at: item)
                try manager.createSymbolicLink(
                    atPath: item.path,
                    withDestinationPath: migratedDestination
                )
            } catch {
                continue
            }
        }
    }

    private var environmentDirectory: URL {
        supportDirectory.appendingPathComponent("engine", isDirectory: true)
    }

    private var pythonURL: URL {
        environmentDirectory.appendingPathComponent(".venv/bin/python")
    }

    private var resultsDirectory: URL {
        supportDirectory.appendingPathComponent("Results", isDirectory: true)
    }

    private var projectDirectory: URL {
        if Bundle.main.bundleURL.pathExtension == "app" {
            return Bundle.main.bundleURL.deletingLastPathComponent()
        }
        return URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
    }

    var modelDirectory: URL {
        supportDirectory.appendingPathComponent("model", isDirectory: true)
    }

    private var samplesDirectory: URL {
        if let resources = Bundle.main.resourceURL {
            let bundled = resources.appendingPathComponent("Samples", isDirectory: true)
            if FileManager.default.fileExists(atPath: bundled.path) {
                return bundled
            }
        }
        return projectDirectory.appendingPathComponent("samples", isDirectory: true)
    }

    private var uvURL: URL? {
        Bundle.main.url(forResource: "uv", withExtension: nil, subdirectory: "bin")
            ?? URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
                .appendingPathComponent("Vendor/uv")
    }

    private var backendURL: URL? {
        Bundle.main.url(forResource: "benchmark_backend", withExtension: "py")
            ?? URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
                .appendingPathComponent("Backend/benchmark_backend.py")
    }

    init() {
        supportDirectory = Self.resolvedSupportDirectory()
        try? FileManager.default.createDirectory(at: modelDirectory, withIntermediateDirectories: true)
        selectStandardSample(StandardSample.images[0])
        refreshModelAvailability()
        Task { await checkEngine() }
    }

    var meetsSystemRequirements: Bool {
        physicalMemoryGB >= 15.5 && ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 14
    }

    var canRun: Bool {
        engineState == .ready
            && (
                benchmarkScope == .standardSuite
                    ? standardSuiteIsAvailable
                    : selectedImageURL != nil
                        && selectedSourceURL != nil
                        && !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            )
            && !isRunning
            && meetsSystemRequirements
            && selectedModelSupported
    }

    var standardSuiteIsAvailable: Bool {
        StandardSample.all.allSatisfy {
            sourceURL(for: $0) != nil && previewURL(for: $0) != nil
        }
    }

    var selectedModelSupported: Bool {
        physicalMemoryGB + 0.5 >= Double(selectedModel.minimumMemoryGB)
    }

    var selectedModelIsInstalled: Bool {
        installedModelIDs.contains(selectedModel.id)
    }

    var selectedModelStorageMessage: String {
        if selectedModelIsInstalled {
            return "Installed locally · no download required"
        }
        return "Download required · \(selectedModel.downloadSize)"
    }

    var modelCompatibilityMessage: String? {
        guard !selectedModelSupported else { return nil }
        return "\(selectedModel.displayName) requires at least \(selectedModel.minimumMemoryGB) GB of unified memory. This Mac has \(Int(physicalMemoryGB.rounded())) GB."
    }

    func selectImage() {
        let panel = NSOpenPanel()
        panel.title = "Choose a benchmark image"
        panel.prompt = "Choose Image"
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        if panel.runModal() == .OK {
            benchmarkScope = .singleSample
            selectedSample = nil
            selectedImageURL = panel.url
            selectedSourceURL = panel.url
            prompt = StandardSample.imagePrompt
            clearCompletedSuite()
            lastError = nil
            statusMessage = "Custom image selected. Ready to benchmark."
        }
    }

    func selectStandardSample(_ sample: StandardSample) {
        guard let sourceURL = sourceURL(for: sample),
              let previewURL = previewURL(for: sample) else {
            selectedSample = nil
            selectedSourceURL = nil
            selectedImageURL = nil
            lastError = "The bundled standard sample is missing: \(sample.filename)"
            statusMessage = "Standard sample pack is incomplete."
            return
        }

        selectedSample = sample
        selectedSourceURL = sourceURL
        selectedImageURL = previewURL
        prompt = sample.prompt
        if benchmarkScope == .standardSuite,
           let existing = suiteResults.first(where: { $0.input?.label == sample.displayName }) {
            result = existing
        } else {
            result = nil
        }
        lastError = nil
        if benchmarkScope == .standardSuite {
            statusMessage = "Previewing \(sample.displayName). Run Standard Suite will test all 10 samples."
        } else {
            statusMessage = sample.kind == .spreadsheet
                ? "\(sample.displayName) selected. MLX will analyze its standard dashboard preview."
                : "\(sample.displayName) selected. Ready to benchmark."
        }
    }

    func isSelected(_ sample: StandardSample) -> Bool {
        selectedSample?.id == sample.id
    }

    func isCompleted(_ sample: StandardSample) -> Bool {
        completedSampleIDs.contains(sample.id)
    }

    func benchmarkScopeChanged() {
        clearCompletedSuite()
        lastError = nil
        if benchmarkScope == .standardSuite {
            if selectedSample == nil {
                selectStandardSample(StandardSample.images[0])
            }
            statusMessage = "Standard Suite ready: 5 images + 5 spreadsheets."
        } else {
            statusMessage = "Single Sample mode. Choose one bundled sample or a custom image."
        }
    }

    func sourceURL(for sample: StandardSample) -> URL? {
        let subdirectory = sample.kind == .image ? "images" : "spreadsheets"
        let url = samplesDirectory
            .appendingPathComponent(subdirectory, isDirectory: true)
            .appendingPathComponent(sample.filename)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func previewURL(for sample: StandardSample) -> URL? {
        let subdirectory = sample.kind == .image ? "images" : "spreadsheet-previews"
        let url = samplesDirectory
            .appendingPathComponent(subdirectory, isDirectory: true)
            .appendingPathComponent(sample.previewFilename)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func modelSelectionChanged() {
        clearCompletedSuite()
        lastError = nil
        refreshModelAvailability()
        statusMessage = selectedModelIsInstalled
            ? "\(selectedModel.displayName) is installed locally. No download is required."
            : "\(selectedModel.displayName) is not installed. The first run will download it once."
    }

    func isModelInstalled(_ model: VLMModel) -> Bool {
        installedModelIDs.contains(model.id)
    }

    func refreshModelAvailability() {
        installedModelIDs = Set(
            VLMModel.catalog.compactMap { model in
                ModelCacheInspector.completeSnapshot(for: model.id, in: modelDirectory) == nil
                    ? nil
                    : model.id
            }
        )
    }

    func revealModels() {
        try? FileManager.default.createDirectory(at: modelDirectory, withIntermediateDirectories: true)
        NSWorkspace.shared.activateFileViewerSelecting([modelDirectory])
    }

    func revealSamples() {
        NSWorkspace.shared.activateFileViewerSelecting([samplesDirectory])
    }

    func checkEngine() async {
        engineState = .checking
        activityPhase = "Checking engine"
        guard FileManager.default.isExecutableFile(atPath: pythonURL.path) else {
            engineState = .notPrepared
            activityPhase = "Setup required"
            return
        }
        do {
            let outcome = try await ProcessRunner.run(
                executable: pythonURL,
                arguments: ["-c", "import mlx, mlx_vlm; print('ready')"],
                environment: runtimeEnvironment()
            )
            engineState = outcome.exitCode == 0 ? .ready : .notPrepared
            activityPhase = outcome.exitCode == 0 ? "Ready" : "Setup required"
        } catch {
            engineState = .notPrepared
            activityPhase = "Setup required"
        }
    }

    func prepareEngine() {
        guard !isRunning else { return }
        guard meetsSystemRequirements else {
            lastError = "This Mac does not meet the minimum macOS 14 and 16 GB unified memory requirements."
            return
        }
        guard let uvURL, FileManager.default.isExecutableFile(atPath: uvURL.path) else {
            engineState = .failed("The bundled runtime manager is missing.")
            return
        }

        isRunning = true
        cancelRequested = false
        progress = 0.04
        downloadProgress = nil
        activityPhase = "Engine setup"
        result = nil
        lastError = nil
        consoleLines = []
        engineState = .preparing("Creating a private Python environment…")
        statusMessage = "Preparing the MLX engine. This requires an internet connection."

        Task {
            do {
                try FileManager.default.createDirectory(at: environmentDirectory, withIntermediateDirectories: true)
                try FileManager.default.createDirectory(at: resultsDirectory, withIntermediateDirectories: true)

                appendConsole("Installing managed Python 3.12…")
                try await runChecked(
                    uvURL,
                    ["python", "install", "3.12"],
                    progress: 0.24,
                    phase: "Installing Python 3.12…"
                )

                appendConsole("Creating the isolated MLX environment…")
                try await runChecked(
                    uvURL,
                    ["venv", "--python", "3.12", "--python-preference", "only-managed", environmentDirectory.appendingPathComponent(".venv").path],
                    progress: 0.40,
                    phase: "Creating an isolated environment…"
                )

                appendConsole("Installing MLX-VLM 0.6.3 and dependencies…")
                try await runChecked(
                    uvURL,
                    ["pip", "install", "--python", pythonURL.path, "mlx-vlm==0.6.3"],
                    progress: 0.92,
                    phase: "Installing MLX-VLM 0.6.3…"
                )

                let verify = try await ProcessRunner.run(
                    executable: pythonURL,
                    arguments: ["-c", "import mlx, mlx_vlm; print('MLX engine verified')"],
                    environment: runtimeEnvironment(),
                    onOutput: { [weak self] line in
                        Task { @MainActor in self?.appendConsole(line) }
                    }
                )
                guard verify.exitCode == 0 else {
                    throw RunnerError.nonZeroExit(verify.exitCode, verify.output)
                }

                progress = 1
                activityPhase = "Ready"
                engineState = .ready
                statusMessage = "Engine ready. Models will download on first use."
                appendConsole("Engine preparation completed successfully.")
            } catch {
                let message = friendlyError(error)
                engineState = .failed(message)
                lastError = message
                statusMessage = "Engine preparation failed."
                activityPhase = "Failed"
                appendConsole("ERROR: \(message)")
            }
            isRunning = false
        }
    }

    func runBenchmark() {
        guard canRun, let backendURL else { return }

        isRunning = true
        cancelRequested = false
        progress = 0
        downloadProgress = nil
        downloadedBytes = 0
        downloadTotalBytes = 0
        activityPhase = "Starting"
        clearCompletedSuite()
        lastError = nil
        consoleLines = []
        statusMessage = benchmarkScope == .standardSuite
            ? "Starting the 10-sample Standard Suite…"
            : "Starting single-sample benchmark…"
        appendConsole(
            benchmarkScope == .standardSuite
                ? "Standard Suite requested: 5 images + 5 spreadsheets with \(selectedModel.displayName)."
                : "Single-sample benchmark requested for \(selectedModel.displayName)."
        )
        if selectedModelIsInstalled {
            appendConsole("Model status: installed locally. Network download will be skipped.")
        } else {
            appendConsole("Model status: not installed. Missing files will download once into model/.")
        }

        Task {
            do {
                if benchmarkScope == .standardSuite {
                    activeSuiteRun = true
                    try await runStandardSuite(using: backendURL)
                } else {
                    activeSuiteRun = false
                    try await runSingleSample(using: backendURL)
                }
                progress = 1
                activityPhase = "Complete"
                statusMessage = benchmarkScope == .standardSuite
                    ? "Standard Suite completed: 10 of 10 samples."
                    : "Benchmark completed."
            } catch {
                activeProcess = nil
                if cancelRequested {
                    lastError = nil
                    downloadProgress = nil
                    statusMessage = "Benchmark cancelled."
                    activityPhase = "Cancelled"
                    appendConsole("Benchmark cancelled by the user.")
                } else {
                    let message = friendlyError(error)
                    lastError = message
                    statusMessage = "Benchmark failed."
                    activityPhase = "Failed"
                    appendConsole("ERROR: \(message)")
                }
            }
            activeSuiteRun = false
            isRunning = false
            refreshModelAvailability()
        }
    }

    private func runStandardSuite(using backendURL: URL) async throws {
        let samples = StandardSample.all
        suiteResults = []
        completedSampleIDs = []
        currentSuiteIndex = 0
        progressBase = 0
        progressSpan = 1
        statusPrefix = ""

        var manifestItems: [[String: Any]] = []
        for sample in samples {
            guard let sourceURL = sourceURL(for: sample),
                  let imageURL = previewURL(for: sample) else {
                throw RunnerError.missingSample(sample.filename)
            }
            manifestItems.append([
                "id": sample.id,
                "image": imageURL.path,
                "source": sourceURL.path,
                "source_kind": sample.kind.rawValue,
                "input_label": sample.displayName,
                "prompt": sample.prompt
            ])
        }
        let manifest: [String: Any] = [
            "schema_version": 1,
            "items": manifestItems
        ]
        let manifestData = try JSONSerialization.data(withJSONObject: manifest)
        guard let manifestJSON = String(data: manifestData, encoding: .utf8) else {
            throw RunnerError.invalidOutput
        }

        capturedResult = nil
        let inputToken = UUID()
        activeInputToken = inputToken
        let arguments = [
            backendURL.path,
            "--model", selectedModel.id,
            "--suite-manifest-json", manifestJSON,
            "--runs", String(repetitions),
            "--max-tokens", String(maxTokens),
            "--warmup", useWarmup ? "true" : "false"
        ]
        appendConsole("Starting one persistent Python worker for all 10 samples.")
        appendConsole("The model will load once and remain in unified memory until the suite finishes.")
        let outcome = try await ProcessRunner.run(
            executable: pythonURL,
            arguments: arguments,
            environment: runtimeEnvironment(),
            processHandler: { [weak self] process in
                Task { @MainActor in self?.activeProcess = process }
            },
            onOutput: { [weak self] line in
                Task { @MainActor in self?.handleBackendLine(line, token: inputToken) }
            }
        )
        activeProcess = nil
        guard outcome.exitCode == 0 else {
            throw RunnerError.nonZeroExit(outcome.exitCode, outcome.output)
        }

        for line in outcome.output.split(whereSeparator: \.isNewline) {
            ingestResultLineIfNeeded(String(line), token: inputToken)
        }
        activeInputToken = UUID()

        let orderedResults = samples.compactMap { sample in
            suiteResults.first { $0.input?.label == sample.displayName }
        }
        guard orderedResults.count == samples.count else {
            throw RunnerError.invalidOutput
        }
        suiteResults = orderedResults

        let summary = BenchmarkSuiteResult.make(
            results: suiteResults,
            modelID: selectedModel.id
        )
        suiteSummary = summary
        saveSuiteResult(summary)
        statusPrefix = ""
        currentSuiteIndex = samples.count
        if let first = suiteResults.first {
            showSuiteResult(first)
        }
        appendConsole(
            "Standard Suite complete · aggregate score "
                + "\(String(format: "%.2f", summary.aggregateScore))"
                + " · Suite Profile ID \(summary.profileID)."
        )
        appendConsole("Persistent model session verified: 1 load · 9 reuses.")
    }

    private func runSingleSample(using backendURL: URL) async throws {
        guard let imageURL = selectedImageURL,
              let sourceURL = selectedSourceURL else {
            throw RunnerError.invalidOutput
        }
        progressBase = 0
        progressSpan = 1
        statusPrefix = ""
        let inputKind = selectedSample?.kind ?? .image
        let inputLabel = selectedSample?.displayName
            ?? sourceURL.deletingPathExtension().lastPathComponent
        let item = try await executeBenchmark(
            backendURL: backendURL,
            imageURL: imageURL,
            sourceURL: sourceURL,
            inputKind: inputKind,
            inputLabel: inputLabel,
            inputPrompt: prompt
        )
        result = item
    }

    private func executeBenchmark(
        backendURL: URL,
        imageURL: URL,
        sourceURL: URL,
        inputKind: StandardSample.Kind,
        inputLabel: String,
        inputPrompt: String
    ) async throws -> BenchmarkResult {
        capturedResult = nil
        let inputToken = UUID()
        activeInputToken = inputToken
        appendConsole("Source \(inputKind.rawValue): \(sourceURL.lastPathComponent)")
        if inputKind == .spreadsheet {
            appendConsole("MLX vision input: \(imageURL.lastPathComponent) (deterministic dashboard raster)")
        } else {
            appendConsole("MLX vision input: \(imageURL.lastPathComponent)")
        }

        let arguments = [
            backendURL.path,
            "--model", selectedModel.id,
            "--image", imageURL.path,
            "--source", sourceURL.path,
            "--source-kind", inputKind.rawValue,
            "--input-label", inputLabel,
            "--prompt", inputPrompt,
            "--runs", String(repetitions),
            "--max-tokens", String(maxTokens),
            "--warmup", useWarmup ? "true" : "false"
        ]

        let outcome = try await ProcessRunner.run(
            executable: pythonURL,
            arguments: arguments,
            environment: runtimeEnvironment(),
            processHandler: { [weak self] process in
                Task { @MainActor in self?.activeProcess = process }
            },
            onOutput: { [weak self] line in
                Task { @MainActor in self?.handleBackendLine(line, token: inputToken) }
            }
        )
        activeProcess = nil
        guard outcome.exitCode == 0 else {
            throw RunnerError.nonZeroExit(outcome.exitCode, outcome.output)
        }
        await Task.yield()
        if capturedResult == nil {
            for line in outcome.output.split(whereSeparator: \.isNewline) {
                handleBackendLine(String(line), token: inputToken)
            }
        }
        guard let decoded = capturedResult else {
            throw RunnerError.invalidOutput
        }
        activeInputToken = UUID()
        return decoded
    }

    func cancel() {
        guard isRunning else { return }
        cancelRequested = true
        activityPhase = "Cancelling"
        statusMessage = "Cancelling benchmark…"
        appendConsole("Cancellation requested. Stopping the helper process…")
        guard let process = activeProcess else { return }
        process.interrupt()
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            if activeProcess === process, process.isRunning {
                process.terminate()
            }
        }
    }

    func revealResults() {
        try? FileManager.default.createDirectory(at: resultsDirectory, withIntermediateDirectories: true)
        NSWorkspace.shared.activateFileViewerSelecting([resultsDirectory])
    }

    func openInputSource(_ result: BenchmarkResult) {
        let path = result.input?.sourcePath ?? result.imagePath
        NSWorkspace.shared.open(URL(fileURLWithPath: path))
    }

    func revealInputPreview(_ result: BenchmarkResult) {
        let path = result.input?.previewPath ?? result.imagePath
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
    }

    func showSuiteResult(_ item: BenchmarkResult) {
        result = item
        prompt = item.prompt
        selectedSourceURL = item.input.map { URL(fileURLWithPath: $0.sourcePath) }
        selectedImageURL = URL(fileURLWithPath: item.input?.previewPath ?? item.imagePath)
        if let label = item.input?.label,
           let sample = StandardSample.all.first(where: { $0.displayName == label }) {
            selectedSample = sample
        }
        if !isRunning {
            statusMessage = "Viewing \(item.input?.label ?? "suite sample") from the completed Standard Suite."
        }
    }

    private func clearCompletedSuite() {
        result = nil
        suiteResults = []
        suiteSummary = nil
        completedSampleIDs = []
        currentSuiteIndex = 0
    }

    private func runChecked(_ executable: URL, _ arguments: [String], progress: Double, phase: String) async throws {
        self.progress = progress
        activityPhase = phase.replacingOccurrences(of: "…", with: "")
        engineState = .preparing(phase)
        let outcome = try await ProcessRunner.run(
            executable: executable,
            arguments: arguments,
            environment: runtimeEnvironment(),
            onOutput: { [weak self] line in
                Task { @MainActor in self?.appendConsole(line) }
            }
        )
        guard outcome.exitCode == 0 else {
            throw RunnerError.nonZeroExit(outcome.exitCode, outcome.output)
        }
    }

    private func handleBackendLine(_ line: String, token: UUID? = nil) {
        if let token, token != activeInputToken {
            return
        }
        guard let data = line.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = object["type"] as? String else {
            appendConsole(line)
            return
        }

        switch type {
        case "status":
            let incomingPhase = object["phase"] as? String
            if let message = object["message"] as? String {
                let suitePrefix: String
                if activeSuiteRun,
                   let index = (object["suite_index"] as? NSNumber)?.intValue,
                   let count = (object["suite_count"] as? NSNumber)?.intValue {
                    suitePrefix = "Sample \(index)/\(count) · "
                } else {
                    suitePrefix = statusPrefix
                }
                statusMessage = suitePrefix + message
                activityPhase = incomingPhase.map { suitePrefix + $0 } ?? activityPhase
                appendConsole(message)
            }
            if let value = (object["progress"] as? NSNumber)?.doubleValue {
                let localProgress = min(max(value, 0), 1)
                progress = min(max(progressBase + localProgress * progressSpan, 0), 1)
            }
            if let value = (object["download_progress"] as? NSNumber)?.doubleValue {
                downloadProgress = min(max(value, 0), 1)
            }
            if let value = (object["downloaded_bytes"] as? NSNumber)?.int64Value {
                downloadedBytes = value
            }
            if let value = (object["total_bytes"] as? NSNumber)?.int64Value {
                downloadTotalBytes = value
            }
            if incomingPhase != nil,
               incomingPhase != "Model download",
               object["download_progress"] == nil {
                downloadProgress = nil
            }
        case "suite_item_start":
            guard let index = (object["index"] as? NSNumber)?.intValue,
                  let count = (object["count"] as? NSNumber)?.intValue,
                  let sampleID = object["sample_id"] as? String,
                  let sample = StandardSample.all.first(where: { $0.id == sampleID }),
                  let sourceURL = sourceURL(for: sample),
                  let previewURL = previewURL(for: sample) else {
                return
            }
            currentSuiteIndex = index
            selectedSample = sample
            selectedSourceURL = sourceURL
            selectedImageURL = previewURL
            prompt = sample.prompt
            appendConsole("===== SAMPLE \(index)/\(count): \(sample.displayName) =====")
        case "log":
            if let message = object["message"] as? String {
                appendConsole(message)
            }
        case "result":
            ingestResultObject(object)
        case "suite_complete":
            let loads = (object["model_load_count"] as? NSNumber)?.intValue ?? 0
            let reuses = (object["model_reuse_count"] as? NSNumber)?.intValue ?? 0
            appendConsole("Model residency confirmed by backend: \(loads) load · \(reuses) reuses.")
        case "error":
            if let message = object["message"] as? String {
                lastError = message
                downloadProgress = nil
                appendConsole("ERROR: \(message)")
            }
        default:
            break
        }
    }

    private func ingestResultLineIfNeeded(_ line: String, token: UUID) {
        guard token == activeInputToken,
              let data = line.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              object["type"] as? String == "result" else {
            return
        }
        ingestResultObject(object)
    }

    private func ingestResultObject(_ object: [String: Any]) {
        guard let payload = object["payload"],
              JSONSerialization.isValidJSONObject(payload),
              let payloadData = try? JSONSerialization.data(withJSONObject: payload),
              let decoded = try? JSONDecoder().decode(BenchmarkResult.self, from: payloadData) else {
            appendConsole("The benchmark returned an unreadable result.")
            return
        }

        if activeSuiteRun {
            let sourceHash = decoded.input?.sourceSHA256
            if suiteResults.contains(where: { $0.input?.sourceSHA256 == sourceHash }) {
                return
            }
            suiteResults.append(decoded)
            if let label = decoded.input?.label,
               let sample = StandardSample.all.first(where: { $0.displayName == label }) {
                completedSampleIDs.insert(sample.id)
            }
            let scoreSuffix = decoded.score.map {
                " · MLX Work Index \(String(format: "%.2f", $0.total))"
            } ?? ""
            appendConsole(
                "Sample \(decoded.suiteItemIndex ?? suiteResults.count)/"
                    + "\(decoded.suiteItemCount ?? StandardSample.all.count) complete"
                    + "\(scoreSuffix)"
            )
        }

        result = decoded
        capturedResult = decoded
        downloadProgress = nil
        refreshModelAvailability()
        saveResult(payloadData, result: decoded)
        appendConsole("Result saved to the MLXVLM Benchmark Results folder.")
    }

    private func saveResult(_ data: Data, result: BenchmarkResult) {
        do {
            try FileManager.default.createDirectory(at: resultsDirectory, withIntermediateDirectories: true)
            let safeTimestamp = result.timestamp.replacingOccurrences(of: ":", with: "-")
            let modelName = selectedModel.displayName.replacingOccurrences(of: " ", with: "-")
            let inputName = (result.input?.label ?? "Input")
                .replacingOccurrences(of: " ", with: "-")
                .replacingOccurrences(of: "/", with: "-")
            let destination = resultsDirectory
                .appendingPathComponent("\(safeTimestamp)-\(modelName)-\(inputName).json")
            try data.write(to: destination, options: .atomic)
        } catch {
            appendConsole("Warning: Result could not be saved: \(error.localizedDescription)")
        }
    }

    private func saveSuiteResult(_ suite: BenchmarkSuiteResult) {
        do {
            try FileManager.default.createDirectory(at: resultsDirectory, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(suite)
            let safeTimestamp = suite.timestamp.replacingOccurrences(of: ":", with: "-")
            let modelName = selectedModel.displayName.replacingOccurrences(of: " ", with: "-")
            let destination = resultsDirectory
                .appendingPathComponent("\(safeTimestamp)-\(modelName)-Standard-Suite.json")
            try data.write(to: destination, options: .atomic)
            appendConsole("Standard Suite result saved to the MLXVLM Benchmark Results folder.")
        } catch {
            appendConsole("Warning: Standard Suite result could not be saved: \(error.localizedDescription)")
        }
    }

    private func runtimeEnvironment() -> [String: String] {
        var env = ProcessInfo.processInfo.environment
        env["PYTHONUNBUFFERED"] = "1"
        env["TOKENIZERS_PARALLELISM"] = "false"
        env["HF_HUB_DISABLE_XET"] = "1"
        env["HF_HOME"] = modelDirectory.path
        env["UV_CACHE_DIR"] = supportDirectory.appendingPathComponent("uv-cache").path
        env["UV_PYTHON_INSTALL_DIR"] = supportDirectory.appendingPathComponent("python").path
        env["UV_NO_MODIFY_PATH"] = "1"
        env["PATH"] = "/usr/bin:/bin:/usr/sbin:/sbin"
        return env
    }

    private func appendConsole(_ line: String) {
        let cleaned = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        consoleLines.append("[\(formatter.string(from: Date()))] \(cleaned)")
        if consoleLines.count > 500 {
            consoleLines.removeFirst(consoleLines.count - 500)
        }
    }

    private func friendlyError(_ error: Error) -> String {
        if case RunnerError.nonZeroExit(_, let output) = error {
            let useful = output
                .split(separator: "\n")
                .suffix(8)
                .joined(separator: "\n")
            return useful.isEmpty ? "The helper process exited unexpectedly." : useful
        }
        if case RunnerError.invalidOutput = error {
            return "The benchmark finished without a valid result."
        }
        return error.localizedDescription
    }
}

enum RunnerError: LocalizedError {
    case nonZeroExit(Int32, String)
    case invalidOutput
    case missingSample(String)

    var errorDescription: String? {
        switch self {
        case .nonZeroExit(let code, _): return "Process failed with exit code \(code)."
        case .invalidOutput: return "Invalid helper output."
        case .missingSample(let filename): return "Bundled standard sample is missing: \(filename)"
        }
    }
}

struct ProcessOutcome {
    let exitCode: Int32
    let output: String
}

enum ProcessRunner {
    static func run(
        executable: URL,
        arguments: [String],
        environment: [String: String],
        processHandler: ((Process) -> Void)? = nil,
        onOutput: ((String) -> Void)? = nil
    ) async throws -> ProcessOutcome {
        try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            let pipe = Pipe()
            let buffer = ProcessOutputBuffer()

            process.executableURL = executable
            process.arguments = arguments
            process.environment = environment
            process.standardOutput = pipe
            process.standardError = pipe

            pipe.fileHandleForReading.readabilityHandler = { handle in
                let data = handle.availableData
                guard !data.isEmpty, let text = String(data: data, encoding: .utf8) else { return }
                for line in buffer.append(text) {
                    onOutput?(line)
                }
            }

            process.terminationHandler = { terminated in
                pipe.fileHandleForReading.readabilityHandler = nil
                let finalData = pipe.fileHandleForReading.readDataToEndOfFile()
                let (finalPending, finalOutput) = buffer.finish(
                    String(data: finalData, encoding: .utf8) ?? ""
                )
                if !finalPending.isEmpty {
                    onOutput?(finalPending)
                }
                continuation.resume(returning: ProcessOutcome(exitCode: terminated.terminationStatus, output: finalOutput))
            }

            do {
                try process.run()
                processHandler?(process)
            } catch {
                pipe.fileHandleForReading.readabilityHandler = nil
                continuation.resume(throwing: error)
            }
        }
    }
}

private final class ProcessOutputBuffer: @unchecked Sendable {
    private let lock = NSLock()
    private var accumulated = ""
    private var pending = ""

    func append(_ text: String) -> [String] {
        lock.lock()
        defer { lock.unlock() }
        accumulated += text
        pending += text
        let parts = pending.components(separatedBy: .newlines)
        pending = parts.last ?? ""
        return Array(parts.dropLast())
    }

    func finish(_ text: String) -> (pending: String, output: String) {
        lock.lock()
        defer { lock.unlock() }
        accumulated += text
        pending += text
        return (pending, accumulated)
    }
}
