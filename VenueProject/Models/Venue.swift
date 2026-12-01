//
//  Venue.swift
//  VenueProject

import Foundation

struct Venue: Identifiable, Codable, Hashable {

    var id: UUID = UUID()

    var name: String
    var location: String
    var address: String
    var description: String

    var imageNames: [String]

    var capacity: Int
    var squareFootage: Int?
    var priceTier: PriceTier

    var eventTypes: [EventType]
    var amenities: [Amenity]

    var phoneNumber: String?
    var email: String?
    var website: String?

    var mainImageName: String? {
        imageNames.first
    }

    var hasParking: Bool {
        amenities.contains(.parking)
    }

    var hasWiFi: Bool {
        amenities.contains(.wifi)
    }
}
