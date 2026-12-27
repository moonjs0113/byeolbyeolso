//
//  AppConfig.swift
//  Donmani
//
//  Created by 문종식 on 5/15/26.
//

import Foundation
import Core
import Domain

enum AppConfig {
    enum Key: String {
        case admobBannerAdUnitID = "ADMOB_BANNER_AD_UNIT_ID"
    }

    static func string(_ key: Key) -> String? {
        Bundle.main.infoString(forKey: key.rawValue)
    }
}
