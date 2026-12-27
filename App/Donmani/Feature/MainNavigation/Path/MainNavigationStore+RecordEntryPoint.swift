//
//  NavigationStore+RecordEntryPoint.swift
//  Donmani
//
//  Created by 문종식 on 3/29/25.
//

import ComposableArchitecture
import UIKit
import Domain

extension MainNavigationStore {
    /// 작성할 수 있는 날이 있으면 기록 화면을 열고, 없으면 홈에서 이미 작성했다고 안내합니다.
    func pushRecordEntryPoint(
        state: inout MainNavigationStore.State
    ) -> Effect<MainNavigationStore.Action> {
        guard let writableDay = getWritableDayUseCase(asOf: .today) else {
            state.path.removeAll()
            state.currentHomeEvent = .onboardingEnd
            state.mainState.isPresentingAlreadyWrite = true
            return .none
        }
        let context = RecordEntryPointStore.Context(writableDay: writableDay)
        return .send(.push(.record(context)))
    }
    
    func recordEntryPointDelegateAction(
        state: inout MainNavigationStore.State,
        action: RecordEntryPointStore.Action.Delegate
    ) -> Effect<MainNavigationStore.Action> {
        let dayTitle: String = {
            guard let recordID = state.path.ids.last,
                  case let .record(recordState) = state.path[id: recordID] else {
                return "하루"
            }
            return recordState.dayTitle
        }()
        
        switch action {
        case .pushRecordWritingViewWith(let content):
            return .run { send in
                await send(.push(.recordWriting(content.flag, content, dayTitle)))
            }
        case .pushRecordWritingView(let type):
            return .run { send in
                await send(.push(.recordWriting(type, nil, dayTitle)))
            }
        case .popToMainView:
            state.path.removeAll()
            return .none
        }
    }
}
