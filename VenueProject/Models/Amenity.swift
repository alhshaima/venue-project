//
//  Amenity.swift
//  VenueProject

import Foundation

enum Amenity: String, CaseIterable, Codable, Hashable {

    case catering = "Catering"
    case barArea = "Bar Area"
    case outdoorSpace = "Outdoor Space"
    case parking = "Parking"
    case equipment = "Equipment"
    case wifi = "Wi-Fi"

    var displayName: String {
        rawValue
    }

    var iconName: String {
        switch self {
        case .catering:
            return "fork.knife"

        case .barArea:
            return "wineglass"

        case .outdoorSpace:
            return "tree"

        case .parking:
            return "car"

        case .equipment:
            return "speaker"

        case .wifi:
            return "wifi"
        }
    }
}
