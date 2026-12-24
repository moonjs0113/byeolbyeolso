//
//  IsLatestVersionUseCase.swift
//  Domain
//
//  Created by 문종식 on 3/14/25.
//

public protocol IsLatestVersionUseCase {
    /// 현재 버전이 스토어 버전 이상이면 `true`를 반환합니다.
    /// 생략된 버전 자리는 0으로 취급합니다.
    func callAsFunction(store: String, current: String) -> Bool
}
