import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct ContentView: View {
    @ObservedObject var controller: EmulatorController
    @State private var showFileImporter = false

    private let accentTeal = Color(red: 0.25, green: 0.78, blue: 0.70)

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.05).ignoresSafeArea()

            if controller.isFullscreen {
                fullscreenLayout
            } else {
                hostLayout
            }

            if controller.showDrawer {
                drawerOverlay
                    .transition(.opacity)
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

    // MARK: - Звичайний режим (Хост)
    private var hostLayout: some View {
        VStack(spacing: 0) {
            // Верхня панель
            HStack(spacing: 10) {
                Button {
                    withAnimation(.easeOut(duration: 0.22)) { controller.showDrawer = true }
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 34, height: 34)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                HStack(spacing: 6) {
                    Image(systemName: "iphone")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Chestnut")
                        .font(.headline.weight(.semibold))
                }

                Spacer()

                Menu {
                    Button("Імпорт пристрою (.zip)", systemImage: "square.and.arrow.down") {
                        showFileImporter = true
                    }
                    Button("Збереження (States)", systemImage: "tray.full") {
                        controller.refreshStates()
                        controller.showStates = true
                    }
                    Button("Оновити статус JIT", systemImage: "arrow.clockwise") {
                        controller.refreshSystem()
                    }
                    Divider()
                    Button("Налаштування", systemImage: "gearshape") {
                        controller.showSettings = true
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "wrench.and.screwdriver")
                            .font(.caption.weight(.semibold))
                        Text("Tools")
                            .font(.caption.weight(.semibold))
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                }

                jitBadge
            }
            .padding(.horizontal, 14)
            .padding(.top, 6)
            .padding(.bottom, 8)
            .foregroundStyle(.white)

            // Ідеально відцентрований віртуальний пристрій
            GeometryReader { geo in
                let ratio = max(0.45, min(1.8, controller.guestSize.width / max(controller.guestSize.height, 1)))
                let maxScreenW = max(140, geo.size.width - 118)
                let maxScreenH = max(180, geo.size.height - 156)
                let screenW = min(maxScreenW, maxScreenH * ratio)
                let screenH = screenW / ratio

                ZStack {
                    deviceBezel(screenW: screenW, screenH: screenH)
                        // Кнопка Power прямо на верхньому правому торці корпусу
                        .overlay(alignment: .topTrailing) {
                            BezelEdgeButton(icon: "power", size: 32, pill: true) { down in
                                controller.sendButton(1, down: down)
                            }
                            .offset(x: -18, y: -36)
                        }
                        // Кнопки Mute та + / - зліва прямо біля ребра (не зсувають центр!)
                        .overlay(alignment: .leading) {
                            VStack(spacing: 14) {
                                BezelSideIconButton(icon: "plus") { down in
                                    controller.sendButton(2, down: down)
                                }
                                Button {
                                    controller.isMuted.toggle()
                                } label: {
                                    Image(systemName: controller.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(controller.isMuted ? .orange : .white.opacity(0.85))
                                        .frame(width: 30, height: 30)
                                        .background(Color.white.opacity(0.08), in: Circle())
                                }
                                BezelSideIconButton(icon: "minus") { down in
                                    controller.sendButton(3, down: down)
                                }
                            }
                            .offset(x: -44, y: -screenH * 0.20)
                        }
                        // Легкий силует кабелю знизу
                        .overlay(alignment: .bottom) {
                            VStack(spacing: 0) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color(white: 0.22))
                                    .frame(width: 34, height: 14)
                                Rectangle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(white: 0.2), Color.clear],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .frame(width: 8, height: 22)
                            }
                            .offset(y: 35)
                            .allowsHitTesting(false)
                        }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 12)
                .padding(.bottom, 16)
            }

            // Нижня скляна панель керування (5 елементів)
            HStack(spacing: 0) {
                bottomBarButton(
                    icon: controller.isPaused ? "play.fill" : "pause.fill",
                    title: controller.isPaused ? "Resume" : "Pause",
                    enabled: controller.isRunning
                ) {
                    controller.togglePause()
                }

                bottomBarButton(
                    icon: controller.isMuted ? "speaker.slash" : "speaker.wave.2",
                    title: "Mute",
                    enabled: true,
                    tint: controller.isMuted ? .orange : .white
                ) {
                    controller.isMuted.toggle()
                }

                bottomBarButton(
                    icon: "arrow.up.left.and.arrow.down.right",
                    title: "Full screen",
                    enabled: true
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) { controller.isFullscreen = true }
                }

                bottomBarButton(
                    icon: "square.stack",
                    title: "States",
                    enabled: controller.selectedDevice != nil
                ) {
                    controller.refreshStates()
                    controller.showStates = true
                }

                Menu {
                    Button("Зберегти стан", systemImage: "square.and.arrow.down.on.square") {
                        controller.saveState()
                    }
                    .disabled(!controller.isRunning)
                    Button("Імпортувати (.zip)", systemImage: "plus.rectangle.on.folder") {
                        showFileImporter = true
                    }
                    Button("Налаштування", systemImage: "gearshape") {
                        controller.showSettings = true
                    }
                    Divider()
                    Button("Вимкнути iOS", systemImage: "power", role: .destructive) {
                        controller.shutdownGuest()
                    }
                    .disabled(!controller.isRunning)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 18, weight: .medium))
                        Text("Shortcuts")
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 8)
            .background(Color.white.opacity(0.05))
            .overlay(alignment: .top) {
                Rectangle().fill(Color.white.opacity(0.1)).frame(height: 0.5)
            }
        }
    }

    private func deviceBezel(screenW: CGFloat, screenH: CGFloat) -> some View {
        VStack(spacing: 0) {
            // Верхня рамка з динаміком і камерою
            VStack(spacing: 6) {
                Circle()
                    .fill(Color(white: 0.18))
                    .frame(width: 6, height: 6)
                Capsule()
                    .fill(Color(white: 0.2))
                    .frame(width: 44, height: 4)
            }
            .frame(height: 40)

            // Екран гостя
            ZStack {
                GuestScreenView(controller: controller)
                    .frame(width: screenW, height: screenH)
                    .background(Color.black)

                if !controller.isRunning {
                    startOverlay
                }
            }
            .frame(width: screenW, height: screenH)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .stroke(Color.black.opacity(0.85), lineWidth: 1.5)
            )

            // Нижня рамка з кнопкою Home
            HomeButtonView { down in
                controller.sendButton(0, down: down)
            }
            .frame(height: 58)
        }
        .padding(.horizontal, 13)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.11), Color(white: 0.06), Color(white: 0.09)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.32), Color.white.opacity(0.08), Color.white.opacity(0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.6
                )
        )
        .shadow(color: .black.opacity(0.7), radius: 22, y: 10)
    }

    // MARK: - Повноекранний режим (чистий екран гостя)
    private var fullscreenLayout: some View {
        VStack(spacing: 8) {
            // Верхня зона (біля Dynamic Island)
            HStack {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { controller.isFullscreen = false }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .frame(width: 34, height: 34)
                        .background(Color.white.opacity(0.14), in: Circle())
                }

                Spacer()

                HStack(spacing: 6) {
                    Circle()
                        .fill(controller.isRunning ? (controller.isPaused ? .orange : .green) : .red)
                        .frame(width: 6, height: 6)
                    Text(controller.statusLine)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.white.opacity(0.75))
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.08), in: Capsule())

                Spacer()

                Menu {
                    Button(controller.isPaused ? "Продовжити" : "Пауза", systemImage: controller.isPaused ? "play.fill" : "pause.fill") {
                        controller.togglePause()
                    }
                    .disabled(!controller.isRunning)
                    Button(controller.isMuted ? "Увімкнути звук" : "Вимкнути звук", systemImage: controller.isMuted ? "speaker.wave.2" : "speaker.slash") {
                        controller.isMuted.toggle()
                    }
                    Button("Зберегти стан", systemImage: "square.and.arrow.down.on.square") {
                        controller.saveState()
                    }
                    .disabled(!controller.isRunning)
                    Divider()
                    Button("Вимкнути iOS", systemImage: "power", role: .destructive) {
                        controller.shutdownGuest()
                    }
                    .disabled(!controller.isRunning)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "ellipsis")
                        Text("Вихід").font(.caption2.weight(.semibold))
                            .hidden()
                            .frame(width: 0)
                    }
                    .font(.system(size: 15, weight: .bold))
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.14), in: Circle())
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.top, 2)

            // Екран гостя — 100% відкритий
            GuestScreenView(controller: controller)
                .aspectRatio(controller.guestSize, contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Нижня зона кнопок (над Home Indicator)
            HStack {
                BezelEdgeButton(icon: "power", size: 38, pill: false) { down in
                    controller.sendButton(1, down: down)
                }

                Spacer()

                HomeButtonView(size: 46) { down in
                    controller.sendButton(0, down: down)
                }

                Spacer()

                HStack(spacing: 2) {
                    BezelSideIconButton(icon: "minus", size: 34, background: .clear) { down in
                        controller.sendButton(3, down: down)
                    }
                    Rectangle()
                        .fill(Color.white.opacity(0.16))
                        .frame(width: 1, height: 18)
                    BezelSideIconButton(icon: "plus", size: 34, background: .clear) { down in
                        controller.sendButton(2, down: down)
                    }
                }
                .padding(.horizontal, 4)
                .background(Color.white.opacity(0.1), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 22)
            .padding(.bottom, 10)
        }
    }

    // MARK: - Стартова картка всередині екрана
    private var startOverlay: some View {
        VStack(spacing: 10) {
            if controller.isImporting {
                ProgressView()
                    .tint(accentTeal)
                Text("Імпортування...")
                    .font(.subheadline.weight(.medium))
            } else if let dev = controller.selectedDevice {
                Text(dev.name)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Text("\(dev.board) · \(dev.build)")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)

                if !controller.jitEnabled {
                    Text("Спочатку активуй JIT у StikDebug")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.center)

                    VStack(spacing: 6) {
                        if controller.hasStikDebug {
                            Button("Відкрити StikDebug") {
                                if let url = URL(string: "stikdebug://") {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(accentTeal)
                            .foregroundStyle(.black)
                        }
                        Button("Перевірити JIT") {
                            controller.refreshSystem()
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                } else {
                    Button {
                        controller.start(recover: dev.dirty)
                    } label: {
                        Label("Запустити", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(accentTeal)
                    .foregroundStyle(.black)
                    .padding(.top, 4)
                }
            } else {
                Text("Створи або імпортуй пристрій")
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                Text("Експортуй пристрій із Chestnut на ПК у .zip і натисни кнопку нижче")
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button {
                    showFileImporter = true
                } label: {
                    Label("Імпортувати (.zip)", systemImage: "plus.circle.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(accentTeal)
                .foregroundStyle(.black)
                .padding(.top, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: 230)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .foregroundStyle(.white)
    }

    // MARK: - Бокова панель Devices
    private var drawerOverlay: some View {
        ZStack(alignment: .leading) {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
                .onTapGesture { withAnimation(.easeOut(duration: 0.2)) { controller.showDrawer = false } }

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.white.opacity(0.12))
                        .frame(width: 24, height: 24)
                        .overlay(Image(systemName: "iphone").font(.caption2))
                    Text("Chestnut")
                        .font(.title3.weight(.bold))
                    Spacer()
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { controller.showDrawer = false }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                            .padding(8)
                    }
                }

                Text("DEVICES")
                    .font(.caption2.weight(.semibold))
                    .kerning(1.2)
                    .foregroundStyle(.secondary)

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(controller.devices) { dev in
                            let isSelected = dev.id == controller.selectedDevice?.id
                            Button {
                                controller.selectDevice(dev.id)
                                withAnimation(.easeOut(duration: 0.2)) { controller.showDrawer = false }
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: dev.board.hasPrefix("k") ? "ipad" : "iphone")
                                        .font(.title3)
                                        .foregroundStyle(isSelected ? accentTeal : .secondary)
                                        .frame(width: 26)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(dev.name)
                                            .font(.subheadline.weight(.medium))
                                            .lineLimit(1)
                                        Text("\(dev.board) · \(dev.build)")
                                            .font(.caption2.monospaced())
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    if isSelected {
                                        Circle()
                                            .fill(accentTeal)
                                            .frame(width: 8, height: 8)
                                    }
                                }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(isSelected ? accentTeal.opacity(0.12) : Color.white.opacity(0.04))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(isSelected ? accentTeal.opacity(0.55) : Color.white.opacity(0.06), lineWidth: 1)
                                )
                            }
                            .foregroundStyle(.white)
                        }
                    }
                }

                Button {
                    withAnimation(.easeOut(duration: 0.2)) { controller.showDrawer = false }
                    showFileImporter = true
                } label: {
                    Label("Add / Import device (.zip)", systemImage: "plus.circle")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(accentTeal)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 6)
                }

                Spacer()

                Divider().overlay(Color.white.opacity(0.1))

                Button {
                    withAnimation(.easeOut(duration: 0.2)) { controller.showDrawer = false }
                    controller.showSettings = true
                } label: {
                    Label("Settings", systemImage: "gearshape")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)
                }
            }
            .padding(16)
            .frame(width: 280)
            .frame(maxHeight: .infinity)
            .background(Color(red: 0.08, green: 0.085, blue: 0.1))
            .overlay(alignment: .trailing) {
                Rectangle().fill(Color.white.opacity(0.08)).frame(width: 1)
            }
            .foregroundStyle(.white)
            .transition(.move(edge: .leading))
        }
    }

    // MARK: - Модальні вікна
    private var statesSheet: some View {
        NavigationStack {
            List {
                if controller.isRunning {
                    Button {
                        controller.saveState()
                    } label: {
                        Label("Зберегти поточний стан", systemImage: "square.and.arrow.down.on.square")
                    }
                }
                if controller.states.isEmpty {
                    Text("Збережених станів поки немає")
                        .foregroundStyle(.secondary)
                }
                ForEach(controller.states) { st in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(st.name.isEmpty ? st.id : st.name)
                            Text(ByteCountFormatter.string(fromByteCount: Int64(st.bytes), countStyle: .file))
                                .font(.caption)
                                .foregroundStyle(.secondary)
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
            .navigationTitle("States")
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
                    if let dev = controller.selectedDevice {
                        LabeledContent("Пристрій", value: "\(dev.name) (\(dev.board))")
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") { controller.showSettings = false }
                }
            }
        }
    }

    private var jitBadge: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(controller.jitEnabled ? .green : .red)
                .frame(width: 6, height: 6)
            Text("JIT")
                .font(.caption.weight(.bold))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(
            (controller.jitEnabled ? Color.green : Color.red).opacity(0.16),
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .foregroundStyle(controller.jitEnabled ? .green : .red)
    }

    private func bottomBarButton(icon: String, title: String, enabled: Bool, tint: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                Text(title)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(enabled ? tint.opacity(0.92) : .white.opacity(0.32))
            .frame(maxWidth: .infinity)
        }
        .disabled(!enabled)
    }
}

