import Foundation
import SwiftUI
import UIKit

struct DeviceItem: Identifiable, Decodable, Equatable {
    let id: String
    let name: String
    let board: String
    let build: String
    let selected: Bool
    let dirty: Bool
    let has_bootrom: Bool
    let has_guest_package: Bool
}

struct SaveStateItem: Identifiable, Decodable {
    let id: String
    let name: String
    let app: String
    let created_ms: Int64
    let bytes: UInt64
}

final class EmulatorController: ObservableObject {
    @Published var devices: [DeviceItem] = []
    @Published var states: [SaveStateItem] = []
    @Published var selectedId: String?
    @Published var guestSize = CGSize(width: 320, height: 480)
    @Published var jitEnabled = lt_is_jit_enabled()
    @Published var hasStikDebug = false
    @Published var isRunning = false
    @Published var isPaused = false
    @Published var isMuted = false { didSet { audio.isMuted = isMuted } }
    @Published var isFullscreen = false
    @Published var motionEnabled = true { didSet { updateMotion() } }
    @Published var showDrawer = false
    @Published var showStates = false
    @Published var showSettings = false
    @Published var isImporting = false
    @Published var errorMessage: String?
    @Published var statusLine = "Готово до запуску"
    @Published var startedOnceInProcess = false

    private let audio = AudioOutput()
    private let motion = MotionBridge()
    private var timer: Timer?
    private var lastVibratorPulses: UInt64 = 0
    private let haptic = UIImpactFeedbackGenerator(style: .medium)

    var enginePath: String {
        (Bundle.main.privateFrameworksPath ?? Bundle.main.bundlePath) + "/libqemu-arm.dylib"
    }

    var selectedDevice: DeviceItem? {
        devices.first { $0.id == selectedId } ?? devices.first
    }

    init() {
        refreshSystem()
        refreshDevices()
    }

    func refreshSystem() {
        jitEnabled = lt_is_jit_enabled()
        if let url = URL(string: "stikdebug://") {
            hasStikDebug = UIApplication.shared.canOpenURL(url)
        }
    }

    func refreshDevices() {
        var errPtr: UnsafeMutablePointer<CChar>?
        guard let cStr = lt_ios_list_devices_json(&errPtr) else {
            errorMessage = takeString(errPtr)
            return
        }
        defer { lt_ios_free_string(cStr) }
        let data = Data(String(cString: cStr).utf8)
        if let parsed = try? JSONDecoder().decode([DeviceItem].self, from: data) {
            devices = parsed
            selectedId = parsed.first(where: { $0.selected })?.id ?? parsed.first?.id
            refreshStates()
        }
    }

    func refreshStates() {
        guard let id = selectedDevice?.id else {
            states = []
            return
        }
        var errPtr: UnsafeMutablePointer<CChar>?
        guard let cStr = lt_ios_list_states_json(id, &errPtr) else { return }
        defer { lt_ios_free_string(cStr) }
        if let parsed = try? JSONDecoder().decode([SaveStateItem].self, from: Data(String(cString: cStr).utf8)) {
            states = parsed
        }
    }

    func selectDevice(_ id: String) {
        var errPtr: UnsafeMutablePointer<CChar>?
        if lt_ios_select_device(id, &errPtr) {
            selectedId = id
            refreshDevices()
        } else {
            errorMessage = takeString(errPtr)
        }
    }

    func importDevice(url: URL) {
        isImporting = true
        let accessed = url.startAccessingSecurityScopedResource()
        DispatchQueue.global(qos: .userInitiated).async {
            defer {
                if accessed { url.stopAccessingSecurityScopedResource() }
            }
            var errPtr: UnsafeMutablePointer<CChar>?
            let cStr = lt_ios_import_device_json(url.path, &errPtr)
            let err = self.takeString(errPtr)
            DispatchQueue.main.async {
                self.isImporting = false
                if let cStr {
                    lt_ios_free_string(cStr)
                    self.refreshDevices()
                    self.statusLine = "Пристрій імпортовано"
                } else {
                    self.errorMessage = err ?? "Помилка імпорту"
                }
            }
        }
    }

