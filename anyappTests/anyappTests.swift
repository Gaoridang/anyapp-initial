//
//  anyappTests.swift
//  anyappTests
//

import Testing
@testable import anyapp

struct anyappTests {

    @Test func itemDefaults() {
        let item = Item(title: "테스트")
        #expect(item.title == "테스트")
        #expect(item.isDone == false)
    }

    @Test func itemCanBeMarkedDone() {
        let item = Item(title: "운동", isDone: true)
        #expect(item.isDone)
    }
}
