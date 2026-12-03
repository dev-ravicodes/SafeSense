//
//import SwiftUI
//import CoreMotion
//
//struct MotionSample: Identifiable, Codable {
//    var id = UUID()
//    let timestamp: Date
//    let accelerationX: Double
//    let accelerationY: Double
//    let accelerationZ: Double
//    let rotationX: Double
//    let rotationY: Double
//    let rotationZ: Double
//    let activityLabel: String
//}
//
//struct ContentView: View {
//    @State private var samples: [MotionSample] = []
//    @State private var selectedLabel = "Unlabeled"
//    @State private var isRecording = false
//    @State private var accelerationX = 0.0
//    @State private var accelerationY = 0.0
//    @State private var accelerationZ = 0.0
//    @State private var rotationX = 0.0
//    @State private var rotationY = 0.0
//    @State private var rotationZ = 0.0
//    @State private var sensorMessage = "Ready to collect data"
//    @State private var exportURL: URL?
//    @State private var exportMessage = ""
//    @State private var predictedActivity = "Waiting for sensor data"
//    @State private var predictionMessage = ""
//
//
//    private let motionManager = CMMotionManager()
//    private var activityModel = SafeSenseActivityClassifier()
//
//    private let activityLabels = [
//        "Unlabeled",
//        "Sitting",
//        "Walking",
//        "Running"
//    ]
//
//    var body: some View {
//        ScrollView {
//            VStack(spacing: 18) {
//                Image(systemName: "figure.walk.motion")
//                    .font(.system(size: 46))
//                    .foregroundStyle(.blue)
//
//                Text("SafeSense")
//                    .font(.largeTitle.bold())
//
//                Text("Motion Data Collection")
//                    .font(.headline)
//                GroupBox("AI Activity Prediction") {
//                    Text(predictedActivity)
//                        .font(.title2.bold())
//                        .frame(maxWidth: .infinity)
//
//                    Text(predictionMessage)
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                }
//
//                GroupBox("Accelerometer (g)") {
//                    sensorRow("X", value: accelerationX)
//                    sensorRow("Y", value: accelerationY)
//                    sensorRow("Z", value: accelerationZ)
//                }
//
//                GroupBox("Gyroscope (rad/s)") {
//                    sensorRow("X Rotation", value: rotationX)
//                    sensorRow("Y Rotation", value: rotationY)
//                    sensorRow("Z Rotation", value: rotationZ)
//                }
//
//                GroupBox("Activity label") {
//                    Picker("Activity", selection: $selectedLabel) {
//                        ForEach(activityLabels, id: \.self) { label in
//                            Text(label).tag(label)
//                        }
//                    }
//                    .pickerStyle(.menu)
//
//                    Text("Select the activity you are actually performing.")
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                }
//
//                Button {
//                    isRecording ? stopRecording() : startRecording()
//                } label: {
//                    Label(
//                        isRecording ? "Stop Recording" : "Start Recording",
//                        systemImage: isRecording ? "stop.fill" : "record.circle"
//                    )
//                    .frame(maxWidth: .infinity)
//                }
//                .buttonStyle(.borderedProminent)
//                .tint(isRecording ? .red : .blue)
//
//                Text(sensorMessage)
//                    .font(.subheadline)
//                    .foregroundStyle(.secondary)
//
//                GroupBox("Collection summary") {
//                    HStack {
//                        Text("Samples recorded")
//                        Spacer()
//                        Text("\(samples.count)")
//                            .fontWeight(.semibold)
//                            .monospacedDigit()
//                    }
//
//                    HStack {
//                        Text("Current label")
//                        Spacer()
//                        Text(selectedLabel)
//                    }
//                    
//                    Button("Prepare CSV Export") {
//                        exportCSV()
//                    }
//                    .buttonStyle(.borderedProminent)
//                    .disabled(isRecording || samples.isEmpty)
//
//                    if let exportURL {
//                        ShareLink(item: exportURL) {
//                            Label("Share CSV File", systemImage: "square.and.arrow.up")
//                        }
//                    }
//
//                    Text(exportMessage)
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                        .multilineTextAlignment(.center)
//                }
//
//                Button("Clear Recorded Samples", role: .destructive) {
//                    guard !isRecording else { return }
//                    samples.removeAll()
//                    sensorMessage = "Recorded samples cleared"
//                }
//                .disabled(isRecording || samples.isEmpty)
//
//                Text("Prototype only — not a certified safety device.")
//                    .font(.caption2)
//                    .foregroundStyle(.secondary)
//                    .multilineTextAlignment(.center)
//            }
//            .padding()
//        }
//        .onDisappear {
//            stopRecording()
//        }
//    }
//
//    private func sensorRow(_ title: String, value: Double) -> some View {
//        HStack {
//            Text(title)
//            Spacer()
//            Text(value, format: .number.precision(.fractionLength(3)))
//                .monospacedDigit()
//        }
//        .padding(.vertical, 3)
//    }
//    
//    private func predictActivity(
//        ax: Double,
//        ay: Double,
//        az: Double,
//        rx: Double,
//        ry: Double,
//        rz: Double
//    ) {
//        do {
//            let prediction = try activityModel.prediction(
//                acceleration_x: ax,
//                acceleration_y: ay,
//                acceleration_z: az,
//                rotation_x: rx,
//                rotation_y: ry,
//                rotation_z: rz
//            )
//
//            predictedActivity = prediction.predicted_activity
//
//            predictionMessage = "Activity predicted successfully"
//
//        } catch {
//            predictionMessage = "Prediction failed: \(error.localizedDescription)"
//        }
//    }
//
//    private func startRecording() {
//        guard !isRecording else { return }
//
//        guard motionManager.isDeviceMotionAvailable else {
//            sensorMessage = "Device motion is unavailable"
//            return
//        }
//
//        motionManager.deviceMotionUpdateInterval = 0.1
//
//        motionManager.startDeviceMotionUpdates(to: .main) {
//            data, error in
//
//            guard error == nil, let data else {
//                sensorMessage = "Unable to read device motion"
//                return
//            }
//
//            // Total acceleration includes gravity.
//            let ax = data.userAcceleration.x + data.gravity.x
//            let ay = data.userAcceleration.y + data.gravity.y
//            let az = data.userAcceleration.z + data.gravity.z
//
//            let rx = data.rotationRate.x
//            let ry = data.rotationRate.y
//            let rz = data.rotationRate.z
//
//            accelerationX = ax
//            accelerationY = ay
//            accelerationZ = az
//
//            rotationX = rx
//            rotationY = ry
//            rotationZ = rz
//            
//            predictActivity(
//                ax: ax,
//                ay: ay,
//                az: az,
//                rx: rx,
//                ry: ry,
//                rz: rz
//            )
//
//            // Save a sample only while recording.
//            guard isRecording else { return }
//
//            let sample = MotionSample(
//                timestamp: Date(),
//                accelerationX: ax,
//                accelerationY: ay,
//                accelerationZ: az,
//                rotationX: rx,
//                rotationY: ry,
//                rotationZ: rz,
//                activityLabel: selectedLabel
//            )
//
//            samples.append(sample)
//            sensorMessage = "Recording sensor samples..."
//        }
//
//        isRecording = true
//        sensorMessage = "Sensor recording started"
//    }
//
//    private func stopRecording() {
//        motionManager.stopDeviceMotionUpdates()
//        isRecording = false
//
//        if !samples.isEmpty {
//            sensorMessage = "Recording stopped. \(samples.count) samples collected."
//        } else {
//            sensorMessage = "Recording stopped. No samples collected."
//        }
//    }
//    
//    
//    private func exportCSV() {
//        guard !samples.isEmpty else {
//            exportMessage = "No samples available to export."
//            return
//        }
//
//        let header = """
//        timestamp,acceleration_x,acceleration_y,acceleration_z,rotation_x,rotation_y,rotation_z,activity_label
//        """
//
//        let formatter = ISO8601DateFormatter()
//
//        let rows = samples.map { sample in
//            let timestamp = formatter.string(from: sample.timestamp)
//
//            return [
//                timestamp,
//                String(sample.accelerationX),
//                String(sample.accelerationY),
//                String(sample.accelerationZ),
//                String(sample.rotationX),
//                String(sample.rotationY),
//                String(sample.rotationZ),
//                csvEscape(sample.activityLabel)
//            ].joined(separator: ",")
//        }
//
//        let csv = ([header] + rows).joined(separator: "\n") + "\n"
//
//        let filename = "SafeSense-\(UUID().uuidString).csv"
//        let url = FileManager.default.temporaryDirectory
//            .appendingPathComponent(filename)
//
//        do {
//            try csv.write(
//                to: url,
//                atomically: true,
//                encoding: .utf8
//            )
//
//            exportURL = url
//            exportMessage = "CSV ready: \(samples.count) samples."
//        } catch {
//            exportURL = nil
//            exportMessage = "Export failed: \(error.localizedDescription)"
//        }
//    }
//
//    private func csvEscape(_ value: String) -> String {
//        let escaped = value.replacingOccurrences(
//            of: "\"",
//            with: "\"\""
//        )
//
//        return "\"\(escaped)\""
//    }
//
//    
//}
//
//#Preview {
//    ContentView()
//}
