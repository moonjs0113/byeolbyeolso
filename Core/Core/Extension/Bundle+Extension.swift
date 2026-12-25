//
//  Bundle+Extension.swift
//  Core
//
//  Created by 문종식 on 12/25/26.
//

import Foundation

public extension Bundle {
    /// Info.plist의 문자열 값을 앞뒤 공백을 지워 반환합니다. 값이 없거나 비어 있으면 `nil`입니다.
    func infoString(forKey key: String) -> String? {
        guard let value = object(forInfoDictionaryKey: key) as? String else {
            return nil
        }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
