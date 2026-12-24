//
//  FortuneStore.swift
//  App
//
//  Created by 문종식 on 6/21/26.
//

import ComposableArchitecture
import Domain

@Reducer
struct FortuneStore {
    struct Context {
        let fortunes: [Fortune]
        let referenceToday: Day
        let referenceYesterday: Day
        let writableDay: WritableDay?
        
        init(
            fortunes: [Fortune],
            referenceToday: Day = .today,
            referenceYesterday: Day = .yesterday,
            writableDay: WritableDay? = .both
        ) {
            self.fortunes = fortunes
            self.referenceToday = referenceToday
            self.referenceYesterday = referenceYesterday
            self.writableDay = writableDay
        }
    }
    
    @ObservableState
    struct State {
        let month: Int
        let fortunes: [Fortune]
        let referenceToday: Day
        let referenceYesterday: Day
        let writableDay: WritableDay?
        var selectedDay: Day
        var flippedDays: Set<Day> = []
        
        var weekday: [Day] {
            self.fortunes.map { $0.day }
        }
        
        init(context: Context) {
            self.month = context.referenceToday.month
            self.fortunes = context.fortunes
            self.referenceToday = context.referenceToday
            self.referenceYesterday = context.referenceYesterday
            self.writableDay = context.writableDay
            self.selectedDay = context.fortunes.last?.day ?? context.referenceToday
        }

        /// 선택한 날에 기록을 작성할 수 있으면 그 날을, 아니면 `nil`을 반환합니다.
        func writableDay(for day: Day) -> WritableDay? {
            guard let writableDay else {
                return nil
            }
            if day == referenceToday, writableDay.includesToday {
                return .today
            }
            if day == referenceYesterday, writableDay.includesYesterday {
                return .yesterday
            }
            return nil
        }
    }
    
    enum Action: BindableAction {
        case onAppear

        case touchDay(Day)
        case touchFortuneCard(Day)
        case touchRecordButton(Day)
        case touchBackButton
        
        case binding(BindingAction<State>)
        
        case delegate(Delegate)
        enum Delegate {
            case pop(Bool)
            case pushRecordEntryPointView(WritableDay)
        }
    }
    
    var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .none
            case .touchDay(let day):
                state.selectedDay = day
                return .none
            case .touchFortuneCard(let day):
                if state.flippedDays.contains(day) {
                    state.flippedDays.remove(day)
                } else {
                    state.flippedDays.insert(day)
                }
                return .none
            case .touchRecordButton(let day):
                guard let writableDay = state.writableDay(for: day) else {
                    return .none
                }
                return .run { send in
                    await send(.delegate(.pushRecordEntryPointView(writableDay)))
                }
            case .touchBackButton:
                return .run { send in
                    await send(.delegate(.pop(false)))
                }
            default:
                break
            }
            return .none
        }
    }
}