// MARK: - Тактильні апаратні кнопки

private struct HomeButtonView: View {
    var size: CGFloat = 42
    let onChange: (Bool) -> Void
    @State private var pressed = false
    private let haptic = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: pressed ? [Color(white: 0.04), Color(white: 0.09)] : [Color(white: 0.09), Color(white: 0.03)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    Circle().stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.28), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
                )
            RoundedRectangle(cornerRadius: size * 0.08, style: .continuous)
                .stroke(Color.white.opacity(0.26), lineWidth: 1.2)
                .frame(width: size * 0.32, height: size * 0.32)
        }
        .frame(width: size, height: size)
        .scaleEffect(pressed ? 0.94 : 1.0)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !pressed {
                        pressed = true
                        haptic.impactOccurred()
                        onChange(true)
                    }
                }
                .onEnded { _ in
                    pressed = false
                    onChange(false)
                }
        )
    }
}

private struct BezelEdgeButton: View {
    let icon: String
    var size: CGFloat = 34
    var pill: Bool = false
    let onChange: (Bool) -> Void
    @State private var pressed = false
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(.white.opacity(pressed ? 1.0 : 0.85))
            .frame(width: pill ? size * 1.1 : size, height: pill ? size * 0.78 : size)
            .background(
                Color.white.opacity(pressed ? 0.22 : 0.1),
                in: Capsule()
            )
            .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
            .scaleEffect(pressed ? 0.94 : 1.0)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !pressed {
                            pressed = true
                            haptic.impactOccurred()
                            onChange(true)
                        }
                    }
                    .onEnded { _ in
                        pressed = false
                        onChange(false)
                    }
            )
    }
}

private struct BezelSideIconButton: View {
    let icon: String
    var size: CGFloat = 30
    var background: Color = Color.white.opacity(0.08)
    let onChange: (Bool) -> Void
    @State private var pressed = false
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(.white.opacity(pressed ? 1.0 : 0.85))
            .frame(width: size, height: size)
            .background(pressed ? Color.white.opacity(0.22) : background, in: Circle())
            .scaleEffect(pressed ? 0.93 : 1.0)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !pressed {
                            pressed = true
                            haptic.impactOccurred()
                            onChange(true)
                        }
                    }
                    .onEnded { _ in
                        pressed = false
                        onChange(false)
                    }
            )
    }
}
