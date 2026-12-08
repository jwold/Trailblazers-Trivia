//
//  ScreenshotDemo.swift
//  TrailblazersTrivia
//

#if DEBUG
import SwiftUI

// Launch arguments: -trailDemoMode single|couch|group -trailDemoAnswers CWCCW
struct ScreenshotDemo {
    enum Mode: String {
        case single
        case couch
        case group
    }

    let mode: Mode
    let answered: [Bool]

    static var fromLaunchArguments: ScreenshotDemo? {
        let defaults = UserDefaults.standard
        guard let rawMode = defaults.string(forKey: "trailDemoMode"),
              let mode = Mode(rawValue: rawMode) else {
            return nil
        }
        let answers = defaults.string(forKey: "trailDemoAnswers") ?? ""
        return ScreenshotDemo(mode: mode, answered: answers.compactMap { $0 == "C" ? true : $0 == "W" ? false : nil })
    }
}

struct ScreenshotDemoView: View {
    let demo: ScreenshotDemo

    @State private var path: [Routes] = []

    var body: some View {
        NavigationStack(path: $path) {
            gameScreen
        }
    }

    @ViewBuilder
    private var gameScreen: some View {
        switch demo.mode {
        case .single:
            SinglePlayerGameScreen(path: $path, viewModel: singlePlayerViewModel())
        case .couch:
            CouchModeGameScreen(path: $path, viewModel: teamViewModel())
        case .group:
            GameScreen(path: $path, viewModel: teamViewModel())
        }
    }

    private func singlePlayerViewModel() -> SinglePlayerGameViewModel {
        let viewModel = SinglePlayerGameViewModel(category: .bible, questionRepository: JSONQuestionRepository())
        viewModel.turns = demo.answered.map { Turn(player: viewModel.player, isAnswered: true, wasCorrect: $0) }
        return viewModel
    }

    private func teamViewModel() -> GameViewModel {
        let viewModel = GameViewModel(category: .bible, questionRepository: JSONQuestionRepository())
        viewModel.turns = demo.answered.enumerated().map { index, wasCorrect in
            Turn(player: index.isMultiple(of: 2) ? viewModel.player1 : viewModel.player2, isAnswered: true, wasCorrect: wasCorrect)
        }
        return viewModel
    }
}
#endif
