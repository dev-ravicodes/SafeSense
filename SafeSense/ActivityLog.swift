//
//  ActivityLog.swift
//  SafeSense
//
//  Created by Ravi on 06/11/26.
//

import Foundation

struct ActivityLog: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let activity: String

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        activity: String
    ) {
        self.id = id
        self.timestamp = timestamp
        self.activity = activity
    }
}
