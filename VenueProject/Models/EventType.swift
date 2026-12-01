//
//  EventType.swift
//  VenueProject

import Foundation

enum EventType: String, CaseIterable, Codable, Hashable {

    case party = "Party"
    case wedding = "Wedding"
    case corporate = "Corporate"
    case meeting = "Meeting"

    var displayName: String {
        rawValue
    }
}
