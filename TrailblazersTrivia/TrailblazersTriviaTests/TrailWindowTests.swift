//
//  TrailWindowTests.swift
//  TrailblazersTriviaTests
//

import Testing
@testable import TrailblazersTrivia

struct TrailWindowTests {

    @Test func firstQuestionPutsMarkerAtFirstStop() {
        let window = TrailWindow(answered: [])

        #expect(window.questionNumber == 1)
        #expect(window.currentSlot == 0)
        #expect(window.stops.count == TrailWindow.length)
        #expect(window.stops.first?.kind == .current)
        #expect(window.stops.dropFirst().allSatisfy { $0.kind == .upcoming })
    }

    @Test func markerWalksTheTrailBeforeItIsFull() {
        let window = TrailWindow(answered: [true, false, true])

        #expect(window.questionNumber == 4)
        #expect(window.currentSlot == 3)
        #expect(window.stops.map(\.kind) == [.correct, .wrong, .correct, .current] + Array(repeating: .upcoming, count: 6))
    }

    @Test func tenthQuestionFillsTheTrail() {
        let window = TrailWindow(answered: Array(repeating: true, count: 9))

        #expect(window.firstNumber == 1)
        #expect(window.currentSlot == 9)
        #expect(window.stops.last?.kind == .current)
    }

    @Test func olderStopsSlideOffAfterTen() {
        let answered = [false, false, false, false] + Array(repeating: true, count: 9)
        let window = TrailWindow(answered: answered)

        #expect(window.questionNumber == 14)
        #expect(window.firstNumber == 5)
        #expect(window.currentSlot == 9)
        #expect(window.stops.map(\.id) == Array(5...14))
        #expect(window.correctCount == 9)
        #expect(window.wrongCount == 0)
    }

    @Test func revealedAnswerColorsTheCurrentStop() {
        let window = TrailWindow(answered: [true], currentResult: false)

        #expect(window.questionNumber == 2)
        #expect(window.stops[1].kind == .wrong)
        #expect(window.currentResult == false)
    }

    @Test func lastQuestionOfTwentyShowsQuestionsElevenToTwenty() {
        let window = TrailWindow(answered: Array(repeating: false, count: 19))

        #expect(window.questionNumber == 20)
        #expect(window.stops.map(\.id) == Array(11...20))
    }
}
