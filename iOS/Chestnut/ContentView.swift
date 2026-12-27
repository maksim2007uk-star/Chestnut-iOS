import CoreGraphics
import SwiftUI
import UIKit
import UniformTypeIdentifiers

// MARK: - Локалізація (4 мови)

enum AppLanguage: String, CaseIterable, Identifiable {
    case uk, en, es, de
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .uk: return "Українська"
        case .en: return "English"
        case .es: return "Español"
        case .de: return "Deutsch"
        }
    }

    var flag: String {
        switch self {
        case .uk: return "🇺🇦"
        case .en: return "🇬🇧"
        case .es: return "🇪🇸"
        case .de: return "🇩🇪"
        }
    }
}

struct L10n {
    let lang: AppLanguage

    private func t(_ uk: String, _ en: String, _ es: String, _ de: String) -> String {
        switch lang {
        case .uk: return uk
        case .en: return en
        case .es: return es
        case .de: return de
        }
    }

    // Main bars
    var tools: String { t("Tools", "Tools", "Tools", "Tools") }
    var legacyStore: String { "Legacy Store" }
    var exit: String { t("Вихід", "Exit", "Salir", "Beenden") }
    var pause: String { t("Pause", "Pause", "Pausa", "Pause") }
    var resume: String { t("Resume", "Resume", "Reanudar", "Weiter") }
    var mute: String { t("Mute", "Mute", "Silenciar", "Stumm") }
    var fullScreen: String { t("Full screen", "Full screen", "Pantalla", "Vollbild") }
    var rotate: String { t("Rotate", "Rotate", "Girar", "Drehen") }
    var shortcuts: String { t("Shortcuts", "Shortcuts", "Atajos", "Kurzbef.") }

    // Panels
    var screenshot: String { t("Скрін", "Screenshot", "Captura", "Foto") }
    var inspect: String { "Inspect" }
    var states: String { "States" }
    var stop: String { "Stop" }
    var importLabel: String { "Import" }
    var files: String { "Files" }
    var apps: String { "Apps" }
    var info: String { "Info" }
    var logs: String { "Logs" }
    var ssh: String { "SSH" }

    // Drawer
    var devices: String { t("ПРИСТРОЇ", "DEVICES", "DISPOSITIVOS", "GERÄTE") }
    var addDevice: String { t("Додати / Імпортувати", "Add a device", "Añadir dispositivo", "Gerät hinzufügen") }
    var settings: String { t("Налаштування", "Settings", "Ajustes", "Einstellungen") }
    var rename: String { t("Перейменувати", "Rename", "Renombrar", "Umbenennen") }
    var delete: String { t("Видалити", "Delete", "Eliminar", "Löschen") }
    var cancel: String { t("Скасувати", "Cancel", "Cancelar", "Abbrechen") }
    var save: String { t("Зберегти", "Save", "Guardar", "Speichern") }
    var close: String { t("Закрити", "Close", "Cerrar", "Schließen") }
    var done: String { t("Готово", "Done", "Listo", "Fertig") }
    var ok: String { "OK" }
    var notice: String { t("Повідомлення", "Notice", "Aviso", "Hinweis") }

    // Start overlay
    var noDevicesTitle: String {
        t("Створи пристрій, щоб почати", "Create a device to begin", "Crea un dispositivo para empezar", "Gerät erstellen, um zu starten")
    }
    var noDevicesHint: String {
        t("Якщо немає створеного пристрою, імпортуй .zip із Chestnut на ПК через \"Add a device\".",
          "Import a prepared device (.zip) exported from Chestnut on your PC.",
          "Importa un dispositivo (.zip) exportado desde Chestnut en tu PC.",
          "Importiere ein vorbereitetes Gerät (.zip) aus Chestnut am PC.")
    }
    var importZip: String { t("Імпортувати (.zip)", "Import (.zip)", "Importar (.zip)", "Importieren (.zip)") }
    var importing: String { t("Імпортування...", "Importing...", "Importando...", "Importiere...") }
    var enableJitFirst: String {
        t("Спочатку активуй JIT у StikDebug", "Enable JIT in StikDebug first", "Activa JIT en StikDebug primero", "Aktiviere zuerst JIT in StikDebug")
    }
    var openStikDebug: String { t("Відкрити StikDebug", "Open StikDebug", "Abrir StikDebug", "StikDebug öffnen") }
    var recheckJit: String { t("Перевірити JIT", "Check JIT", "Comprobar JIT", "JIT prüfen") }
    var start: String { t("Запустити", "Start", "Iniciar", "Starten") }

    // Settings
    var language: String { t("Мова", "Language", "Idioma", "Sprache") }
    var sensorsAndAudio: String { t("Сенсори та звук", "Sensors & Audio", "Sensores y audio", "Sensoren & Audio") }
    var motionToggle: String { t("Гіроскоп + Акселерометр", "Gyroscope + Accelerometer", "Giroscopio + Acelerómetro", "Gyroskop + Beschleunigung") }
    var muteToggle: String { t("Вимкнути звук", "Mute Audio", "Silenciar audio", "Ton stumm") }
    var systemStatus: String { t("Стан системи", "System Status", "Estado del sistema", "Systemstatus") }
    var active: String { t("Активний", "Active", "Activo", "Aktiv") }
    var inactive: String { t("Вимкнений", "Inactive", "Inactivo", "Inaktiv") }

