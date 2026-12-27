@testable import Domain

final class MockRecordRepository: RecordRepository {
    private let recordDays: Set<Day>
    private(set) var loadedDays: [Day] = []

    init(recordDays: Set<Day>) {
        self.recordDays = recordDays
    }

    func load(date: Day) -> Record? {
        loadedDays.append(date)
        return recordDays.contains(date) ? Record(day: date, records: []) : nil
    }

    func save(_ record: Record) {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }

    func saveRecords(_ records: [Record]) {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }

    func loadRecords(year: Int, month: Int) -> [Record]? {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }

    func postRecord(record: Record) async throws {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }

    func getMonthlyRecordList(year: Int, month: Int) async throws -> MonthlyRecordState {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }

    func getMonthlyRecordCalendar(year: Int, month: Int) async throws -> MonthlyRecordState {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }

    func getMonthlyRecordStatistics(year: Int, month: Int) async throws -> RecordStatistics {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }

    func getMonthlyCategoryStatistics(year: Int, month: Int) async throws -> CategoryStatistics {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }

    func getYearlyRecordSummary(year: Int) async throws -> RecordCountSummary {
        fatalError("이 테스트에서 사용하지 않는 메서드입니다.")
    }
}
