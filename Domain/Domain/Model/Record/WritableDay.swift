//
//  WritableDay.swift
//  Domain
//
//  Created by 문종식 on 6/13/26.
//

/// 기록을 작성할 수 있는 날
public enum WritableDay {
    /// 오늘만 작성 가능
    case today
    /// 어제만 작성 가능
    case yesterday
    /// 오늘과 어제 모두 작성 가능
    case both

    public var includesToday: Bool {
        self != .yesterday
    }

    public var includesYesterday: Bool {
        self != .today
    }
}