    // States
    var saveCurrentState: String { t("Зберегти поточний стан", "Save current state", "Guardar estado actual", "Aktuellen Zustand speichern") }
    var noStates: String { t("Збережених станів поки немає", "No save states yet", "Aún no hay estados guardados", "Noch keine Speicherstände") }
    var load: String { t("Завантажити", "Load", "Cargar", "Laden") }

    // Legacy Store
    var storeSearch: String { t("Пошук додатків або ігор...", "Search apps or games...", "Buscar apps o juegos...", "Apps oder Spiele suchen...") }
    var storeImportIpa: String { t("Додати .ipa файл", "Import .ipa file", "Importar archivo .ipa", ".ipa-Datei importieren") }
    var storeNote: String {
        t("Онлайн-каталог Legacy Store запрацює після підключення lighttouch-catalog і lighttouch-services у iOS-мості. Зараз ти можеш додавати свої .ipa файли у чергу Documents/IPAs.",
          "Online Legacy Store sync will activate once lighttouch-catalog and lighttouch-services are bridged into liblighttouch_ios.a. You can stage local .ipa files in Documents/IPAs now.",
          "La sincronización en línea de Legacy Store se activará al integrar lighttouch-catalog y lighttouch-services. Ahora puedes preparar archivos .ipa locales.",
          "Die Online-Synchronisierung des Legacy Store wird aktiv, sobald lighttouch-catalog und lighttouch-services eingebunden sind. Lokale .ipa-Dateien können bereits abgelegt werden.")
    }
    var stagedIpas: String { t("Підготовлені .ipa файли", "Staged .ipa files", "Archivos .ipa listos", "Bereite .ipa-Dateien") }
    var noStagedIpas: String { t("Поки немає жодного .ipa файлу", "No .ipa files staged yet", "Sin archivos .ipa", "Keine .ipa-Dateien vorhanden") }

    // Tools dialogs
    var refresh: String { t("Оновити", "Refresh", "Actualizar", "Aktualisieren") }
    var copy: String { t("Копіювати", "Copy", "Copiar", "Kopieren") }
    var clear: String { t("Очистити", "Clear", "Limpiar", "Leeren") }
    var emptyLog: String { t("Лог порожній", "Log is empty", "El registro está vacío", "Protokoll ist leer") }
    var noFiles: String { t("Папка Documents порожня", "Documents folder is empty", "La carpeta Documents está vacía", "Ordner Documents ist leer") }
    var sshTitle: String { "SSH & Network" }
    var sshNote: String {
        t("Локальний SSH/USB-проксі стане доступним після увімкнення NetworkBoot / usbmuxd у iOS-мості.",
          "Local SSH/USB proxy becomes available once NetworkBoot / usbmuxd is enabled in the iOS bridge.",
          "El proxy local SSH/USB estará disponible al activar NetworkBoot / usbmuxd.",
          "Lokaler SSH/USB-Proxy wird verfügbar, sobald NetworkBoot / usbmuxd aktiviert ist.")
    }
    var screenshotSaved: String { t("Скріншот збережено в Documents/Screenshots", "Screenshot saved to Documents/Screenshots", "Captura guardada en Documents/Screenshots", "Screenshot in Documents/Screenshots gespeichert") }
    var screenshotNoFrame: String { t("Немає активного кадру для скріншота", "No active frame to capture", "No hay fotograma activo", "Kein aktiver Frame vorhanden") }
    var stopConfirmTitle: String { t("Зупинити пристрій?", "Stop device?", "¿Detener dispositivo?", "Gerät stoppen?") }
    var stopConfirmMsg: String { t("QEMU надішле команду вимкнення гостьовій iOS.", "Sends a shutdown signal to the guest iOS.", "Envía una señal de apagado al iOS invitado.", "Sendet ein Herunterfahren-Signal an das Gast-iOS.") }
    var deviceNamePlaceholder: String { t("Нова назва", "New name", "Nuevo nombre", "Neuer Name") }
    var restartHint: String { t("Перезапусти додаток для повторного запуску", "Restart app to boot again", "Reinicia la app para arrancar de nuevo", "App neu starten für neuen Start") }
}

private enum ToolSheet: String, Identifiable {
    case legacyStore, files, apps, info, logs, ssh, inspect, shortcutsMenu
    var id: String { rawValue }
}

private enum ImportKind {
    case deviceZip, ipaFile
}

// MARK: - Основний View

struct ContentView: View {
    @ObservedObject var controller: EmulatorController
    @AppStorage("appLanguage") private var appLanguageRaw: String = AppLanguage.uk.rawValue

    @State private var showFileImporter = false
    @State private var importKind: ImportKind = .deviceZip
    @State private var showShortcutsBar = false
    @State private var showToolsBar = false
    @State private var activeSheet: ToolSheet?
    @State private var rotationQuarterTurns = 0
    @State private var renameTarget: DeviceItem?
    @State private var renameText = ""
    @State private var showStopConfirm = false

