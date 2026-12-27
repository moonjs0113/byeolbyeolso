//
//  DependencyValues+UseCase.swift
//  Donmani
//
//  Created by 문종식 on 6/13/26.
//

import ComposableArchitecture
import Domain

extension DependencyValues {
    private enum IsLatestVersionUseCaseKey: DependencyKey {
        static let liveValue: IsLatestVersionUseCase = UseCaseFactory.makeIsLatestVersionUseCase()
    }

    var isLatestVersionUseCase: IsLatestVersionUseCase {
        get { self[IsLatestVersionUseCaseKey.self] }
        set { self[IsLatestVersionUseCaseKey.self] = newValue }
    }

    private enum GetWritableDayUseCaseKey: DependencyKey {
        static let liveValue: GetWritableDayUseCase = {
            @Dependency(\.recordRepository) var recordRepository
            return UseCaseFactory.makeGetWritableDayUseCase(
                recordRepository: recordRepository
            )
        }()
    }

    var getWritableDayUseCase: GetWritableDayUseCase {
        get { self[GetWritableDayUseCaseKey.self] }
        set { self[GetWritableDayUseCaseKey.self] = newValue }
    }
}
