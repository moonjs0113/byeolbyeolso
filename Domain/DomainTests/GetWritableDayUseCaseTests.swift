//
//  GetWritableDayUseCaseTests.swift
//  DomainTests
//
//  Created by 문종식 on 12/24/26.
//

import Testing
@testable import Domain

struct GetWritableDayUseCaseTests {
    private let today = Day(year: 2024, month: 6, day: 15)
    private let yesterday = Day(year: 2024, month: 6, day: 14)

    private func writableDay(asOf today: Day, recordDays: Set<Day>) -> WritableDay? {
        let repository = MockRecordRepository(recordDays: recordDays)
        let useCase = UseCaseFactory.makeGetWritableDayUseCase(recordRepository: repository)
        return useCase(asOf: today)
    }

    @Test
    func 오늘과_어제_모두_기록이_없으면_둘_다_작성할_수_있다() {
        #expect(writableDay(asOf: today, recordDays: []) == .both)
    }

    @Test
    func 오늘만_기록했으면_어제만_작성할_수_있다() {
        #expect(writableDay(asOf: today, recordDays: [today]) == .yesterday)
    }

    @Test
    func 어제만_기록했으면_오늘만_작성할_수_있다() {
        #expect(writableDay(asOf: today, recordDays: [yesterday]) == .today)
    }

    @Test
    func 오늘과_어제_모두_기록했으면_작성할_수_있는_날이_없다() {
        #expect(writableDay(asOf: today, recordDays: [today, yesterday]) == nil)
    }

    @Test
    func 그저께와_내일의_기록은_결과에_영향을_주지_않는다() {
        let recordDays: Set<Day> = [
            Day(year: 2024, month: 6, day: 13),
            Day(year: 2024, month: 6, day: 16)
        ]
        #expect(writableDay(asOf: today, recordDays: recordDays) == .both)
    }

    @Test(arguments: [
        // 월말
        (Day(year: 2024, month: 7, day: 1), Day(year: 2024, month: 6, day: 30)),
        // 연말
        (Day(year: 2025, month: 1, day: 1), Day(year: 2024, month: 12, day: 31)),
        // 윤년
        (Day(year: 2024, month: 3, day: 1), Day(year: 2024, month: 2, day: 29)),
        // 평년
        (Day(year: 2025, month: 3, day: 1), Day(year: 2025, month: 2, day: 28))
    ])
    func 월과_연도가_바뀌어도_전날_기록을_확인한다(today: Day, yesterday: Day) {
        #expect(writableDay(asOf: today, recordDays: [yesterday]) == .today)
        #expect(writableDay(asOf: today, recordDays: [today, yesterday]) == nil)
    }
}

struct WritableDayTests {
    @Test(arguments: [
        (WritableDay.today, true, false),
        (WritableDay.yesterday, false, true),
        (WritableDay.both, true, true)
    ])
    func 작성할_수_있는_날에_오늘과_어제가_포함되는지_반환한다(
        writableDay: WritableDay,
        includesToday: Bool,
        includesYesterday: Bool
    ) {
        #expect(writableDay.includesToday == includesToday)
        #expect(writableDay.includesYesterday == includesYesterday)
    }
}
