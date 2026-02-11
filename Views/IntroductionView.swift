import SwiftUI

struct IntroductionView: View {
    @Environment(\.dismiss) private var dismiss
    let onContinue: () -> Void
    let onBack: () -> Void
    @State private var showBubble = false
    @State private var showButton = false
    let btnAudioController = BasicAudioController(filename: "buttonClick.mp3")
    
    var body: some View {
        ZStack {
            // Fundo
            LinearGradient(
                colors: [
                    Color(red: 244/255, green: 227/255, blue: 178/255).opacity(0.35),
                    Color(red: 255/255, green: 181/255, blue: 105/255).opacity(0.45),
                    Color(red: 255/255, green: 153/255, blue: 53/255).opacity(0.55)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack {
                VStack(spacing: 30) {
                                HStack {
                                    Button(action: onBack) {
                                        HStack(spacing: 8) {
                                            Image(systemName: "chevron.left")
                                                .font(.system(size: 18, weight: .semibold))
                                            Text("Voltar")
                                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                        }
                                        .foregroundColor(.purple)
                                        .padding(12)
                                        .padding(.top, 40)
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
            }
                
                // Balão de texto
                SpeechBubble(text: """
                Hey guys, I’m Tetê! 🌙
                
                Today, we’re going to learn 3 basic skateboard tricks that are the foundation for many others!
                
                With these three, you’ll be able to unlock a lot of new tricks.
                
                This will be our learning sequence:
                
                • Ollie – the essential jump to get over obstacles
                • Shove-it – the spin needed for rotation tricks
                • Kickflip – the classic trick, the base for amazing moves
                
                After that, we’ll practice all of them in a super fun game! 🛹  
                """)
                .opacity(showBubble ? 1 : 0)
                .offset(y: showBubble ? 0 : 20)
                .padding(.bottom, 20)
                .offset(y: -50)
                
                Spacer()
                
                HStack(alignment: .bottom) {
                    Image("Hello")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 900, height: 900)
                        .padding([.leading, .bottom], 2)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                
                // Botão continuar
                if showButton {
                    Button(action: {
                        btnAudioController?.play()
                        onContinue()
                    }) {
                        HStack {
                            Text("LET'S GO!")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 22))
                            
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 18)
                        .padding(10)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 244/255, green: 227/255, blue: 178/255),
                                    Color(red: 255/255, green: 181/255, blue: 105/255),
                                    Color(red: 255/255, green: 153/255, blue: 53/255)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 5)
                    }
                    .transition(.scale.combined(with: .opacity))
                    .offset(y:140)
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.3)) {
                showBubble = true
            }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.0)) {
                showButton = true
            }
        }
    }
}

struct SpeechBubble: View {
    let text: String
    
    var body: some View {
        VStack(spacing: 0) {
            // Conteúdo do balão
            Text(text)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(.black)
                .multilineTextAlignment(.leading)
                .padding(25)
                .frame(maxWidth: 600)
                .background(Color.white)
                .cornerRadius(20)
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            
            // Ponta do balão
//            Triangle()
//                .fill(Color.white)
//                .frame(width: 30, height: 20)
//                .offset(x: -100)
//                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .padding(.horizontal, 20)
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}


        struct Arc: Shape {
            var startAngle: Angle
            var endAngle: Angle
            
            func path(in rect: CGRect) -> Path {
                var path = Path()
                path.addArc(
                    center: CGPoint(x: rect.midX, y: rect.minY),
                    radius: rect.width / 2,
                    startAngle: startAngle,
                    endAngle: endAngle,
                    clockwise: false
                )
                return path
            }
        }
#if swift(>=5.9)
import SwiftUI
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, *)

#Preview() {
    IntroductionView(onContinue: {}, onBack: {})
        .previewDevice("iPad Pro (13-inch) (M5)")
        .previewInterfaceOrientation(.landscapeLeft)
}
#endif