    private let bg = Color(red: 0.045, green: 0.047, blue: 0.058)
    private let panel = Color(red: 0.10, green: 0.105, blue: 0.125)
    private let accent = Color(red: 0.25, green: 0.78, blue: 0.70)

    private var lang: AppLanguage { AppLanguage(rawValue: appLanguageRaw) ?? .uk }
    private var l: L10n { L10n(lang: lang) }

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()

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
            allowedContentTypes: importKind == .deviceZip ? [.zip, .archive, .data, .item] : [.data, .item],
            allowsMultipleSelection: false
        ) { result in
            guard case .success(let urls) = result, let url = urls.first else { return }
            if importKind == .deviceZip {
                controller.importDevice(url: url)
            } else {
                stageIpaFile(from: url)
            }
        }
        .sheet(isPresented: $controller.showStates) {
            statesSheet
        }
        .sheet(isPresented: $controller.showSettings) {
            settingsSheet
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .legacyStore:
                LegacyStoreSheet(l: l, accent: accent) {
                    importKind = .ipaFile
                    showFileImporter = true
                }
            case .files:
                FilesBrowserSheet(l: l)
            case .apps:
                LegacyStoreSheet(l: l, accent: accent, initialFilter: "My IPAs") {
                    importKind = .ipaFile
                    showFileImporter = true
                }
            case .info:
                DeviceInfoSheet(controller: controller, l: l)
            case .logs:
                LogsViewerSheet(controller: controller, l: l)
            case .ssh:
                SshInfoSheet(controller: controller, l: l)
            case .inspect:
                InspectSheet(controller: controller, l: l)
            case .shortcutsMenu:
                ShortcutsSheet(controller: controller, l: l)
            }
        }
        .alert(l.rename, isPresented: Binding(
            get: { renameTarget != nil },
            set: { if !$0 { renameTarget = nil } }
        )) {
            TextField(l.deviceNamePlaceholder, text: $renameText)
            Button(l.cancel, role: .cancel) { renameTarget = nil }
            Button(l.save) {
                if let target = renameTarget {
                    renameDevice(id: target.id, newName: renameText)
                }
                renameTarget = nil
            }
        }
        .confirmationDialog(l.stopConfirmTitle, isPresented: $showStopConfirm, titleVisibility: .visible) {
            Button(l.stop, role: .destructive) { controller.shutdownGuest() }
            Button(l.cancel, role: .cancel) {}
        } message: {
            Text(l.stopConfirmMsg)
        }
        .alert(l.notice, isPresented: Binding(
            get: { controller.errorMessage != nil },
            set: { if !$0 { controller.errorMessage = nil } }
        )) {
            Button(l.ok, role: .cancel) {}
        } message: {
            Text(controller.errorMessage ?? "")
        }
    }

    // MARK: - Звичайний режим (Хост)

    private var hostLayout: some View {
        VStack(spacing: 0) {
            // Верхня панель (як на референсі: ≡ | Chestnut | Tools | Legacy Store)
            HStack(spacing: 8) {
                Button {
                    withAnimation(.easeOut(duration: 0.22)) { controller.showDrawer = true }
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                }

                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(Color.white.opacity(0.14))
                        .frame(width: 16, height: 16)
                        .overlay(Image(systemName: "iphone").font(.system(size: 9, weight: .bold)))
                    Text("Chestnut")
                        .font(.system(size: 16, weight: .semibold))
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Button {
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.85)) {
                        showToolsBar.toggle()
                        if showToolsBar { showShortcutsBar = false }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "wrench.and.screwdriver")
                            .font(.system(size: 11, weight: .semibold))
                        Text(l.tools)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(
                        showToolsBar ? accent.opacity(0.22) : Color.white.opacity(0.08),
                        in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(showToolsBar ? accent.opacity(0.55) : Color.white.opacity(0.12), lineWidth: 1)
                    )
                }

                Button {
                    activeSheet = .legacyStore
                } label: {
                    Text(l.legacyStore)
                        .font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        )
                }

                jitDot
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            .padding(.bottom, 6)
            .foregroundStyle(.white)

            if showToolsBar {
                toolsStrip
                    .padding(.horizontal, 12)
                    .padding(.bottom, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            // Центр: віртуальний пристрій строго по центру
            GeometryReader { geo in
                let isQuarterTurn = rotationQuarterTurns % 2 == 1
                let rawRatio = max(0.45, min(2.0, controller.guestSize.width / max(controller.guestSize.height, 1)))
                let effectiveRatio = isQuarterTurn ? (1.0 / rawRatio) : rawRatio
                let maxW = max(140, geo.size.width - 116)
                let maxH = max(180, geo.size.height - 156)
                let bezelScreenW = min(maxW, maxH * effectiveRatio)
                let bezelScreenH = bezelScreenW / effectiveRatio

                ZStack {
                    deviceBezel(screenW: bezelScreenW, screenH: bezelScreenH, rotated: isQuarterTurn)
                        // Power прямо на верхньому правому торці
                        .overlay(alignment: .topTrailing) {
                            BezelEdgeButton(icon: "power", size: 30, pill: true) { down in
                                controller.sendButton(1, down: down)
                            }
                            .offset(x: -18, y: -35)
                        }
                        // Гучність / Mute прикріплені зліва без зміщення центру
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
                            .offset(x: -44, y: -bezelScreenH * 0.2)
                        }
                        // Кабель знизу (як у референсі)
                        .overlay(alignment: .bottom) {
                            VStack(spacing: 0) {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(Color(white: 0.24))
                                    .frame(width: 34, height: 14)
                                Rectangle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(white: 0.22), Color.clear],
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
                .padding(.top, 14)
                .padding(.bottom, 18)
            }

            // Випадаюча панель Shortcuts (над нижньою панеллю, як у референсі)
            if showShortcutsBar {
                shortcutsStrip
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // Нижня панель керування (5 іконок як у референсі)
            HStack(spacing: 0) {
                bottomBarButton(
                    icon: controller.isPaused ? "play.fill" : "pause.fill",
                    title: controller.isPaused ? l.resume : l.pause,
                    enabled: controller.isRunning
                ) {
                    controller.togglePause()
                }

                bottomBarButton(
                    icon: controller.isMuted ? "speaker.slash" : "speaker.wave.2",
                    title: l.mute,
                    enabled: true,
                    tint: controller.isMuted ? .orange : .white
                ) {
                    controller.isMuted.toggle()
                }

                bottomBarButton(
                    icon: "arrow.up.left.and.arrow.down.right",
                    title: l.fullScreen,
                    enabled: true
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showShortcutsBar = false
                        showToolsBar = false
                        controller.isFullscreen = true
                    }
                }

                bottomBarButton(
                    icon: "rotate.right",
                    title: l.rotate,
                    enabled: true
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        rotationQuarterTurns = (rotationQuarterTurns + 1) % 4
                    }
                }

                bottomBarButton(
                    icon: showShortcutsBar ? "chevron.down.circle.fill" : "circle.dashed",
                    title: l.shortcuts,
                    enabled: true,
                    tint: showShortcutsBar ? accent : .white
                ) {
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.85)) {
                        showShortcutsBar.toggle()
                        if showShortcutsBar { showToolsBar = false }
                    }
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

    // MARK: - Панелі Tools і Shortcuts (у стилі референсу)

    private var toolsStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "wrench.and.screwdriver")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(accent)
                Text(l.tools)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                Spacer()
            }
            HStack(spacing: 6) {
                stripChip(l.importLabel, icon: "square.and.arrow.down") {
                    showToolsBar = false
                    importKind = .deviceZip
                    showFileImporter = true
                }
                stripChip(l.files, icon: "folder") {
                    showToolsBar = false
                    activeSheet = .files
                }
                stripChip(l.apps, icon: "square.grid.2x2") {
                    showToolsBar = false
                    activeSheet = .apps
                }
                stripChip(l.info, icon: "info.circle") {
                    showToolsBar = false
                    activeSheet = .info
                }
                stripChip(l.logs, icon: "doc.text") {
                    showToolsBar = false
                    activeSheet = .logs
                }
                stripChip(l.ssh, icon: "terminal", highlighted: true) {
                    showToolsBar = false
                    activeSheet = .ssh
                }
            }
        }
        .padding(10)
        .background(panel.opacity(0.95), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private var shortcutsStrip: some View {
        HStack(spacing: 6) {
            shortcutTile(icon: "command", title: l.shortcuts) {
                showShortcutsBar = false
                activeSheet = .shortcutsMenu
            }
            shortcutTile(icon: "camera", title: l.screenshot) {
                showShortcutsBar = false
                captureScreenshot()
            }
            shortcutTile(icon: "waveform.path.ecg", title: l.inspect) {
                showShortcutsBar = false
                activeSheet = .inspect
            }
            shortcutTile(icon: "list.bullet.rectangle", title: l.states) {
                showShortcutsBar = false
                controller.refreshStates()
                controller.showStates = true
            }
            shortcutTile(icon: "stop.circle", title: l.stop, tint: .red) {
                showShortcutsBar = false
                if controller.isRunning {
                    showStopConfirm = true
                }
            }
        }
        .padding(8)
        .background(panel.opacity(0.96), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private func stripChip(_ title: String, icon: String, highlighted: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(title)
                    .font(.system(size: 9.5, weight: .semibold))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(
                highlighted ? accent.opacity(0.85) : Color.white.opacity(0.08),
                in: RoundedRectangle(cornerRadius: 9, style: .continuous)
            )
            .foregroundStyle(highlighted ? Color.black : Color.white.opacity(0.92))
        }
    }

    private func shortcutTile(icon: String, title: String, tint: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.system(size: 9.5, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(tint.opacity(0.92))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
    }

    // MARK: - Рамка віртуального пристрою

    private func deviceBezel(screenW: CGFloat, screenH: CGFloat, rotated: Bool) -> some View {
        VStack(spacing: 0) {
            // Верхній ободок із динаміком і камерою
            VStack(spacing: 6) {
                Circle()
                    .fill(Color(white: 0.19))
                    .frame(width: 6, height: 6)
                Capsule()
                    .fill(Color(white: 0.21))
                    .frame(width: 44, height: 4)
            }
            .frame(height: 40)

            // Екран гостя
            ZStack {
                GuestScreenView(controller: controller)
                    .frame(width: rotated ? screenH : screenW, height: rotated ? screenW : screenH)
                    .rotationEffect(.degrees(Double(rotationQuarterTurns * 90)))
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
                    .stroke(Color.black.opacity(0.9), lineWidth: 1.5)
            )

            // Нижній ободок із кнопкою Home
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
                        colors: [Color(white: 0.12), Color(white: 0.055), Color(white: 0.09)],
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
                    lineWidth: 1.5
                )
        )
        .shadow(color: .black.opacity(0.75), radius: 22, y: 10)
    }

    // MARK: - Повноекранний режим (чистий екран гостя без перекриття)

    private var fullscreenLayout: some View {
        VStack(spacing: 8) {
            // Верхня safe area панель (X + статус + Tools + Вихід)
            HStack(spacing: 10) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showToolsBar = false
                        controller.isFullscreen = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .frame(width: 34, height: 34)
                        .background(Color.white.opacity(0.14), in: Circle())
                }

                Spacer()

                HStack(spacing: 6) {
                    Circle()
                        .fill(controller.isRunning ? (controller.isPaused ? .orange : accent) : .red)
                        .frame(width: 6, height: 6)
                    Text(controller.statusLine)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.white.opacity(0.8))
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.08), in: Capsule())

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.85)) {
                        showToolsBar.toggle()
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "wrench.and.screwdriver")
                            .font(.caption2.weight(.semibold))
                        Text(l.exit)
                            .font(.caption2.weight(.semibold))
                            .hidden()
                            .frame(width: 0)
                    }
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.14), in: Circle())
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.top, 2)

            if showToolsBar {
                toolsStrip
                    .padding(.horizontal, 14)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            // Екран гостя — 100% відкритий
            GuestScreenView(controller: controller)
                .aspectRatio(controller.guestSize, contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Нижня safe area панель кнопок (Power / Home / Vol - +)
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
                    .tint(accent)
                Text(l.importing)
                    .font(.subheadline.weight(.medium))
            } else if let dev = controller.selectedDevice {
                Text(dev.name)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                Text("\(dev.board) · \(dev.build)")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)

                if !controller.jitEnabled {
                    Text(l.enableJitFirst)
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.center)

                    VStack(spacing: 6) {
                        if controller.hasStikDebug {
                            Button(l.openStikDebug) {
                                if let url = URL(string: "stikdebug://") {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(accent)
                            .foregroundStyle(.black)
                        }
                        Button(l.recheckJit) {
                            controller.refreshSystem()
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                } else if controller.startedOnceInProcess {
                    Text(l.restartHint)
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .multilineTextAlignment(.center)
                } else {
                    Button {
                        controller.start(recover: dev.dirty)
                    } label: {
                        Label(l.start, systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(accent)
                    .foregroundStyle(.black)
                    .padding(.top, 2)
                }
            } else {
                Text(l.noDevicesTitle)
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                Text(l.noDevicesHint)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button {
                    importKind = .deviceZip
                    showFileImporter = true
                } label: {
                    Label(l.importZip, systemImage: "plus.circle.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(accent)
                .foregroundStyle(.black)
                .padding(.top, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: 235)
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
            Color.black.opacity(0.62)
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

                Text(l.devices)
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
                                        .foregroundStyle(isSelected ? accent : .secondary)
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
                                            .fill(accent)
                                            .frame(width: 8, height: 8)
                                    }
                                }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(isSelected ? accent.opacity(0.12) : Color.white.opacity(0.04))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(isSelected ? accent.opacity(0.55) : Color.white.opacity(0.06), lineWidth: 1)
                                )
                            }
                            .foregroundStyle(.white)
                            .contextMenu {
                                Button(l.rename, systemImage: "pencil") {
                                    renameText = dev.name
                                    renameTarget = dev
                                }
                                Button(l.delete, systemImage: "trash", role: .destructive) {
                                    deleteDevice(id: dev.id)
                                }
                            }
                        }
                    }
                }

                Button {
                    withAnimation(.easeOut(duration: 0.2)) { controller.showDrawer = false }
                    importKind = .deviceZip
                    showFileImporter = true
                } label: {
                    Label(l.addDevice, systemImage: "plus.circle")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(accent)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 6)
                }

                Spacer()

                Divider().overlay(Color.white.opacity(0.1))

                Button {
                    withAnimation(.easeOut(duration: 0.2)) { controller.showDrawer = false }
                    controller.showSettings = true
                } label: {
                    Label(l.settings, systemImage: "gearshape")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)
                }
            }
            .padding(16)
            .frame(width: 280)
            .frame(maxHeight: .infinity)
            .background(Color(red: 0.08, green: 0.085, blue: 0.10))
            .overlay(alignment: .trailing) {
                Rectangle().fill(Color.white.opacity(0.08)).frame(width: 1)
            }
            .foregroundStyle(.white)
            .transition(.move(edge: .leading))
        }
    }

    // MARK: - States & Settings

    private var statesSheet: some View {
        NavigationStack {
            List {
                if controller.isRunning {
                    Button {
                        controller.saveState()
                    } label: {
                        Label(l.saveCurrentState, systemImage: "square.and.arrow.down.on.square")
                    }
                }
                if controller.states.isEmpty {
                    Text(l.noStates).foregroundStyle(.secondary)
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
                        if !controller.isRunning && controller.jitEnabled && !controller.startedOnceInProcess {
                            Button(l.load) {
                                controller.showStates = false
                                controller.start(recover: false, loadState: st.id)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .swipeActions {
                        Button(l.delete, role: .destructive) {
                            if let id = controller.selectedDevice?.id {
                                deleteState(deviceId: id, stateId: st.id)
                            }
                        }
                    }
                }
            }
            .navigationTitle(l.states)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.close) { controller.showStates = false }
                }
            }
        }
    }

    private var settingsSheet: some View {
        NavigationStack {
            Form {
                Section(l.language) {
                    Picker(l.language, selection: $appLanguageRaw) {
                        ForEach(AppLanguage.allCases) { item in
                            Text("\(item.flag) \(item.displayName)").tag(item.rawValue)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                Section(l.sensorsAndAudio) {
                    Toggle(l.motionToggle, isOn: $controller.motionEnabled)
                    Toggle(l.muteToggle, isOn: $controller.isMuted)
                }
                Section(l.systemStatus) {
                    LabeledContent("JIT", value: controller.jitEnabled ? l.active : l.inactive)
                    LabeledContent("Status", value: controller.statusLine)
                    if let dev = controller.selectedDevice {
                        LabeledContent("Device", value: "\(dev.name) (\(dev.board))")
                    }
                }
            }
            .navigationTitle(l.settings)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.done) { controller.showSettings = false }
                }
            }
        }
    }

    // MARK: - Допоміжні елементи та дії

    private var jitDot: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(controller.jitEnabled ? Color.green : Color.red)
                .frame(width: 6, height: 6)
            Text("JIT")
                .font(.system(size: 10, weight: .bold))
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 6)
        .background(
            (controller.jitEnabled ? Color.green : Color.red).opacity(0.15),
            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
        )
        .foregroundStyle(controller.jitEnabled ? .green : .red)
    }

    private func bottomBarButton(icon: String, title: String, enabled: Bool, tint: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .medium))
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(enabled ? tint.opacity(0.92) : .white.opacity(0.32))
            .frame(maxWidth: .infinity)
        }
        .disabled(!enabled)
    }

    private func renameDevice(id: String, newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var errPtr: UnsafeMutablePointer<CChar>?
        if lt_ios_rename_device(id, trimmed, &errPtr) {
            controller.refreshDevices()
        } else {
            controller.errorMessage = takeCError(errPtr)
        }
    }

    private func deleteDevice(id: String) {
        var errPtr: UnsafeMutablePointer<CChar>?
        if lt_ios_delete_device(id, &errPtr) {
            controller.refreshDevices()
        } else {
            controller.errorMessage = takeCError(errPtr)
        }
    }

    private func deleteState(deviceId: String, stateId: String) {
        var errPtr: UnsafeMutablePointer<CChar>?
        if lt_ios_delete_state(deviceId, stateId, &errPtr) {
            controller.refreshStates()
        } else {
            controller.errorMessage = takeCError(errPtr)
        }
    }

    private func stageIpaFile(from url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("IPAs", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let dest = dir.appendingPathComponent(url.lastPathComponent)
            if FileManager.default.fileExists(atPath: dest.path) {
                try FileManager.default.removeItem(at: dest)
            }
            try FileManager.default.copyItem(at: url, to: dest)
            activeSheet = .legacyStore
        } catch {
            controller.errorMessage = error.localizedDescription
        }
    }

    private func captureScreenshot() {
        var buf = [UInt8](repeating: 0, count: 1920 * 1080 * 4)
        var meta = LtIosFrameMeta(width: 0, height: 0, stride: 0, sequence: 0)
        var since: UInt64 = 0
        let copied = buf.withUnsafeMutableBytes { raw -> Int32 in
            guard let ptr = raw.baseAddress?.assumingMemoryBound(to: UInt8.self) else { return 0 }
            return lt_ios_copy_frame(ptr, UInt32(raw.count), &since, &meta, nil)
        }
        guard copied == 1, meta.width > 0, meta.height > 0 else {
            controller.errorMessage = l.screenshotNoFrame
            return
        }
        let w = Int(meta.width), h = Int(meta.height), stride = Int(meta.stride)
        let data = Data(buf.prefix(stride * h))
        guard let provider = CGDataProvider(data: data as CFData),
              let cgImage = CGImage(
                width: w,
                height: h,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: stride,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue),
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent
              ),
              let png = UIImage(cgImage: cgImage).pngData() else {
            controller.errorMessage = l.screenshotNoFrame
            return
        }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("Screenshots", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("Chestnut-\(Int(Date().timeIntervalSince1970)).png")
        do {
            try png.write(to: file)
            controller.errorMessage = l.screenshotSaved
        } catch {
            controller.errorMessage = error.localizedDescription
        }
    }

    private func takeCError(_ ptr: UnsafeMutablePointer<CChar>?) -> String? {
        guard let ptr else { return nil }
        let s = String(cString: ptr)
        lt_ios_free_string(ptr)
        return s
    }
}

