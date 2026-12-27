//
//  DefaultGetWritableDayUseCase.swift
//  Domain
//
//  Created by 문종식 on 11/23/25.
//

struct DefaultGetWritableDayUseCase: GetWritableDayUseCase {
    private let recordRepository: RecordRepository

    init(recordRepository: RecordRepository) {
        self.recordRepository = recordRepository
    }

    func callAsFunction(asOf today: Day) -> WritableDay? {
        let hasTodayRecord = hasRecord(on: today)
        let hasYesterdayRecord = hasRecord(on: today.adding(day: -1))

        return switch (hasTodayRecord, hasYesterdayRecord) {
        case (false, false): .both
        case (true, false): .yesterday
        case (false, true): .today
        case (true, true): nil
        }
    }

    private func hasRecord(on day: Day?) -> Bool {
        guard let day else { return false }
        return recordRepository.load(date: day) != nil
    }
}
