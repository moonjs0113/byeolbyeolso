//
//  RecordListStore.swift
//  Donmani
//
//  Created by 문종식 on 2/13/25.
//

import Foundation
import ComposableArchitecture
import Core
import Domain

@Reducer
struct RecordListStore {
    struct Context {
        let day: Day
        let records: [Record]
        let isShowBottleCalendarNavigationButton: Bool
        init(day: Day, records: [Record], _ isShowBottleCalendarNavigationButton: Bool = true) {
            self.day = day
            self.records = records
            self.isShowBottleCalendarNavigationButton = isShowBottleCalendarNavigationButton
        }
    }
    
    // MARK: - State
    @ObservableState
    struct State {
        let records: [Record]
        let day: Day
        let isShowBottleCalendarNavigationButton: Bool
        let goodCount: Int
        let badCount: Int
        let progressPoint: CGFloat
        var isPresentingBottleCalendarToolTipView: Bool = false
        var dateSet: Set<Day>
        var isLoading: Bool = false
        var toastType: ToastType = .none
        
        init(context: Context) {
            self.records = context.records
            self.day = context.day
            
            let count = self.records.reduce(into: (goodCount: 0, badCount: 0)) { count, item in
                count.goodCount += (item.records[.good].isSome ? 1 : 0)
                count.badCount += (item.records[.bad].isSome ? 1 : 0)
            }
            self.goodCount = count.goodCount
            self.badCount = count.badCount
            self.isShowBottleCalendarNavigationButton = context.isShowBottleCalendarNavigationButton
            if (count.0 + count.1) > 0 {
                self.progressPoint = CGFloat(count.0) / CGFloat(count.0 + count.1)
            } else {
                self.progressPoint = -1
            }
            self.dateSet = []
        }
    }
    
    // MARK: - Action
    enum Action {
        case onAppear
        case closeBottleCalendarToolTip
        case touchStatisticsView(Bool)
        case pushStatisticsView
        case pushBottleCalendarView
        case addAppearCardView(Day?)
        case failedToLoad
        case completeShowToast
        
        case delegate(Delegate)
        enum Delegate {
            case pushBottleCalendarView([Int: RecordCountSummary])
            case pushRecordEntryPointView
            case pushStatisticsView(Day, [Record])
        }
    }
    
    
    // MARK: - Dependency
    @Dependency(\.recordRepository) var recordRepository
    @Dependency(\.settings) var settings
    
    // MARK: - Reducer
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.isPresentingBottleCalendarToolTipView = settings.shouldShowBottleCalendarToolTip
                
            case .closeBottleCalendarToolTip:
                state.isPresentingBottleCalendarToolTipView = false
                settings.shouldShowBottleCalendarToolTip = false
                
            case .touchStatisticsView(let isEmpty):
                let value = isEmpty ? "no_record" : "has_record"
                GA.Click(event: .insightButton).send(parameters: [.recordStatus: value])
                if !isEmpty {
                    return .run { send in
                        await send(.pushStatisticsView)
                    }
                }
                
            case .pushStatisticsView:
                guard !state.isLoading else { return .none }
                state.isLoading = true
                let day = state.day
                return .run { send in
                    let records = try await recordRepository.getMonthlyRecordList(
                        year: day.year,
                        month: day.month
                    ).records ?? []
                    await send(.delegate(.pushStatisticsView(day, records)))
                } catch: { _, send in
                    await send(.failedToLoad)
                }
            
            case .pushBottleCalendarView:
                guard !state.isLoading else { return .none }
                state.isLoading = true
                GA.Click(event: .listButton).send()
                let year = Day.today.year
                return .run { send in
                    let summary = try await recordRepository.getYearlyRecordSummary(year: year)
                    await send(.delegate(.pushBottleCalendarView([year: summary])))
                } catch: { _, send in
                    await send(.failedToLoad)
                }
                
            case .failedToLoad:
                state.isLoading = false
                state.toastType = .splashNetworkError
                
            case .completeShowToast:
                state.toastType = .none
                
            case .addAppearCardView(let day):
                if let day {
                    state.dateSet.insert(day)
                } else {
                    // TODO
                }
                
            case .delegate(.pushRecordEntryPointView):
                GA.Click(event: .recordhistoryRecordButton).send()

            case .delegate(.pushBottleCalendarView(_)):
                state.isPresentingBottleCalendarToolTipView = false
                settings.shouldShowBottleCalendarToolTip = false
                
            default:
                break
            }
            return .none
        }
    }
}
