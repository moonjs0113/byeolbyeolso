//
//  RewardItemCategory.swift
//  Donmani
//
//  Created by 문종식 on 5/18/25.
//

public enum RewardItemCategory: String, CaseIterable {
    case background = "BACKGROUND"
    case effect = "EFFECT"
    case decoration = "DECORATION"
    case bottle = "CASE"
    
    private static let rawValueMap: [String: RewardItemCategory] = Dictionary(
        uniqueKeysWithValues: allCases.map { ($0.rawValue, $0) }
    )
    
    public var title: String {
        switch self {
        case .background:   "배경"
        case .effect:       "효과"
        case .decoration:   "장식"
        case .bottle:       "별통이"
        }
    }
    
    public init(rawValue: String) {
        self = Self.rawValueMap[rawValue] ?? .background
    }
}
