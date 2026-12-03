//
//  VenueData.swift
//  VenueProject
//

import Foundation

struct VenueData {

    static let venues: [Venue] = [

        // MARK: - Marble Bar

        Venue(
            id: UUID(
                uuidString: "00000000-0000-0000-0000-000000000001"
            )!,

            name: "Marble Bar",
            location: "Detroit, MI",
            address: "1501 Holden St, Detroit, MI 48208",

            description: """
            Marble Bar is a community-focused music and nightlife \
            venue featuring an indoor ballroom and a covered outdoor \
            patio. Known for its underground electronic music scene, \
            it offers a unique atmosphere for parties, celebrations, \
            and social gatherings.
            """,

            imageNames: [
                "marble_bar_1"
            ],

            capacity: 300,
            squareFootage: 4000,
            priceTier: .moderate,

            eventTypes: [
                .party
            ],

            amenities: [
                .barArea,
                .outdoorSpace,
                .equipment
            ],

            phoneNumber: "(313) 338-3674",
            email: nil,
            website: "https://themarblebar.com/"
        ),

        // MARK: - Lincoln Factory

        Venue(
            id: UUID(
                uuidString: "00000000-0000-0000-0000-000000000002"
            )!,

            name: "Lincoln Factory",
            location: "Detroit, MI",
            address: "1331 Holden St, Detroit, MI 48202",

            description: """
            Lincoln Factory is a historic industrial event venue \
            located in a former automotive factory. Its distinctive \
            warehouse atmosphere provides a flexible setting for \
            weddings, music events, corporate gatherings, and \
            celebrations.
            """,

            imageNames: [
                "lincoln_factory_1",
                "lincoln_factory_2"
            ],

            capacity: 400,
            squareFootage: 8000,
            priceTier: .expensive,

            eventTypes: [
                .party,
                .wedding,
                .corporate
            ],

            amenities: [
                .catering,
                .barArea,
                .outdoorSpace,
                .parking,
                .equipment
            ],

            phoneNumber: nil,
            email: nil,
            website: "https://thelincolnfactory.com/"
        ),

        // MARK: - TV Lounge

        Venue(
            id: UUID(
                uuidString: "00000000-0000-0000-0000-000000000003"
            )!,

            name: "TV Lounge",
            location: "Detroit, MI",
            address: "2548 Grand River Ave, Detroit, MI 48201",

            description: """
            TV Lounge is an established Detroit nightlife venue \
            known for its electronic music, dedicated sound system, \
            and outdoor patio. Its energetic atmosphere makes it \
            a unique setting for parties, music events, and \
            social celebrations.
            """,

            imageNames: [
                "tv_lounge_1"
            ],

            capacity: 250,
            squareFootage: 3500,
            priceTier: .moderate,

            eventTypes: [
                .party
            ],

            amenities: [
                .barArea,
                .outdoorSpace,
                .equipment,
                .wifi
            ],

            phoneNumber: "(313) 965-4789",
            email: "hello@tvloungedetroit.com",
            website: "https://www.tvloungedetroit.com/"
        ),

        // MARK: - Tangent Gallery

        Venue(
            id: UUID(
                uuidString: "00000000-0000-0000-0000-000000000004"
            )!,

            name: "Tangent Gallery",
            location: "Detroit, MI",
            address: "715 E Milwaukee St, Detroit, MI 48202",

            description: """
            Tangent Gallery and Hastings Street Ballroom is a \
            multidisciplinary arts and entertainment venue featuring \
            gallery spaces, performance stages, a ballroom, and \
            outdoor gathering areas. Its creative atmosphere offers \
            a flexible setting for celebrations, exhibitions, \
            meetings, and community events.
            """,

            imageNames: [
                "tangent_gallery_1"
            ],

            capacity: 200,
            squareFootage: 11000,
            priceTier: .expensive,

            eventTypes: [
                .party,
                .wedding,
                .corporate,
                .meeting
            ],

            amenities: [
                .catering,
                .barArea,
                .outdoorSpace,
                .parking,
                .equipment,
                .wifi
            ],

            phoneNumber: "(313) 873-2955",
            email: "damien.devio.tghsb@gmail.com",
            website: "https://tangentgalleryhsb.squarespace.com/"
        ),

        // MARK: - Masonic Temple

        Venue(
            id: UUID(
                uuidString: "00000000-0000-0000-0000-000000000005"
            )!,

            name: "Masonic Temple",
            location: "Detroit, MI",
            address: "500 Temple St, Detroit, MI 48201",

            description: """
            The Detroit Masonic Temple is a historic landmark \
            featuring elegant architecture, ballrooms, theatres, \
            and ceremonial spaces. Its Crystal Ballroom offers \
            a sophisticated setting for weddings, corporate events, \
            formal celebrations, and large gatherings.
            """,

            imageNames: [
                "masonic_temple_1"
            ],

            capacity: 550,
            squareFootage: 10574,
            priceTier: .luxury,

            eventTypes: [
                .party,
                .wedding,
                .corporate,
                .meeting
            ],

            amenities: [
                .catering,
                .barArea,
                .parking,
                .equipment,
                .wifi
            ],

            phoneNumber: "(313) 832-7100",
            email: "events@themasonic.com",
            website: "https://www.themasonic.com/"
        )
    ]

    // MARK: - Preview Venue

    static var sampleVenue: Venue {
        venues[4]
    }
}