// MARK: - Legacy Store & Tools Sheets

private struct LegacyStoreSheet: View {
    let l: L10n
    let accent: Color
    var initialFilter: String = "All"
    let onImportIpa: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var query = ""
    @State private var filter = "All"
    @State private var ipas: [URL] = []

    private let filters = ["All", "Games", "Utilities", "My IPAs"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(filters, id: \.self) { f in
                            Button(f) { filter = f }
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(filter == f ? accent : Color.white.opacity(0.08), in: Capsule())
                                .foregroundStyle(filter == f ? Color.black : Color.white)
                        }
                    }
                    .padding(.horizontal)
                }

                List {
                    Section {
                        Text(l.storeNote)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                onImportIpa()
                            }
                        } label: {
                            Label(l.storeImportIpa, systemImage: "plus.app.fill")
                                .foregroundStyle(accent)
                        }
                    }

                    Section(l.stagedIpas) {
                        let shown = ipas.filter { query.isEmpty || $0.lastPathComponent.localizedCaseInsensitiveContains(query) }
                        if shown.isEmpty {
                            Text(l.noStagedIpas).foregroundStyle(.secondary)
                        }
                        ForEach(shown, id: \.self) { url in
                            HStack {
                                Image(systemName: "app.dashed")
                                    .foregroundStyle(accent)
                                Text(url.lastPathComponent)
                                    .font(.subheadline)
                                Spacer()
                                ShareLink(item: url) {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.caption)
                                }
                            }
                            .swipeActions {
                                Button(l.delete, role: .destructive) {
                                    try? FileManager.default.removeItem(at: url)
                                    reload()
                                }
                            }
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: l.storeSearch)
            .navigationTitle(l.legacyStore)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.close) { dismiss() }
                }
            }
            .onAppear {
                filter = initialFilter
                reload()
            }
        }
    }

    private func reload() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("IPAs", isDirectory: true)
        ipas = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil))?
            .sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) ?? []
    }
}

