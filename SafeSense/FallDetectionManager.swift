
import Foundation
import Combine

@MainActor
final class FallDetectionManager: ObservableObject {

    // MARK: - Published Properties

    @Published var possibleFallDetected = false
    @Published var detectionMessage = "Fall detection is inactive"

    // MARK: - Detection Configuration

    private let impactThreshold = 2.5
    private let inactivityThreshold = 0.15
    private let orientationThreshold = 45.0

    private let impactWindow: TimeInterval = 5.0
    private let inactivityDuration: TimeInterval = 2.0

    // MARK: - Internal State

    private var impactDetectedAt: Date?
    private var lowMovementStartedAt: Date?

    private var previousGravity: (x: Double, y: Double, z: Double)?
    private var referenceGravity: (x: Double, y: Double, z: Double)?

    private var orientationChanged = false

    // MARK: - Process Motion Data

    func processMotion(
        userAccelerationX: Double,
        userAccelerationY: Double,
        userAccelerationZ: Double,
        gravityX: Double,
        gravityY: Double,
        gravityZ: Double
    ) {

        guard !possibleFallDetected else { return }

        let accelerationMagnitude = sqrt(
            pow(userAccelerationX, 2) +
            pow(userAccelerationY, 2) +
            pow(userAccelerationZ, 2)
        )

        let gravity = (x: gravityX, y: gravityY, z: gravityZ)
        let now = Date()

        // Step 1: Detect sudden impact

        if impactDetectedAt == nil {

            if accelerationMagnitude > impactThreshold {

                impactDetectedAt = now

                referenceGravity = previousGravity ?? gravity

                orientationChanged = false
                lowMovementStartedAt = nil

                detectionMessage = "Impact detected. Analysing movement..."

            } else {

                previousGravity = gravity
            }

            return
        }

        // Step 2: Check detection time window

        guard let impactTime = impactDetectedAt else {
            return
        }

        if now.timeIntervalSince(impactTime) > impactWindow {
            resetDetection()
            previousGravity = gravity
            return
        }

        // Step 3: Compare phone orientation

        if let reference = referenceGravity {

            let dotProduct =
                reference.x * gravity.x +
                reference.y * gravity.y +
                reference.z * gravity.z

            let referenceMagnitude = sqrt(
                pow(reference.x, 2) +
                pow(reference.y, 2) +
                pow(reference.z, 2)
            )

            let currentMagnitude = sqrt(
                pow(gravity.x, 2) +
                pow(gravity.y, 2) +
                pow(gravity.z, 2)
            )

            if referenceMagnitude > 0 && currentMagnitude > 0 {

                let cosine = max(
                    -1.0,
                    min(1.0, dotProduct / (referenceMagnitude * currentMagnitude))
                )

                let angle = acos(cosine) * 180.0 / .pi

                if angle > orientationThreshold {
                    orientationChanged = true
                }
            }
        }

        // Step 4: Check post-impact inactivity

        let isNearlyStationary =
            accelerationMagnitude < inactivityThreshold

        if isNearlyStationary {

            if lowMovementStartedAt == nil {
                lowMovementStartedAt = now
            }

        } else {

            lowMovementStartedAt = nil
        }

        // Step 5: Possible fall confirmation

        if let inactivityStart = lowMovementStartedAt,
           now.timeIntervalSince(inactivityStart) >= inactivityDuration,
           orientationChanged {

            possibleFallDetected = true

            detectionMessage =
                "Possible fall detected. Please confirm your safety."
        }
    }

    // MARK: - Reset Detection

    func resetDetection() {

        impactDetectedAt = nil
        lowMovementStartedAt = nil

        referenceGravity = nil
        previousGravity = nil

        orientationChanged = false

        possibleFallDetected = false

        detectionMessage = "No possible fall detected"
    }
}
