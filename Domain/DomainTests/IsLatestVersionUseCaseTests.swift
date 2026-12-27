//
//  IsLatestVersionUseCaseTests.swift
//  DomainTests
//
//  Created by 문종식 on 8/9/25.
//

import Testing
@testable import Domain

struct IsLatestVersionUseCaseTests {
    private let useCase = UseCaseFactory.makeIsLatestVersionUseCase()

    @Test
    func 현재_버전이_스토어_버전과_같으면_참을_반환한다() {
        #expect(useCase(store: "1.17.0", current: "1.17.0") == true)
    }

    @Test(arguments: [
        ("2.0.0", "1.17.3"),
        ("2.0.0", "1.99.99"),
        ("1.18.0", "1.17.0"),
        ("1.18.0", "1.17.99"),
        ("1.17.3", "1.17.0")
    ])
    func 현재_버전이_스토어_버전보다_낮으면_거짓을_반환한다(store: String, current: String) {
        #expect(useCase(store: store, current: current) == false)
    }

    @Test(arguments: [
        ("1.17.3", "2.0.0"),
        ("1.99.99", "2.0.0"),
        ("1.16.0", "1.17.0"),
        ("1.17.99", "1.18.0"),
        ("1.17.0", "1.17.3")
    ])
    func 현재_버전이_스토어_버전보다_높으면_참을_반환한다(store: String, current: String) {
        #expect(useCase(store: store, current: current) == true)
    }

    @Test(arguments: [
        ("1.17", "1.17.0"),
        ("1.17.0", "1.17"),
        ("1", "1.0.0")
    ])
    func 생략된_버전_자리는_영으로_취급한다(store: String, current: String) {
        #expect(useCase(store: store, current: current) == true)
    }

    @Test
    func 생략된_자리의_스토어_버전이_영보다_크면_거짓을_반환한다() {
        #expect(useCase(store: "1.17.3", current: "1.17") == false)
    }

    @Test
    func 생략된_자리의_현재_버전이_영보다_크면_참을_반환한다() {
        #expect(useCase(store: "1.17", current: "1.17.3") == true)
    }

    @Test(arguments: [
        ("1.9.0", "1.10.0", true),
        ("1.10.0", "1.9.0", false),
        ("1.0.9", "1.0.10", true),
        ("1.0.10", "1.0.9", false)
    ])
    func 버전_자리는_문자열이_아닌_숫자로_비교한다(store: String, current: String, expected: Bool) {
        #expect(useCase(store: store, current: current) == expected)
    }
}
