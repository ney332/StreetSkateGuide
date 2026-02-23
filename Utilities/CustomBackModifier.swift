//
//  CustomBackModifier.swift
//  StreetSkateGuide
//
//  Created by Lorran on 11/02/26.
//


struct CustomBackModifier: ViewModifier {
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: action) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                            Text("Voltar")
                        }
                    }
                }
            }
    }
}

extension View {
    func customBack(action: @escaping () -> Void) -> some View {
        modifier(CustomBackModifier(action: action))
    }
}