private struct LogsViewerSheet: View {
    @ObservedObject var controller: EmulatorController
    let l: L10n
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSource = 0
    @State private var text = ""

    private var chestnutLogURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("chestnut.log")
    }

    private var serialLogURL: URL? {
        guard let id = controller.selectedDevice?.id,
              let rootPtr = lt_ios_data_root() else { return nil }
        let root = String(cString: rootPtr)
        lt_ios_free_string(rootPtr)
        return URL(fileURLWithPath: root)
            .appendingPathComponent("logs")
            .appendingPathComponent("\(id)-serial.log")
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                Picker("Log", selection: $selectedSource) {
                    Text("chestnut.log").tag(0)
                    Text("serial.log").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .onChange(of: selectedSource) { _ in load() }

                ScrollView {
                    Text(text.isEmpty ? l.emptyLog : text)
                        .font(.caption.monospaced())
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                        .padding()
                }
                .background(Color.black.opacity(0.4))

                HStack {
                    Button(l.refresh) { load() }.buttonStyle(.bordered)
                    Button(l.copy) { UIPasteboard.general.string = text }.buttonStyle(.bordered)
                    Spacer()
                    Button(l.clear, role: .destructive) {
                        let url = selectedSource == 0 ? chestnutLogURL : serialLogURL
                        if let url { try? "".write(to: url, atomically: true, encoding: .utf8) }
                        load()
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
            .navigationTitle(l.logs)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.close) { dismiss() }
                }
            }
            .onAppear { load() }
        }
    }

    private func load() {
        let url = selectedSource == 0 ? chestnutLogURL : serialLogURL
        guard let url, let raw = try? String(contentsOf: url, encoding: .utf8) else {
            text = ""
            return
        }
        text = String(raw.suffix(24_000))
    }
}

