import AppKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var controller: BenchmarkController
    @AppStorage("appearance") private var appearanceRaw = AppAppearance.system.rawValue

    private var appearance: AppAppearance {
        get { AppAppearance(rawValue: appearanceRaw) ?? .system }
        nonmutating set { appearanceRaw = newValue.rawValue }
    }

    private var preferredColorScheme: ColorScheme? {
        switch appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().opacity(0.5)
            HSplitView {
                configurationPanel
                    .frame(minWidth: 350, idealWidth: 380, maxWidth: 420)
                workspace
                    .frame(minWidth: 650)
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .preferredColorScheme(preferredColorScheme)
    }

    private var header: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.20, green: 0.78, blue: 0.95), Color(red: 0.47, green: 0.36, blue: 0.96)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: "viewfinder.circle.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text("MLX-VLM BENCHMARK")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .tracking(0.8)
                Text("Apple Silicon Performance Lab · Version 1.6")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Menu {
                Picker("Appearance", selection: Binding(
                    get: { appearance },
                    set: { appearance = $0 }
                )) {
                    ForEach(AppAppearance.allCases) { option in
                        Label(option.title, systemImage: option.systemImage)
                            .tag(option)
                    }
                }
            } label: {
                Label(appearance.title, systemImage: appearance.systemImage)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Color.primary.opacity(0.06), in: Capsule())
            }
            .menuStyle(.borderlessButton)
            .help("Appearance: follow macOS, Light, or Dark")

            Label("Apple Silicon Native", systemImage: "apple.logo")
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(Color.primary.opacity(0.06), in: Capsule())

            engineBadge
        }
        .padding(.horizontal, 22)
        .frame(height: 74)
        .background(Color.primary.opacity(0.035))
    }

    private var engineBadge: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(engineColor)
                .frame(width: 8, height: 8)
                .shadow(color: engineColor.opacity(0.8), radius: 4)
            Text(controller.engineState.title)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(engineColor.opacity(0.12), in: Capsule())
        .overlay(Capsule().stroke(engineColor.opacity(0.25), lineWidth: 1))
    }

    private var engineColor: Color {
        switch controller.engineState {
        case .ready: return .green
        case .failed: return .red
        case .preparing, .checking: return .orange
        case .notPrepared: return .yellow
        }
    }

    private var configurationPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                compatibilityCard
                modelSection
                primaryAction
                benchmarkScopeSection
                standardSamplesSection
                promptSection
                runSettings
            }
            .padding(20)
        }
        .background(Color.primary.opacity(0.025))
    }

    private var compatibilityCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            sectionTitle("SYSTEM")
            HStack(spacing: 8) {
                compatibilityItem(icon: "cpu", value: controller.architecture, good: true)
                compatibilityItem(
                    icon: "memorychip",
                    value: "\(Int(controller.physicalMemoryGB.rounded())) GB",
                    good: controller.physicalMemoryGB >= 15.5
                )
                compatibilityItem(
                    icon: "checkmark.seal",
                    value: controller.operatingSystem,
                    good: ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 14
                )
            }
            if !controller.meetsSystemRequirements {
                Label("This Mac is below the supported configuration.", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
        }
    }

    private func compatibilityItem(icon: String, value: String, good: Bool) -> some View {
        VStack(spacing: 7) {
            Image(systemName: icon)
                .foregroundStyle(good ? .green : .orange)
            Text(value)
                .font(.system(size: 10, weight: .medium))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 9))
    }

    private var modelSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("MODEL")
            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    modelFamilyIcon
                    Picker("Model", selection: $controller.selectedModel) {
                        ForEach(VLMModel.catalog) { model in
                            Text(
                                "\(model.family) · \(model.menuTitle)"
                                    + (controller.isModelInstalled(model) ? " · Local" : "")
                            )
                                .tag(model)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .onChange(of: controller.selectedModel) {
                        controller.modelSelectionChanged()
                    }
                    Spacer()
                }
                Divider().opacity(0.35)
                HStack {
                    Text(controller.selectedModel.detail)
                    Spacer()
                    Text("Recommended \(controller.selectedModel.recommendedMemoryGB) GB")
                }
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                HStack(spacing: 7) {
                    Image(
                        systemName: controller.selectedModelIsInstalled
                            ? "checkmark.circle.fill"
                            : "arrow.down.circle.fill"
                    )
                    Text(controller.selectedModelStorageMessage)
                    Spacer()
                    Button("Model Folder", action: controller.revealModels)
                        .buttonStyle(.borderless)
                }
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(controller.selectedModelIsInstalled ? .green : .orange)
            }
            .padding(12)
            .background(Color.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.primary.opacity(0.08)))

            if let message = controller.modelCompatibilityMessage {
                Label(message, systemImage: "memorychip.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 9))
            }
        }
    }

    private var modelFamilyIcon: some View {
        Text(controller.selectedModel.family == "Qwen" ? "Q" : "L")
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .frame(width: 36, height: 36)
            .background(
                LinearGradient(
                    colors: controller.selectedModel.family == "Qwen"
                        ? [.cyan.opacity(0.8), .blue.opacity(0.8)]
                        : [.purple.opacity(0.85), .pink.opacity(0.75)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 9)
            )
    }

    private var benchmarkScopeSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            sectionTitle("TEST SCOPE")
            Picker("Test Scope", selection: $controller.benchmarkScope) {
                ForEach(BenchmarkScope.allCases) { scope in
                    Text(scope.title).tag(scope)
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .onChange(of: controller.benchmarkScope) {
                controller.benchmarkScopeChanged()
            }

            Label(
                controller.benchmarkScope == .standardSuite
                    ? "Default: runs all 5 images and all 5 spreadsheets in fixed order."
                    : "Runs only the selected bundled sample or custom image.",
                systemImage: controller.benchmarkScope == .standardSuite
                    ? "square.stack.3d.up.fill"
                    : "doc.fill"
            )
            .font(.caption)
            .foregroundStyle(controller.benchmarkScope == .standardSuite ? .cyan : .secondary)
        }
    }

    private var standardSamplesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            standardSampleGroup(title: "TEST IMAGES", samples: StandardSample.images)
            standardSampleGroup(title: "TEST SPREADSHEETS", samples: StandardSample.spreadsheets)

            if let sample = controller.selectedSample,
               let previewURL = controller.previewURL(for: sample),
               let preview = NSImage(contentsOf: previewURL) {
                HStack(spacing: 11) {
                    Image(nsImage: preview)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 86, height: 62)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("MLX VISION INPUT")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(.cyan)
                        Text(
                            sample.kind == .spreadsheet
                                ? "Original XLSX → standard dashboard raster"
                                : "Original PNG → native image raster"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.cyan.opacity(0.055), in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(.cyan.opacity(0.12)))
            }

            HStack {
                Button(action: controller.selectImage) {
                    Label("Custom Image…", systemImage: "photo.badge.plus")
                }
                Spacer()
                Button(action: controller.revealSamples) {
                    Label("Sample Pack", systemImage: "shippingbox.fill")
                }
            }
            .font(.caption.weight(.semibold))
            .buttonStyle(.borderless)
        }
    }

    private func standardSampleGroup(title: String, samples: [StandardSample]) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                sectionTitle(title)
                Spacer()
                Text("5 BUNDLED")
                    .font(.system(size: 8.5, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            VStack(spacing: 4) {
                ForEach(samples) { sample in
                    Button {
                        controller.selectStandardSample(sample)
                    } label: {
                        HStack(spacing: 9) {
                            Image(
                                systemName: sample.kind == .image
                                    ? "photo.fill"
                                    : "tablecells.fill"
                            )
                            .font(.system(size: 11))
                            .foregroundStyle(controller.isSelected(sample) ? .cyan : .secondary)
                            .frame(width: 18)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(sample.filename)
                                    .font(.system(size: 10.5, weight: .medium))
                                    .lineLimit(1)
                                Text(sample.detail)
                                    .font(.system(size: 9))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if controller.isCompleted(sample) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(.green)
                            } else if controller.isSelected(sample) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.cyan)
                            }
                        }
                        .padding(.horizontal, 9)
                        .frame(height: 37)
                        .background(
                            controller.isSelected(sample)
                                ? Color.cyan.opacity(0.10)
                                : Color.primary.opacity(0.035),
                            in: RoundedRectangle(cornerRadius: 8)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(
                                    controller.isSelected(sample)
                                        ? Color.cyan.opacity(0.25)
                                        : Color.primary.opacity(0.05)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var promptSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionTitle("PROMPT")
                Spacer()
                if controller.benchmarkScope == .standardSuite {
                    Text("FIXED PER SAMPLE")
                        .font(.system(size: 8.5, weight: .bold))
                        .foregroundStyle(.cyan)
                }
            }
            TextEditor(text: $controller.prompt)
                .font(.system(size: 12.5))
                .scrollContentBackground(.hidden)
                .padding(8)
                .frame(height: 88)
                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.primary.opacity(0.08)))
                .disabled(controller.benchmarkScope == .standardSuite)
                .opacity(controller.benchmarkScope == .standardSuite ? 0.72 : 1)
        }
    }

    private var runSettings: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionTitle("RUN SETTINGS")
            HStack {
                compactStepper(label: "Runs", value: $controller.repetitions, range: 1...10, step: 1)
                compactStepper(label: "Max tokens", value: $controller.maxTokens, range: 16...512, step: 16)
            }
            Toggle("Run one warm-up pass", isOn: $controller.useWarmup)
                .font(.caption)
                .toggleStyle(.switch)
                .controlSize(.small)
        }
    }

    private func compactStepper(label: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Stepper(value: value, in: range, step: step) {
                Text("\(value.wrappedValue)")
                    .font(.subheadline.monospacedDigit().weight(.semibold))
            }
            .padding(.horizontal, 9)
            .frame(height: 34)
            .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 8))
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var primaryAction: some View {
        switch controller.engineState {
        case .ready:
            if controller.isRunning {
                Button(action: controller.cancel) {
                    Label("Cancel Benchmark", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle(colors: [.red.opacity(0.85), .orange.opacity(0.75)]))
            } else {
                Button(action: controller.runBenchmark) {
                    Label(
                        controller.benchmarkScope == .standardSuite
                            ? "Run Standard Suite · 10"
                            : "Run Single Sample",
                        systemImage: "play.fill"
                    )
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle(colors: [.cyan, .blue, .purple]))
                .disabled(!controller.canRun)
            }
        case .checking:
            ProgressView()
                .frame(maxWidth: .infinity)
        case .preparing:
            VStack(spacing: 8) {
                ProgressView(value: controller.progress)
                Text("Keep this window open during setup.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        case .notPrepared, .failed:
            Button(action: controller.prepareEngine) {
                Label("Prepare Engine", systemImage: "arrow.down.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle(colors: [.cyan, .blue, .purple]))
            .disabled(controller.isRunning || !controller.meetsSystemRequirements)
        }
    }

    private var workspace: some View {
        VStack(spacing: 0) {
            statusStrip
            if controller.isRunning {
                runningView
                    .padding(20)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 18) {
                        if let result = controller.result {
                            resultView(result)
                        } else {
                            welcomeView
                        }

                        if let error = controller.lastError {
                            errorCard(error)
                        }

                        if !controller.consoleLines.isEmpty {
                            consoleView
                        }
                    }
                    .padding(24)
                }
            }
            bottomProgressPanel
        }
    }

    private var statusStrip: some View {
        HStack {
            Image(systemName: controller.isRunning ? "waveform.path.ecg" : "circle.fill")
                .foregroundStyle(controller.isRunning ? .cyan : .secondary)
                .symbolEffect(.pulse, isActive: controller.isRunning)
            Text(controller.statusMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer()
            Button(action: controller.revealResults) {
                Label("Results", systemImage: "folder")
            }
            .buttonStyle(.borderless)
            .font(.caption)
            Button(action: controller.revealModels) {
                Label("Models", systemImage: "externaldrive")
            }
            .buttonStyle(.borderless)
            .font(.caption)
        }
        .padding(.horizontal, 20)
        .frame(height: 42)
        .background(Color.primary.opacity(0.025))
    }

    private var welcomeView: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 60)
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.cyan.opacity(0.18), .purple.opacity(0.04), .clear],
                            center: .center,
                            startRadius: 5,
                            endRadius: 105
                        )
                    )
                    .frame(width: 230, height: 230)
                Image(systemName: "viewfinder.circle")
                    .font(.system(size: 84, weight: .ultraLight))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
            }
            VStack(spacing: 8) {
                Text("Run the complete local vision suite")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                Text("The default Standard Suite runs all 5 images and all 5 spreadsheets,\nthen lets you inspect what MLX understood from every fixed sample.")
                    .multilineTextAlignment(.center)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineSpacing(4)
            }
            HStack(spacing: 12) {
                featurePill("Real MLX inference", icon: "bolt.fill")
                featurePill("On-device only", icon: "lock.fill")
                featurePill("Leaderboard score", icon: "trophy.fill")
            }
            Spacer(minLength: 60)
        }
        .frame(maxWidth: .infinity, minHeight: 450)
    }

    private func featurePill(_ text: String, icon: String) -> some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.primary.opacity(0.045), in: Capsule())
    }

    private var runningView: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(
                        controller.engineState == .ready
                            ? (
                                controller.benchmarkScope == .standardSuite
                                    ? "LIVE STANDARD SUITE LOG"
                                    : "LIVE BENCHMARK LOG"
                            )
                            : "LIVE ENGINE LOG"
                    )
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.0)
                        .foregroundStyle(.cyan)
                    Text(controller.activityPhase)
                        .font(.title2.bold())
                }
                Spacer()
                ProgressView()
                    .controlSize(.small)
                Text("\(Int(controller.progress * 100))%")
                    .font(.title3.monospacedDigit().weight(.bold))
            }

            HStack(spacing: 8) {
                Circle()
                    .fill(.green)
                    .frame(width: 7, height: 7)
                    .shadow(color: .green, radius: 4)
                Text(controller.statusMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            liveLogConsole

            Text("Keep this window open. Large models may take several minutes to download and load.")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(18)
        .background(Color.primary.opacity(0.025), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.primary.opacity(0.07)))
    }

    private var liveLogConsole: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 7) {
                    ForEach(Array(controller.consoleLines.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(.system(size: 11.5, design: .monospaced))
                            .foregroundStyle(line.contains("ERROR") ? .red : .secondary)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Color.clear
                        .frame(height: 1)
                        .id("log-end")
                }
                .padding(14)
            }
            .onChange(of: controller.consoleLines.count) {
                withAnimation(.easeOut(duration: 0.15)) {
                    proxy.scrollTo("log-end", anchor: .bottom)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.primary.opacity(0.07), in: RoundedRectangle(cornerRadius: 11))
        .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.primary.opacity(0.07)))
    }

    private var bottomProgressPanel: some View {
        VStack(spacing: 9) {
            HStack {
                Text("OVERALL PROGRESS")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(0.9)
                    .foregroundStyle(.secondary)
                Text(controller.activityPhase)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(controller.progress * 100))%")
                    .font(.caption.monospacedDigit().weight(.bold))
            }
            ProgressView(value: controller.progress)
                .tint(
                    LinearGradient(
                        colors: [.cyan, .blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            if let downloadProgress = controller.downloadProgress {
                HStack {
                    Label("MODEL DOWNLOAD", systemImage: "arrow.down.circle.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.cyan)
                    Text(
                        "\(formatBytes(controller.downloadedBytes)) of \(formatBytes(controller.downloadTotalBytes))"
                    )
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(downloadProgress * 100))%")
                        .font(.caption.monospacedDigit().weight(.bold))
                }
                ProgressView(value: downloadProgress)
                    .tint(.cyan)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.primary.opacity(0.05))
        .overlay(alignment: .top) {
            Divider().opacity(0.5)
        }
    }

    private func resultView(_ result: BenchmarkResult) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(
                        controller.suiteSummary == nil
                            ? "BENCHMARK COMPLETE"
                            : "STANDARD SUITE COMPLETE · 10/10"
                    )
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.green)
                        .tracking(0.8)
                    Text(controller.selectedModel.displayName)
                        .font(.title.bold())
                    Text(
                        controller.suiteSummary.map {
                            "\($0.totalMeasuredPasses) measured passes across \($0.sampleCount) samples · \(result.system.chip)"
                        } ?? "\(result.requestedRuns) measured runs · \(result.maxTokens) max tokens · \(result.system.chip)"
                    )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.green)
            }

            if let suite = controller.suiteSummary {
                suiteSummaryCard(suite, selectedResult: result)
            }

            understandingCard(result)

            if let score = result.score {
                scoreCard(score)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                metricCard(
                    "MODEL LOAD",
                    value: result.modelLoadReused == true ? "Reused" : format(result.modelLoadSeconds),
                    unit: result.modelLoadReused == true ? "resident weights" : "seconds",
                    icon: "arrow.down.to.line"
                )
                metricCard("PREFILL", value: format(result.averages.promptTokensPerSecond), unit: "tokens / sec", icon: "forward.fill")
                metricCard("DECODE", value: format(result.averages.generationTokensPerSecond), unit: "tokens / sec", icon: "text.cursor")
                metricCard("TTFT", value: format(result.averages.timeToFirstTokenSeconds), unit: "seconds", icon: "timer")
                metricCard("RUN TIME", value: format(result.averages.durationSeconds), unit: "seconds", icon: "stopwatch")
                metricCard("PEAK MLX", value: format(result.averages.peakMemoryGB), unit: "GB", icon: "memorychip")
            }

            VStack(alignment: .leading, spacing: 12) {
                sectionTitle("RUN BREAKDOWN")
                ForEach(result.runs) { run in
                    HStack(spacing: 14) {
                        Text("#\(run.index)")
                            .font(.caption.monospacedDigit().weight(.bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 28)
                        runMetric("Prefill", run.promptTokensPerSecond, "tok/s")
                        runMetric("Decode", run.generationTokensPerSecond, "tok/s")
                        runMetric("TTFT", run.timeToFirstTokenSeconds, "s")
                        runMetric("Peak", run.peakMemoryGB, "GB")
                        Spacer()
                        Text("\(run.generationTokens) tokens")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 9))
                }
            }
            .padding(16)
            .background(Color.primary.opacity(0.025), in: RoundedRectangle(cornerRadius: 14))

            if let output = result.runs.last?.output, !output.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    sectionTitle("LAST MODEL OUTPUT")
                    Text(output)
                        .font(.system(size: 12.5))
                        .textSelection(.enabled)
                        .lineSpacing(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(16)
                .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private func suiteSummaryCard(
        _ suite: BenchmarkSuiteResult,
        selectedResult: BenchmarkResult
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 18) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("STANDARD SUITE SCORE")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(.cyan)
                    Text(format(suite.aggregateScore))
                        .font(.system(size: 42, weight: .bold, design: .rounded).monospacedDigit())
                    Text("Mean of all 10 fixed samples")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                suiteMetric("IMAGES · 5", suite.imageScore)
                suiteMetric("SPREADSHEETS · 5", suite.spreadsheetScore)
                suiteMetric("SAMPLES", Double(suite.sampleCount))
            }

            HStack {
                Label(
                    suite.leaderboardEligible ? "Suite leaderboard ready" : "Suite not leaderboard eligible",
                    systemImage: suite.leaderboardEligible
                        ? "checkmark.seal.fill"
                        : "exclamationmark.triangle.fill"
                )
                .foregroundStyle(suite.leaderboardEligible ? .green : .orange)
                Spacer()
                Text("Suite Profile ID")
                    .foregroundStyle(.secondary)
                Text(suite.profileID)
                    .font(.caption.monospaced())
                    .textSelection(.enabled)
            }
            .font(.caption.weight(.semibold))

            Label(
                suite.persistentModelSession
                    ? "Persistent model session · \(suite.modelLoadCount) load · \(suite.modelReuseCount) reuses"
                    : "Model residency could not be verified",
                systemImage: suite.persistentModelSession
                    ? "memorychip.fill"
                    : "exclamationmark.triangle.fill"
            )
            .font(.caption.weight(.semibold))
            .foregroundStyle(suite.persistentModelSession ? .green : .orange)

            Text("SELECT A SAMPLE TO INSPECT WHAT MLX EXTRACTED")
                .font(.system(size: 9, weight: .bold))
                .tracking(0.8)
                .foregroundStyle(.secondary)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2),
                spacing: 8
            ) {
                ForEach(Array(suite.results.enumerated()), id: \.offset) { index, item in
                    let selected = selectedResult.input?.label == item.input?.label
                    Button {
                        controller.showSuiteResult(item)
                    } label: {
                        HStack(spacing: 9) {
                            Text("\(index + 1)")
                                .font(.caption.monospacedDigit().weight(.bold))
                                .foregroundStyle(.secondary)
                                .frame(width: 20)
                            Image(
                                systemName: item.input?.kind == .spreadsheet
                                    ? "tablecells.fill"
                                    : "photo.fill"
                            )
                            .foregroundStyle(selected ? .cyan : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.input?.label ?? "Suite sample")
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                                Text(item.input?.kind == .spreadsheet ? "Spreadsheet" : "Image")
                                    .font(.system(size: 9))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(item.score.map { format($0.total) } ?? "—")
                                .font(.caption.monospacedDigit().weight(.bold))
                        }
                        .padding(10)
                        .background(
                            selected ? Color.cyan.opacity(0.10) : Color.primary.opacity(0.03),
                            in: RoundedRectangle(cornerRadius: 9)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 9)
                                .stroke(selected ? Color.cyan.opacity(0.24) : Color.primary.opacity(0.05))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(suite.comparisonNote)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(17)
        .background(
            LinearGradient(
                colors: [.green.opacity(0.08), .cyan.opacity(0.07), Color.primary.opacity(0.02)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 15)
        )
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(.green.opacity(0.18)))
    }

    private func suiteMetric(_ title: String, _ value: Double?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 8.5, weight: .bold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(value.map(format) ?? "—")
                .font(.system(size: 20, weight: .bold, design: .rounded).monospacedDigit())
                .lineLimit(1)
        }
        .padding(10)
        .frame(minWidth: 92, alignment: .leading)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 9))
    }

    private func understandingCard(_ result: BenchmarkResult) -> some View {
        let previewPath = result.input?.previewPath ?? result.imagePath
        let sourcePath = result.input?.sourcePath ?? result.imagePath
        let sourceKind = result.input?.kind ?? .image
        let output = result.runs.last?.output.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let displayOutput = ["TEXT:", "NUMBERS:", "RELATIONSHIPS:", "UNCERTAIN:"]
            .reduce(output) { value, heading in
                value.replacingOccurrences(of: heading, with: "\n\n\(heading)")
            }

        return VStack(alignment: .leading, spacing: 13) {
            HStack {
                sectionTitle("MLX UNDERSTANDING")
                Spacer()
                Label("Verbatim model output", systemImage: "text.quote")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.cyan)
            }

            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(
                            sourceKind == .spreadsheet ? "SOURCE XLSX" : "SOURCE IMAGE",
                            systemImage: sourceKind == .spreadsheet ? "tablecells.fill" : "photo.fill"
                        )
                        Spacer()
                        Text(result.input?.label ?? URL(fileURLWithPath: sourcePath).lastPathComponent)
                            .lineLimit(1)
                    }
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundStyle(.secondary)

                    if let image = NSImage(contentsOfFile: previewPath) {
                        Image(nsImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: 235)
                            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    Text(
                        sourceKind == .spreadsheet
                            ? "Original XLSX → deterministic dashboard raster → MLX-VLM"
                            : "Original image → native raster → MLX-VLM"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    HStack {
                        Button("Open Original") {
                            controller.openInputSource(result)
                        }
                        Button("Reveal MLX Input") {
                            controller.revealInputPreview(result)
                        }
                    }
                    .buttonStyle(.borderless)
                    .font(.caption.weight(.semibold))
                }
                .padding(13)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 10) {
                    Text("WHAT THE MODEL EXTRACTED")
                        .font(.system(size: 9.5, weight: .bold))
                        .tracking(0.8)
                        .foregroundStyle(.cyan)
                    Text(
                        verbatim: displayOutput.isEmpty
                            ? "The model returned no readable interpretation."
                            : displayOutput
                    )
                    .font(.system(size: 12.5))
                    .textSelection(.enabled)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, minHeight: 190, alignment: .topLeading)
                    Divider().opacity(0.35)
                    Label(
                        "Model interpretation is inspectable evidence, not verified ground truth.",
                        systemImage: "eye.fill"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(.cyan.opacity(0.12)))
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [.cyan.opacity(0.07), Color.primary.opacity(0.02)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 15)
        )
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.primary.opacity(0.07)))
    }

    private func scoreCard(_ score: BenchmarkResult.ScoreResult) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 20) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(score.name.uppercased())
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(.cyan)
                    Text(format(score.total))
                        .font(.system(size: 44, weight: .bold, design: .rounded).monospacedDigit())
                    Text("Reference profile = 100")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Divider()
                    .frame(height: 74)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4),
                    spacing: 8
                ) {
                    scoreComponent("PREFILL · 30%", score.prefillComponent)
                    scoreComponent("DECODE · 40%", score.decodeComponent)
                    scoreComponent("TTFT · 20%", score.timeToFirstTokenComponent)
                    scoreComponent("STABILITY · 10%", score.stabilityComponent)
                }
            }

            HStack(spacing: 8) {
                Label(
                    score.leaderboardEligible ? "Leaderboard ready" : "Use warm-up and 3+ runs",
                    systemImage: score.leaderboardEligible
                        ? "checkmark.seal.fill"
                        : "exclamationmark.triangle.fill"
                )
                .foregroundStyle(score.leaderboardEligible ? .green : .orange)
                Spacer()
                Text("Profile ID")
                    .foregroundStyle(.secondary)
                Text(score.profileID)
                    .font(.caption.monospaced())
                    .textSelection(.enabled)
            }
            .font(.caption.weight(.semibold))

            Text(score.comparisonNote)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineSpacing(2)
        }
        .padding(17)
        .background(
            LinearGradient(
                colors: [.cyan.opacity(0.10), .purple.opacity(0.08), Color.primary.opacity(0.025)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 15)
        )
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(.cyan.opacity(0.18)))
    }

    private func scoreComponent(_ title: String, _ value: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 8.5, weight: .bold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(format(value))
                .font(.system(size: 17, weight: .bold, design: .rounded).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(9)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 8))
    }

    private func metricCard(_ title: String, value: String, unit: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.7)
                    .foregroundStyle(.secondary)
                Spacer()
                Image(systemName: icon)
                    .foregroundStyle(.cyan)
            }
            Text(value)
                .font(.system(size: 25, weight: .bold, design: .rounded).monospacedDigit())
            Text(unit)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(15)
        .background(
            LinearGradient(
                colors: [Color.primary.opacity(0.065), Color.primary.opacity(0.025)],
                startPoint: .top,
                endPoint: .bottom
            ),
            in: RoundedRectangle(cornerRadius: 13)
        )
        .overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.primary.opacity(0.07)))
    }

    private func runMetric(_ title: String, _ value: Double, _ unit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
            Text("\(format(value)) \(unit)")
                .font(.caption.monospacedDigit().weight(.semibold))
        }
        .frame(minWidth: 82, alignment: .leading)
    }

    private var consoleView: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("ACTIVITY LOG")
            ScrollView {
                Text(controller.consoleLines.joined(separator: "\n"))
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 150)
        }
        .padding(15)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }

    private func errorCard(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.caption)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .background(.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.orange.opacity(0.2)))
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .bold))
            .tracking(1.1)
            .foregroundStyle(.secondary)
    }

    private func format(_ value: Double) -> String {
        if value >= 100 { return String(format: "%.0f", value) }
        if value >= 10 { return String(format: "%.1f", value) }
        return String(format: "%.2f", value)
    }

    private func formatBytes(_ value: Int64) -> String {
        let amount = Double(value)
        if amount >= 1_000_000_000 {
            return String(format: "%.2f GB", amount / 1_000_000_000)
        }
        if amount >= 1_000_000 {
            return String(format: "%.1f MB", amount / 1_000_000)
        }
        if amount >= 1_000 {
            return String(format: "%.1f KB", amount / 1_000)
        }
        return "\(value) B"
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let colors: [Color]

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .foregroundStyle(.white)
            .padding(.vertical, 12)
            .background(
                LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
                    .opacity(configuration.isPressed ? 0.7 : 1),
                in: RoundedRectangle(cornerRadius: 11)
            )
            .shadow(color: colors.last?.opacity(0.22) ?? .clear, radius: 12, y: 4)
            .saturation(isEnabled ? 1 : 0)
            .opacity(isEnabled ? 1 : 0.38)
    }
}
