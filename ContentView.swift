import SwiftUI

struct ContentView: View {
    @State private var currentScreen: Screen = .home
    @State private var selectedTrick: SkateTrick?
    
    enum Screen {
        case home
        case introduction
        case trickSelection
        case trickDetail(SkateTrick)
        case congratulations
        case game
    }
    
    var body: some View {
        ZStack {
            switch currentScreen {
            case .home:
                HomeView(onStart: {
                    withAnimation {
                        currentScreen = .introduction
                    }
                })
            case .introduction:
                IntroductionView(onContinue: {
                    withAnimation {
                        currentScreen = .trickSelection
                    }
                }, onBack: {
                    withAnimation {
                        currentScreen = .home
                    }
                })
            case .trickSelection:
                TrickSelectionView(onTrickSelected: { trick in
                    selectedTrick = trick
                    withAnimation {
                        currentScreen = .trickDetail(trick)
                    }
                }, onBack: {
                    withAnimation {
                        currentScreen = .introduction
                    }
                })
            case .trickDetail(let trick):
                TrickDetailView(trick: trick, onNext: {
                    if trick == .kickflip {
                        withAnimation {
                            currentScreen = .congratulations
                        }
                    } else {
                        withAnimation {
                            currentScreen = .trickSelection
                        }
                    }
                }, onBack: {
                    withAnimation {
                        currentScreen = .trickSelection
                    }
                })
            case .congratulations:
                CongratulationsView(onPlayGame: {
                    withAnimation {
                        currentScreen = .game
                    }
                }, onBack: {
                    withAnimation {
                        currentScreen = .trickSelection
                    }
                })
            case .game:
                GameView3D(onExit: {
                    withAnimation {
                        currentScreen = .home
                    }
                })
            }
        }
    }
}