private struct FilesBrowserSheet: View {
    let l: L10n
    @Environment(\.dismiss) private var dismiss
    @State private var items: [URL] = []

    var body: some View {
        NavigationStack {
            List {
                if items.isEmpty {
                    Text(l.noFiles).foregroundStyle(.secondary)
                }
                ForEach(items, id: \.self) { url in
                    let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                    let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                    HStack {
                        Image(systemName: isDir ? "folder.fill" : "doc")
                            .foregroundStyle(isDir ? .yellow : .secondary)
                        VStack(alignment: .leading) {
                            Text(url.lastPathComponent).font(.subheadline)
                            if !isDir {
                                Text(ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file))
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        if !isDir {
                            ShareLink(item: url) { Image(systemName: "square.and.arrow.up") }
                        }
                    }
                    .swipeActions {
                        Button(l.delete, role: .destructive) {
                            try? FileManager.default.removeItem(at: url)
                            reload()
                        }
                    }
                }
            }
            .navigationTitle(l.files)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.close) { dismiss() }
                }
            }
            .onAppear { reload() }
        }
    }

    private func reload() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        items = (try? FileManager.default.contentsOfDirectory(at: docs, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey]))?
            .sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) ?? []
    }
}

private struct DeviceInfoSheet: View {
    @ObservedObject var controller: EmulatorController
    let l: L10n
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                if let dev = controller.selectedDevice {
                    Section("Guest") {
                        LabeledContent("Name", value: dev.name)
                        LabeledContent("Board", value: dev.board)
                        LabeledContent("Build", value: dev.build)
                        LabeledContent("BootROM", value: dev.has_bootrom ? "Yes" : "No")
                        LabeledContent("Guest Tools", value: dev.has_guest_package ? "Yes" : "No")
                        LabeledContent("Dirty", value: dev.dirty ? "Yes" : "No")
                    }
                }
                Section("Host") {
                    LabeledContent("Model", value: UIDevice.current.model)
                    LabeledContent("iOS", value: UIDevice.current.systemVersion)
                    LabeledContent("JIT", value: controller.jitEnabled ? l.active : l.inactive)
                    let engineSize = (try? FileManager.default.attributesOfItem(atPath: controller.enginePath)[.size] as? NSNumber)?.int64Value ?? 0
                    LabeledContent("Engine", value: engineSize > 0 ? ByteCountFormatter.string(fromByteCount: engineSize, countStyle: .file) : "Missing")
                }
                if let ptr = lt_ios_data_root() {
                    let root = String(cString: ptr)
                    Section("Data Root") {
                        Text(root)
                            .font(.caption.monospaced())
                            .textSelection(.enabled)
                            .onAppear { lt_ios_free_string(ptr) }
                    }
                }
            }
            .navigationTitle(l.info)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.close) { dismiss() }
                }
            }
        }
    }
}