    func start(recover: Bool = false, loadState: String? = nil) {
        refreshSystem()
        guard jitEnabled else {
            errorMessage = "Увімкни JIT через StikDebug перед запуском."
            return
        }
        guard !startedOnceInProcess else {
            errorMessage = "QEMU вже запускався в цьому сеансі. Перезапусти додаток для нового старту."
            return
        }
        guard let dev = selectedDevice else {
            errorMessage = "Немає вибраного пристрою."
            return
        }
        guard FileManager.default.fileExists(atPath: enginePath) else {
            errorMessage = "Не знайдено libqemu-arm.dylib у Frameworks."
            return
        }
        startedOnceInProcess = true
        statusLine = "Запуск \(dev.name)..."

        var errPtr: UnsafeMutablePointer<CChar>?
        let ok = lt_ios_start_device(enginePath, dev.id, loadState, recover, true, false, &errPtr)
        if !ok {
            errorMessage = takeString(errPtr) ?? "Помилка запуску"
            statusLine = "Помилка"
            return
        }
        isRunning = true
        isPaused = false
        lt_ios_set_foreground(true)
        audio.start()
        updateMotion()
        startPolling()
    }

    func togglePause() {
        var errPtr: UnsafeMutablePointer<CChar>?
        if lt_ios_pause(!isPaused, &errPtr) {
            isPaused.toggle()
        } else {
            errorMessage = takeString(errPtr)
        }
    }

    func sendButton(_ button: UInt32, down: Bool) {
        lt_ios_send_button(button, down, nil)
    }

    func sendTouch(ids: [UInt32], phases: [UInt32], xs: [Double], ys: [Double]) {
        guard isRunning else { return }
        ids.withUnsafeBufferPointer { iBuf in
            phases.withUnsafeBufferPointer { pBuf in
                xs.withUnsafeBufferPointer { xBuf in
                    ys.withUnsafeBufferPointer { yBuf in
                        _ = lt_ios_send_touch(iBuf.baseAddress, pBuf.baseAddress, xBuf.baseAddress, yBuf.baseAddress, UInt32(ids.count), nil)
                    }
                }
            }
        }
    }

    func saveState(name: String? = nil) {
        statusLine = "Збереження стану..."
        DispatchQueue.global(qos: .userInitiated).async {
            var errPtr: UnsafeMutablePointer<CChar>?
            let ok = lt_ios_save_state(name, &errPtr)
            let err = self.takeString(errPtr)
            DispatchQueue.main.async {
                if ok {
                    self.statusLine = "Стан збережено"
                    self.refreshStates()
                } else {
                    self.errorMessage = err ?? "Помилка збереження"
                }
            }
        }
    }

    func shutdownGuest() {
        var errPtr: UnsafeMutablePointer<CChar>?
        if lt_ios_request_shutdown(&errPtr) {
            statusLine = "Вимкнення iOS..."
        } else {
            errorMessage = takeString(errPtr)
        }
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            refreshSystem()
            if isRunning { lt_ios_set_foreground(true) }
        case .inactive, .background:
            if isRunning { lt_ios_set_foreground(false) }
        @unknown default:
            break
        }
    }

    private func updateMotion() {
        if isRunning && motionEnabled { motion.start() } else { motion.stop() }
    }

    private func startPolling() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self else { return }
            var st = LtIosStatus(state: 0, engine_ready: false, display_sleeping: false, storage_failed: false, guest_shutdown_confirmed: false, dirty: false, engine_exit: 0, frames: 0)
            if lt_ios_poll_status(&st, nil) {
                if st.state == 2 {
                    self.statusLine = st.engine_ready ? "Працює (\(st.frames) кадрів)" : "Завантаження..."
                } else if st.state == 3 {
                    self.statusLine = "На паузі"
                } else if st.state == 0 || st.state == 5 {
                    self.isRunning = false
                    self.audio.stop()
                    self.motion.stop()
                    self.timer?.invalidate()
                    self.statusLine = st.state == 5 ? "Зупинився з помилкою (\(st.engine_exit))" : "Вимкнено"
                }
            }
            var pulses: UInt64 = 0
            if lt_ios_poll_vibrator(&pulses) || pulses > self.lastVibratorPulses {
                if pulses > self.lastVibratorPulses {
                    self.lastVibratorPulses = pulses
                    self.haptic.impactOccurred()
                }
            }
        }
    }

    private func takeString(_ ptr: UnsafeMutablePointer<CChar>?) -> String? {
        guard let ptr else { return nil }
        let s = String(cString: ptr)
        lt_ios_free_string(ptr)
        return s
    }
}
