//
//  ScreenshotDemo.swift
//  TrailblazersTrivia
//

#if DEBUG
import SwiftUI

// Launch arguments: -trailDemoMode single|couch|group -trailDemoAnswers CWCCW -trailDemoAutoAdvance YES
struct ScreenshotDemo {
    enum Mode: String {
        case single
        case couch
        case group
    }

    let mode: Mode
    let answered: [Bool]
    let autoAdvance: Bool

    static var fromLaunchArguments: ScreenshotDemo? {
        let defaults = UserDefaults.standard
        guard let rawMode = defaults.string(forKey: "trailDemoMode"),
              let mode = Mode(rawValue: rawMode) else {
            return nil
        }
        let answers = defaults.string(forKey: "trailDemoAnswers") ?? ""
        return ScreenshotDemo(
            mode: mode,
            answered: answers.compactMap { $0 == "C" ? true : $0 == "W" ? false : nil },
            autoAdvance: defaults.bool(forKey: "trailDemoAutoAdvance")
        )
    }
}

struct ScreenshotDemoView: View {
    let demo: ScreenshotDemo

    @State private var path: [Routes] = []
    @State private var singlePlayerViewModel: SinglePlayerGameViewModel
    @State private var teamViewModel: GameViewModel

    init(demo: ScreenshotDemo) {
        self.demo = demo
        self._singlePlayerViewModel = State(initialValue: Self.makeSinglePlayerViewModel(answered: demo.answered))
        self._teamViewModel = State(initialValue: Self.makeTeamViewModel(answered: demo.answered))
    }

    var body: some View {
        NavigationStack(path: $path) {
            gameScreen
        }
        .task {
            await autoAdvance()
        }
    }

    @ViewBuilder
    private var gameScreen: some View {
        switch demo.mode {
        case .single:
            SinglePlayerGameScreen(path: $path, viewModel: singlePlayerViewModel)
        case .couch:
            CouchModeGameScreen(path: $path, viewModel: teamViewModel)
        case .group:
            GameScreen(path: $path, viewModel: teamViewModel)
        }
    }

    private func autoAdvance() async {
        guard demo.autoAdvance, demo.mode == .single else { return }
        try? await Task.sleep(for: .seconds(3))
        singlePlayerViewModel.selectAnswer(singlePlayerViewModel.currentQuestion.answer)
        try? await Task.sleep(for: .seconds(2))
        singlePlayerViewModel.continueToNextQuestion()
    }

    private static func makeSinglePlayerViewModel(answered: [Bool]) -> SinglePlayerGameViewModel {
        let viewModel = SinglePlayerGameViewModel(category: .bible, questionRepository: JSONQuestionRepository())
        viewModel.turns = answered.map { Turn(player: viewModel.player, isAnswered: true, wasCorrect: $0) }
        return viewModel
    }

    private static func makeTeamViewModel(answered: [Bool]) -> GameViewModel {
        let viewModel = GameViewModel(category: .bible, questionRepository: JSONQuestionRepository())
        for wasCorrect in answered {
            if wasCorrect {
                viewModel.answeredCorrect()
            } else {
                viewModel.answeredWrong()
            }
        }
        return viewModel
    }
}
#endif
