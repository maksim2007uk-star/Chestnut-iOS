import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @ObservedObject var controller: EmulatorController
    @State private var showFileImporter = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if controller.isFullscreen {
                fullscreenLayout
            } else {
                hostLayout
            }

            if controller.showDrawer {
                drawerOverlay
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.zip, .archive, .data, .item],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                controller.importDevice(url: url)
            }
        }
        .sheet(isPresented: $controller.showStates) {
            statesSheet
        }
        .sheet(isPresented: $controller.showSettings) {
            settingsSheet
        }
        .alert("Повідомлення", isPresented: Binding(
            get: { controller.errorMessage != nil },
            set: { if !$0 { controller.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(controller.errorMessage ?? "")
        }
    }

    // MARK: - Звичайний режим (Хост із рамкою й фізичними кнопками)
    private var hostLayout: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Button { withAnimation(.easeOut(duration: 0.2)) { controller.showDrawer = true } } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.title3)
                        .padding(8)
                        .background(Color.white.opacity(0.1), in: Circle())
                }
                Text(controller.selectedDevice?.name ?? "Chestnut")
                    .font(.headline)
                    .lineLimit(1)
                Spacer()

                Menu {
                    Button("Імпорт пристрою (.zip)", systemImage: "square.and.arrow.down") {
                        showFileImporter = true
                    }
                    Button("Збереження (States)", systemImage: "tray.full") {
                        controller.refreshStates()
                        controller.showStates = true
                    }
                    Button("Налаштування", systemImage: "gearshape") {
                        controller.showSettings = true
                    }
                } label: {
                    Label("Tools", systemImage: "wrench.and.screwdriver")
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.1), in: Capsule())
                }

                jitBadge
            }
            .padding(.horizontal)
            .foregroundStyle(.white)

            Spacer(minLength: 4)

            // Рамка віртуального пристрою з кнопками
            VStack(spacing: 8) {
                HStack {
                    Spacer()
                    hardwareHoldButton(icon: "power", button: 1)
                        .padding(.trailing, 24)
                }

                HStack(spacing: 8) {
                    VStack(spacing: 12) {
                        Button { controller.isMuted.toggle() } label: {
                            Image(systemName: controller.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                                .font(.caption)
                                .frame(width: 32, height: 32)
                                .background(Color.white.opacity(0.12), in: Circle())
                        }
                        hardwareHoldButton(icon: "plus", button: 2)
                        hardwareHoldButton(icon: "minus", button: 3)
                    }
                    .foregroundStyle(.white)

                    ZStack {
                        RoundedRectangle(cornerRadius: 26)
                            .fill(Color(white: 0.12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 26)
                                    .stroke(Color.white.opacity(0.22), lineWidth: 1.5)
                            )

                        VStack(spacing: 12) {
                            ZStack {
                                GuestScreenView(controller: controller)
                                    .aspectRatio(controller.guestSize, contentMode: .fit)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))

                                if !controller.isRunning {
                                    startOverlay
                                }
                            }
                            .padding(.top, 18)
                            .padding(.horizontal, 12)

                            hardwareHoldButton(icon: "circle", button: 0, size: 42)
                                .padding(.bottom, 10)
                        }
                    }
                    .frame(maxWidth: 340, maxHeight: 540)
                }
            }
            .padding(.horizontal, 8)

            Spacer(minLength: 4)

            // Нижня панель керування
            HStack(spacing: 18) {
                controlButton(icon: controller.isPaused ? "play.fill" : "pause.fill", title: controller.isPaused ? "Resume" : "Pause") {
                    controller.togglePause()
                }
                .disabled(!controller.isRunning)

                controlButton(icon: controller.isMuted ? "speaker.slash" : "speaker.wave.2", title: "Mute") {
                    controller.isMuted.toggle()
                }

                controlButton(icon: "arrow.up.left.and.arrow.down.right", title: "Full screen") {
                    controller.isFullscreen = true
                }

                Menu {
                    Button("Зберегти стан", systemImage: "square.and.arrow.down.on.square") {
                        controller.saveState()
                    }
                    .disabled(!controller.isRunning)
                    Button("Вимкнути iOS", systemImage: "power", role: .destructive) {
                        controller.shutdownGuest()
                    }
                    .disabled(!controller.isRunning)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "ellipsis.circle").font(.title3)
                        Text("Actions").font(.caption2)
                    }
                    .foregroundStyle(.white)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 20)
            .background(Color.white.opacity(0.08), in: Capsule())
            .padding(.bottom, 6)
        }
    }

    // MARK: - Повноекранний режим (без перекриття екрану гостя)
    private var fullscreenLayout: some View {
        VStack(spacing: 8) {
            HStack {
                Button { controller.isFullscreen = false } label: {
                    Image(systemName: "xmark")
                        .font(.subheadline.bold())
                        .padding(10)
                        .background(Color.white.opacity(0.15), in: Circle())
                }
                Spacer()
                Text(controller.statusLine)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button { controller.togglePause() } label: {
                    Image(systemName: controller.isPaused ? "play.fill" : "pause.fill")
                        .padding(10)
                        .background(Color.white.opacity(0.15), in: Circle())
                }
                .disabled(!controller.isRunning)
            }
            .foregroundStyle(.white)
            .padding(.horizontal)

            GuestScreenView(controller: controller)
                .aspectRatio(controller.guestSize, contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 28) {
                hardwareHoldButton(icon: "power", button: 1)
                hardwareHoldButton(icon: "circle", button: 0, size: 42)
                HStack(spacing: 10) {
                    hardwareHoldButton(icon: "minus", button: 3)
                    hardwareHoldButton(icon: "plus", button: 2)
                }
            }
            .foregroundStyle(.white)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Стартове віконце в рамці
    private var startOverlay: some View {
        VStack(spacing: 12) {
            if controller.isImporting {
                ProgressView("Імпортування...")
            } else if let dev = controller.selectedDevice {
                Text(dev.name).font(.headline)
                Text("\(dev.board) · \(dev.build)").font(.caption).foregroundStyle(.secondary)

                if !controller.jitEnabled {
                    Text("Спочатку активуй JIT у StikDebug")
                        .font(.caption)
                        .foregroundStyle(.orange)
                    if controller.hasStikDebug {
                        Button("Відкрити StikDebug") {
                            if let url = URL(string: "stikdebug://") { UIApplication.shared.open(url) }
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    Button("Запустити") {
                        controller.start(recover: dev.dirty)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }
            } else {
                Text("Немає пристроїв")
                    .font(.headline)
                Text("Експортуй пристрій із Chestnut на ПК у .zip та імпортуй сюди")
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Імпортувати (.zip)") {
                    showFileImporter = true
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding()
    }

    // MARK: - Бокова панель Devices
    private var drawerOverlay: some View {
        ZStack(alignment: .leading) {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture { withAnimation { controller.showDrawer = false } }

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Chestnut").font(.title2.bold())
                    Spacer()
                    Button { withAnimation { controller.showDrawer = false } } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
                Text("DEVICES").font(.caption.weight(.semibold)).foregroundStyle(.secondary)

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(controller.devices) { dev in
                            Button {
                                controller.selectDevice(dev.id)
                                withAnimation { controller.showDrawer = false }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(dev.name).font(.subheadline.weight(.medium))
                                        Text("\(dev.board) · \(dev.build)").font(.caption2).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if dev.id == controller.selectedDevice?.id {
                                        Circle().fill(.green).frame(width: 8, height: 8)
                                    }
                                }
                                .padding(10)
                                .background(Color.white.opacity(dev.id == controller.selectedDevice?.id ? 0.14 : 0.06), in: RoundedRectangle(cornerRadius: 10))
                            }
                            .foregroundStyle(.white)
                        }
                    }
                }

                Button {
                    withAnimation { controller.showDrawer = false }
                    showFileImporter = true
                } label: {
                    Label("Імпортувати пристрій (.zip)", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.top, 4)

                Divider()
                Button {
                    withAnimation { controller.showDrawer = false }
                    controller.showSettings = true
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
            }
            .padding()
            .frame(width: 270)
            .frame(maxHeight: .infinity)
            .background(Color(white: 0.1))
            .foregroundStyle(.white)
        }
    }

    private var statesSheet: some View {
        NavigationStack {
            List {
                if controller.isRunning {
                    Button("Зберегти поточний стан") { controller.saveState() }
                }
                ForEach(controller.states) { st in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(st.name.isEmpty ? st.id : st.name)
                            Text(ByteCountFormatter.string(fromByteCount: Int64(st.bytes), countStyle: .file))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if !controller.isRunning && controller.jitEnabled {
                            Button("Завантажити") {
                                controller.showStates = false
                                controller.start(recover: false, loadState: st.id)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }
            .navigationTitle("Збереження (States)")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Закрити") { controller.showStates = false }
                }
            }
        }
    }

    private var settingsSheet: some View {
        NavigationStack {
            Form {
                Section("Сенсори та звук") {
                    Toggle("Гіроскоп + Акселерометр", isOn: $controller.motionEnabled)
                    Toggle("Вимкнути звук", isOn: $controller.isMuted)
                }
                Section("Статус") {
                    LabeledContent("JIT", value: controller.jitEnabled ? "Активний" : "Вимкнений")
                    LabeledContent("Стан", value: controller.statusLine)
                }
            }
            .navigationTitle("Налаштування")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") { controller.showSettings = false }
                }
            }
        }
    }

    private var jitBadge: some View {
        Text(controller.jitEnabled ? "JIT" : "No JIT")
            .font(.caption.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(controller.jitEnabled ? Color.green.opacity(0.25) : Color.red.opacity(0.25), in: Capsule())
            .foregroundStyle(controller.jitEnabled ? .green : .red)
    }

    private func controlButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.title3)
                Text(title).font(.caption2)
            }
            .foregroundStyle(.white)
        }
    }

    private func hardwareHoldButton(icon: String, button: UInt32, size: CGFloat = 34) -> some View {
        Image(systemName: icon)
            .font(.system(size: size * 0.44, weight: .semibold))
            .frame(width: size, height: size)
            .background(Color.white.opacity(0.14), in: Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in controller.sendButton(button, down: true) }
                    .onEnded { _ in controller.sendButton(button, down: false) }
            )
    }
}
