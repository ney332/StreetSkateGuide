import SwiftUI

struct HomeView: View {
    let onStart: () -> Void
    @State private var isAnimating = false
    @State private var titleScale: CGFloat = 0.8
    let pianoAudioController = BasicAudioController(filename: "buttonClick.mp3")
    
    var body: some View {
        ZStack {
            
            Image("Background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
              
            
            
           
            
            VStack(spacing: 80) {
                Spacer()
                
                VStack {
                    Image("Title")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 600, height: 300)
                        .offset(y: -50)
                        .onAppear {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.2)) {
                            titleScale = 1.0
                        }
                    }


            }
                .padding(.bottom,100)
                
                Spacer()
                
                // Personagem Skatista (menor, canto inferior esquerdo)
                HStack {
                    Image("Skater")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 800, height: 900)
                        .padding([.leading, .bottom], 2)
                    
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140)
                
                Spacer()
                
                // Botão Começar
                Button(action: {
                    pianoAudioController?.play()
                    onStart()
                }) {
                    HStack {
                        Text("START")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 24))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 50)
                    .padding(.vertical, 20)
                    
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
                    .cornerRadius(30)
                    .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 5)
                }
                .padding(.bottom, 50)
                .scaleEffect(isAnimating ? 1.05 : 1.0)
                
                Spacer()
            }
            .padding()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
}


#if swift(>=5.9)
import SwiftUI
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, *)

#Preview{
    HomeView(onStart: {})
        .previewDevice("iPad Pro (13-inch) (M5)")
}
#endif

