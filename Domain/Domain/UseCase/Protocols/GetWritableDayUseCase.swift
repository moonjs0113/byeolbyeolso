//
//  GetWritableDayUseCase.swift
//  Domain
//
//  Created by 문종식 on 11/23/25.
//

public protocol GetWritableDayUseCase {
    /// `today`와 그 전날의 기록 유무로 작성할 수 있는 날을 구합니다.
    /// 두 날 모두 기록했으면 `nil`을 반환합니다.
    func callAsFunction(asOf today: Day) -> WritableDay?
}
