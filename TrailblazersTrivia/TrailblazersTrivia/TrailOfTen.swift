//
//  TrailOfTen.swift
//  TrailblazersTrivia
//

import SwiftUI

struct TrailStop: Identifiable, Equatable {
    enum Kind: Equatable {
        case correct
        case wrong
        case current
        case upcoming
    }

    let id: Int
    let kind: Kind
}

struct TrailWindow: Equatable {
    static let length = 10

    let questionNumber: Int
    let firstNumber: Int
    let stops: [TrailStop]
    let currentResult: Bool?

    var currentSlot: Int {
        questionNumber - firstNumber
    }

    var correctCount: Int {
        stops.filter { $0.kind == .correct }.count
    }

    var wrongCount: Int {
        stops.filter { $0.kind == .wrong }.count
    }

    init(answered: [Bool], currentResult: Bool? = nil) {
        let questionNumber = answered.count + 1
        let firstNumber = max(1, questionNumber - Self.length + 1)

        self.questionNumber = questionNumber
        self.firstNumber = firstNumber
        self.currentResult = currentResult
        self.stops = (firstNumber..<firstNumber + Self.length).map { number in
            let kind: TrailStop.Kind
            if number < questionNumber {
                kind = answered[number - 1] ? .correct : .wrong
            } else if number == questionNumber {
                kind = currentResult.map { $0 ? .correct : .wrong } ?? .current
            } else {
                kind = .upcoming
            }
            return TrailStop(id: number, kind: kind)
        }
    }
}

struct TrailOfTen: View {
    let categoryName: String
    let window: TrailWindow

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let dotSize: CGFloat = 10
    private let markerSize: CGFloat = 16

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(categoryName)
                Spacer()
                Text("Question \(window.questionNumber)")
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(.white.opacity(0.7))

            trail
                .frame(height: markerSize + 12)
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.15), value: window)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var trail: some View {
        GeometryReader { geometry in
            let midY = geometry.size.height / 2
            let inset = markerSize / 2
            let step = (geometry.size.width - markerSize) / CGFloat(TrailWindow.length - 1)

            ZStack(alignment: .topLeading) {
                Path { path in
                    path.move(to: CGPoint(x: inset, y: midY))
                    path.addLine(to: CGPoint(x: geometry.size.width - inset, y: midY))
                }
                .stroke(Color.white.opacity(0.18), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 5]))

                ForEach(window.stops) { stop in
                    Circle()
                        .fill(color(for: stop.kind))
                        .frame(width: dotSize, height: dotSize)
                        .position(x: inset + step * CGFloat(stop.id - window.firstNumber), y: midY)
                        .transition(.opacity.combined(with: .scale(scale: 0.4)))
                }

                Circle()
                    .fill(markerColor)
                    .frame(width: markerSize, height: markerSize)
                    .shadow(color: markerColor.opacity(0.9), radius: 8)
                    .shadow(color: markerColor.opacity(0.5), radius: 3)
                    .position(x: inset + step * CGFloat(window.currentSlot), y: midY)
            }
        }
    }

    private var markerColor: Color {
        switch window.currentResult {
        case .some(true): return .correctGreen
        case .some(false): return .coral
        case .none: return .white
        }
    }

    private var accessibilityText: String {
        let answered = window.correctCount + window.wrongCount
        guard answered > 0 else {
            return "\(categoryName), question \(window.questionNumber)"
        }
        return "\(categoryName), question \(window.questionNumber). Last \(answered): \(window.correctCount) correct, \(window.wrongCount) wrong"
    }

    private func color(for kind: TrailStop.Kind) -> Color {
        switch kind {
        case .correct: return .correctGreen
        case .wrong: return .coral
        case .current: return .white
        case .upcoming: return .controlTrack
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        TrailOfTen(categoryName: "Bible", window: TrailWindow(answered: []))
        TrailOfTen(categoryName: "Bible", window: TrailWindow(answered: [true, false, true]))
        TrailOfTen(categoryName: "Bible", window: TrailWindow(answered: [true, false, true, true, false, true, true, false, true, true, true, false, true]))
    }
    .padding(24)
    .background(Color.black)
}
