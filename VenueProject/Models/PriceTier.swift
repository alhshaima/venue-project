//
//  PriceTier.swift
//  VenueProject
//
//  Created by Shaima Al-Harethi on 12/1/26.
//

import Foundation

enum PriceTier: String, CaseIterable, Codable, Hashable {
    
    case budget = "$"
    case moderate = "$$"
    case expensive = "$$$"
    case luxury = "$$$$"
    
    var displayName: String {
        rawValue
    }
    
    var level: Int {
        switch self {
        case .budget:
            return 1
        case .moderate:
            return 2
        case .expensive:
            return 3
        case .luxury:
            return 4
        }
    }
}
