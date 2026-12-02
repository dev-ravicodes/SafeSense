# SafeSense
AI-powered personal safety assistant for iOS using SwiftUI, Core Motion, and Core ML for smartphone-based human activity recognition and experimental fall detection.

# SafeSense – AI-Powered Personal Safety Assistant for iOS

SafeSense is an iOS-based academic project that explores smartphone sensor-based human activity recognition and personal safety monitoring using Machine Learning.

## Project Overview

The application uses the iPhone's accelerometer and gyroscope data through Apple's Core Motion framework. A machine learning model trained using Python and integrated with Core ML is used to classify three physical activities:

- Sitting
- Walking
- Running

The application also includes an experimental threshold-based fall detection component.

## Features

- Real-time motion sensor monitoring
- Machine learning-based activity classification
- Experimental fall detection logic
- Activity history
- CSV sensor data export
- SwiftUI-based user interface

## Technology Stack

- **Language:** Swift
- **UI Framework:** SwiftUI
- **Sensor Framework:** Core Motion
- **Machine Learning:** Python, scikit-learn
- **On-device ML Integration:** Core ML
- **Development Environment:** Xcode

## Machine Learning Model

The activity classification model was trained using labelled smartphone accelerometer and gyroscope data.

The current dataset contains 1,369 labelled sensor samples across three activity classes: Sitting, Walking and Running.

The preliminary model evaluation achieved 86.3% accuracy using a random sample-level train/test split.

These results are experimental and are not an indication of validated real-world safety performance.

## Project Structure

- `SafeSense/` – iOS application source code
- `ML/` – Machine learning training and conversion scripts
- `Screenshots/` – Application screenshots
- `Documentation/` – Project documentation

## Project Limitations

- The activity classifier currently supports Sitting, Walking and Running.
- Driving recognition is not currently implemented.
- Fall detection is experimental and has not been comprehensively validated.
- Background monitoring and automatic emergency notifications are not established features.
- The dataset has limited participant and recording diversity.

## Academic Project

Developed as an MCA major project.

**Project:** SafeSense  
**Developer:** Ravi Kumar Saini  
**University:** Amity University Online

## Disclaimer

SafeSense is an academic prototype developed for learning and demonstration purposes. It is not a certified emergency response or medical safety system. It should not be relied upon as a substitute for emergency services.
