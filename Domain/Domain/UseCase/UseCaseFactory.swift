//
//  UseCaseFactory.swift
//  Domain
//
//  Created by 문종식 on 6/13/26.
//

import Foundation

public enum UseCaseFactory {
    public static func makeIsLatestVersionUseCase() -> IsLatestVersionUseCase {
        DefaultIsLatestVersionUseCase()
    }

    public static func makeGetWritableDayUseCase(
        recordRepository: RecordRepository
    ) -> GetWritableDayUseCase {
        DefaultGetWritableDayUseCase(recordRepository: recordRepository)
    }
}
