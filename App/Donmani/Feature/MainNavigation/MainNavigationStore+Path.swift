//
//  MainNavigationStore+Path.swift
//  Donmani
//
//  Created by 문종식 on 5/14/25.
//

import ComposableArchitecture
import Domain

extension MainNavigationStore {
    func path(
        id: StackElementID,
        action: MainNavigationStore.Path.Action,
        _ state: inout MainNavigationStore.State
    ) -> Effect<MainNavigationStore.Action> {
        switch action {
        case .setting(.delegate(let childAction)):
            return settingDelegateAction(state: &state, action: childAction)
        case .fortune(.delegate(let childAction)):
            return fortuneDelegateAction(state: &state, action: childAction)
        
            // Record
        case .record(.delegate(let childAction)):
            return recordEntryPointDelegateAction(state: &state, action: childAction)
            
            // List
        case .monthlyRecordList(.delegate(let childAction)):
            return recordListDelegateAction(state: &state, action: childAction)
        case .bottleCalendar(.delegate(let childAction)):
            return bottleCalendarDelegateAction(state: &state, action: childAction)
        case .monthlyStarBottle(.delegate(let childAction)):
            return monthlyStarBottleDelegateAction(state: &state, action: childAction)
            
            // Reward
        case .rewardStart(.delegate(let childAction)):
            return rewardStartDelegateAction(state: &state, action: childAction)
        case .rewardReceive(.delegate(let childAction)):
            return rewardReceiveDelegateAction(state: &state, action: childAction)
        case .decoration(.delegate(let childAction)):
            return decorationDelegateAction(state: &state, action: childAction)
        default:
            return .none
        }
    }
    
    /// 다음 화면으로 넘어갈 때 요청을 보낸 화면의 로딩을 끕니다.
    func hideLoading(_ state: inout MainNavigationStore.State) {
        state.mainState.isLoading = false
        
        guard let id = state.path.ids.last, let element = state.path[id: id] else { return }
        switch element {
        case .monthlyRecordList(var childState):
            childState.isLoading = false
            state.path[id: id] = .monthlyRecordList(childState)
        case .rewardStart(var childState):
            childState.isLoading = false
            state.path[id: id] = .rewardStart(childState)
        case .rewardReceive(var childState):
            childState.isLoading = false
            state.path[id: id] = .rewardReceive(childState)
        case .setting(var childState):
            childState.isLoading = false
            state.path[id: id] = .setting(childState)
        default:
            break
        }
    }
    
    func push(
        to destination: Action.Destination,
        _ state: inout MainNavigationStore.State
    ) -> Effect<MainNavigationStore.Action> {
        switch destination {
        case .setting(let userName):
            let context = SettingStore.Context(userName: userName)
            let initialState = stateFactory.makeSettingState(context: context)
            state.path.append(.setting(initialState))

        case .fortune(let context):
            let initialState = stateFactory.makeFortuneState(context: context)
            state.path.append(.fortune(initialState))
            
            // Record
        case .record(let context):
            let initialState = stateFactory.makeRecordEntryPointState(context: context)
            state.path.append(.record(initialState))
            
        case .recordWriting(let type, let content, let dayTitle):
            let context = RecordWritingStore.Context(
                type: type,
                content: content,
                dayTitle: dayTitle
            )
            let initialState = stateFactory.makeRecordWritingState(context: context)
            state.path.append(.recordWriting(initialState))
            
            // List
        case .monthlyRecordList(let day, let records, let isShowNavigationButton):
            let context = RecordListStore.Context(day: day, records: records, isShowNavigationButton)
            let initialState = stateFactory.makeMonthlyRecordListState(context: context)
            state.path.append(.monthlyRecordList(initialState))
            
        case .bottleCalendar(let context):
            let initialState = stateFactory.makeBottleCalendarState(context: context)
            state.path.append(.bottleCalendar(initialState))
            
        case .statistics(let day, let records):
            let context = StatisticsStore.Context(day: day, records: records)
            let initialState = stateFactory.makeStatisticsState(context: context)
            state.path.append(.statistics(initialState))
            
        case .monthlyStarBottle(let day, let records, let items):
            let decorationData = convertDecorationData(rewards: items)
            let context = MonthlyStarBottleStore.Context(day: day, records: records, decorationData: decorationData)
            let initialState = stateFactory.makeMonthlyStarBottleState(context: context)
            state.path.append(.monthlyStarBottle(initialState))
            
            // Reward
        case .rewardStart(let feedbackInfo, let writableDay):
            let context = RewardStartStore.Context(
                recordCount: feedbackInfo.totalCount,
                isNotOpened: feedbackInfo.isNotOpened,
                userName: userRepository.getUserName(),
                writableDay: writableDay
            )
            let initialState = stateFactory.makeRewardStartState(context: context)
            state.path.append(.rewardStart(initialState))
            
        case .rewardReceive(let count):
            let context = RewardReceiveStore.Context(rewardCount: count)
            let initialState = stateFactory.makeRewardReceiveState(context: context)
            state.path.append(.rewardReceive(initialState))
            
        case .decoration(let records, let decorationItem, let currentDecorationItem, let category, let decorationData):
            let context = DecorationStore.Context(
                records: records,
                decorationItem: decorationItem,
                currentDecorationItem: currentDecorationItem,
                selectedCategory: category,
                decorationData: decorationData
            )
            let initialState = stateFactory.makeDecorationState(context: context)
            state.path.append(.decoration(initialState))
        }
        
        return .none
    }
}