private struct SshInfoSheet: View {
    @ObservedObject var controller: EmulatorController
    let l: L10n
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section(l.sshTitle) {
                    Text(l.sshNote).font(.callout).foregroundStyle(.secondary)
                    LabeledContent("Status", value: controller.isRunning ? "VM Running" : "Stopped")
                    LabeledContent("Port", value: "22 (via usbmuxd / proxy)")
                }
            }
            .navigationTitle(l.ssh)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.close) { dismiss() }
                }
            }
        }
    }
}

private struct InspectSheet: View {
    @ObservedObject var controller: EmulatorController
    let l: L10n
    @Environment(\.dismiss) private var dismiss
    @State private var status = LtIosStatus(state: 0, engine_ready: false, display_sleeping: false, storage_failed: false, guest_shutdown_confirmed: false, dirty: false, engine_exit: 0, frames: 0)
    @State private var pollTimer: Timer?

    var body: some View {
        NavigationStack {
            Form {
                Section("Runtime") {
                    LabeledContent("State", value: stateName(status.state))
                    LabeledContent("Engine Ready", value: status.engine_ready ? "Yes" : "No")
                    LabeledContent("Display Sleeping", value: status.display_sleeping ? "Yes" : "No")
                    LabeledContent("Storage Failed", value: status.storage_failed ? "Yes" : "No")
                    LabeledContent("Dirty", value: status.dirty ? "Yes" : "No")
                    LabeledContent("Frames", value: "\(status.frames)")
                    LabeledContent("Resolution", value: "\(Int(controller.guestSize.width)) × \(Int(controller.guestSize.height))")
                    LabeledContent("Exit Code", value: "\(status.engine_exit)")
                }
            }
            .navigationTitle(l.inspect)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.close) { dismiss() }
                }
            }
            .onAppear {
                _ = lt_ios_poll_status(&status, nil)
                pollTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                    _ = lt_ios_poll_status(&status, nil)
                }
            }
            .onDisappear {
                pollTimer?.invalidate()
                pollTimer = nil
            }
        }
    }

    private func stateName(_ s: Int32) -> String {
        switch s {
        case 0: return "Stopped"
        case 1: return "Starting"
        case 2: return "Running"
        case 3: return "Paused"
        case 4: return "Stopping"
        case 5: return "Failed"
        default: return "Unknown (\(s))"
        }
    }
}

