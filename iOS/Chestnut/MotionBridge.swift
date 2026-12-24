import CoreMotion

final class MotionBridge {
    private let manager = CMMotionManager()
    private let queue = OperationQueue()

    init() {
        queue.maxConcurrentOperationCount = 1
        queue.name = "com.chestnut.motion"
    }

    func start() {
        let interval = 1.0 / 60.0
        if manager.isAccelerometerAvailable {
            manager.accelerometerUpdateInterval = interval
            manager.startAccelerometerUpdates(to: queue) { [weak self] data, _ in
                guard let data else { return }
                let g = 9.80665
                let gyro = self?.manager.gyroData?.rotationRate
                lt_ios_send_motion(
                    true, data.acceleration.x * g, data.acceleration.y * g, data.acceleration.z * g,
                    gyro != nil, gyro?.x ?? 0, gyro?.y ?? 0, gyro?.z ?? 0,
                    nil
                )
            }
        }
        if manager.isGyroAvailable {
            manager.gyroUpdateInterval = interval
            manager.startGyroUpdates()
        }
    }

    func stop() {
        manager.stopAccelerometerUpdates()
        manager.stopGyroUpdates()
    }
}
