//
//  BottleCalendarStore.swift
//  Donmani
//
//  Created by 문종식 on 3/26/25.
//

import UIKit
import ComposableArchitecture
import Domain

@Reducer
struct BottleCalendarStore {
    /// 별통이 달력에서 제공하는 첫 연도
    static let minYear = 2025
    
    // MARK: - State
    @ObservableState
    struct State {
        var isPresentingTopBanner: Bool = false
        var isPresentTextGuide: Bool = false
        var isPresentLoadingIndicator: Bool = false
        var isPresentYearSelectorBottomSheet: Bool = false
        
        let today: Day
        let years: [Int]
        var yearLoadingStates: [Int: YearLoadingState] = [:]
        var starCount: [Int: [Int: Int]] = [:]
        var selectedYearIndex: Int
        var selectedYear: Int
        
        var toastType: ToastType = .none
        
        init(context: [Int: RecordCountSummary], today: Day = .today) {
            self.today = today
            self.years = Array(BottleCalendarStore.minYear...max(BottleCalendarStore.minYear, today.year))
            self.selectedYear = max(BottleCalendarStore.minYear, today.year)
            self.selectedYearIndex = years.count - 1
            
            for year in years {
                if let summary = context[year] {
                    apply(summary: summary, for: year)
                }
            }
        }
        
        static func months(in year: Int) -> ClosedRange<Int> {
            year == BottleCalendarStore.minYear ? (3...12) : (1...12)
        }
        
        mutating func apply(summary: RecordCountSummary, for year: Int) {
            var counts: [Int: Int] = [:]
            for month in Self.months(in: year) {
                let count = summary.monthlyRecords[month]?.recordCount ?? 0
                let isFutureMonth = Day(year: year, month: month, day: 1) > today
                counts[month] = count == 0 && isFutureMonth ? -1 : count
            }
            starCount[year] = counts
            yearLoadingStates[year] = .loaded
        }
    }
    
    enum YearLoadingState: Equatable {
        case loading
        case loaded
        case failed
    }
    
    // MARK: - Action
    enum Action: BindableAction {
        case onAppear
        case retryYear(Int)
        case didLoadYear(Int, RecordCountSummary)
        case failedToLoadYear(Int)
        case closeTopBanner
        case showEmptyBottleToast
        case completeShowToast
        
        case showLoading
        case hideLoading
        
        case touchTitle
        case closeYearSelectorBottomSheet
        case selectYear
        
        case fetchMonthlyRecord(year: Int, month: Int)
        case failedToFetchMonthlyRecord
        case delegate(Delegate)
        enum Delegate {
            case pushMonthlyBottleView(Day, [Record], [Reward])
        }
        
        case binding(BindingAction<State>)
    }
    
    // MARK: - Dependency
    @Dependency(\.settings) var settings
    @Dependency(\.recordRepository) var recordRepository
    @Dependency(\.fileRepository) var fileRepository
    
    // MARK: - Reducer
    var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.isPresentingTopBanner = settings.shouldShowBottleCalendarTopBanner
                let years = state.years.filter { state.yearLoadingStates[$0] == nil }
                for year in years {
                    state.yearLoadingStates[year] = .loading
                }
                return .merge(years.map { fetchYear($0) })
                
            case .retryYear(let year):
                guard state.years.contains(year), state.yearLoadingStates[year] == .failed else {
                    return .none
                }
                state.yearLoadingStates[year] = .loading
                return fetchYear(year)
                
            case let .didLoadYear(year, summary):
                state.apply(summary: summary, for: year)
                
            case .failedToLoadYear(let year):
                state.yearLoadingStates[year] = .failed
                
            case .closeTopBanner:
                state.isPresentingTopBanner = false
                settings.shouldShowBottleCalendarTopBanner = false
                
            case .showEmptyBottleToast:
                state.toastType = .emptyRecordMonth
                
            case .completeShowToast:
                state.toastType = .none
                
            case .showLoading:
                state.isPresentLoadingIndicator = true
            case .hideLoading:
                state.isPresentLoadingIndicator = false
                
            case .touchTitle:
                let year = state.selectedYear
                state.selectedYearIndex = state.years.firstIndex(of: year) ?? 0
                state.isPresentYearSelectorBottomSheet = true
                
            case .closeYearSelectorBottomSheet:
                state.isPresentYearSelectorBottomSheet = false
                UINavigationController.isBlockSwipe = false
                
            case .selectYear:
                let year = state.years[state.selectedYearIndex]
                state.selectedYear = year
                return .run { send in
                    await send(.closeYearSelectorBottomSheet)
                }
                
            case let .fetchMonthlyRecord(year, month):
                return .run { send in
                    let monthlyRecordState = try await recordRepository.getMonthlyRecordList(year: year, month: month)
                    let records = monthlyRecordState.records ?? []
                    for reward in monthlyRecordState.decorationItem.values {
                        do {
                            try await fileRepository.saveRewardData(from: reward)
                        } catch {
                            print("failed to save reward data: \(reward)")
                        }
                    }
                    recordRepository.saveRecords(records)
                    await send(.hideLoading)
                    await send(.delegate(.pushMonthlyBottleView(Day(year: year, month: month, day: 1), records, monthlyRecordState.saveItems)))
                } catch: { _, send in
                    await send(.failedToFetchMonthlyRecord)
                }
                
            case .failedToFetchMonthlyRecord:
                state.isPresentLoadingIndicator = false
                state.toastType = .splashNetworkError
                
            default:
                break
            }
            return .none
        }
    }
    
    private func fetchYear(_ year: Int) -> Effect<Action> {
        .run { send in
            do {
                let summary = try await recordRepository.getYearlyRecordSummary(year: year)
                await send(.didLoadYear(year, summary))
            } catch is CancellationError {
                return
            } catch {
                await send(.failedToLoadYear(year))
            }
        }
    }
}