private struct ShortcutsSheet: View {
    @ObservedObject var controller: EmulatorController
    let l: L10n
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Button("Double Home (App Switcher)") {
                    tap(0)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) { tap(0) }
                    dismiss()
                }
                Button("Power + Home (Guest Screenshot)") {
                    controller.sendButton(1, down: true)
                    controller.sendButton(0, down: true)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        controller.sendButton(0, down: false)
                        controller.sendButton(1, down: false)
                    }
                    dismiss()
                }
                Button("Press Home") { tap(0); dismiss() }
                Button("Press Power") { tap(1); dismiss() }
                Button("Volume Up") { tap(2); dismiss() }
                Button("Volume Down") { tap(3); dismiss() }
            }
            .navigationTitle(l.shortcuts)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(l.close) { dismiss() }
                }
            }
        }
    }

    private func tap(_ id: UInt32) {
        controller.sendButton(id, down: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            controller.sendButton(id, down: false)
        }
    }
}

// MARK: - Тактильні кнопки корпусу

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
                        colors: pressed ? [Color(white: 0.03), Color(white: 0.09)] : [Color(white: 0.09), Color(white: 0.03)],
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
            .frame(width: pill ? size * 1.15 : size, height: pill ? size * 0.78 : size)
            .background(Color.white.opacity(pressed ? 0.22 : 0.10), in: Capsule())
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
