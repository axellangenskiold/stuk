import SwiftUI

struct CardView: View {
    @Binding var path: NavigationPath
    
    @State private var isFlipped = false
    @State var frontDegree = 90.0
    @State var backDegree = 0.0
    let durationDelay: CGFloat = 0.15
    @State var isLoadingCard = false // State to track if loading card is shown
    @State var isShowingQR = false // State to track if the QR image is shown
    
    @State var circle: Int = 1
    
    @State private var dragOffset: CGFloat = 0.0 // Tracks the drag gesture
    @State private var isDragging = false
    
    var body: some View {
        ZStack {
            MovingBackground()
        
            VStack {
                Spacer()
                ZStack {
                    FlipableCardView(degree: $frontDegree, isFake: false, circle: $circle)
                        .accessibilityHidden(!isFlipped)
                    FlipableCardView(degree: $backDegree, isFake: true, circle: $circle)
                        .accessibilityHidden(isFlipped)
                }
                .contentShape(Rectangle())
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("card.faces")
                .accessibilityValue(isFlipped ? "Bildsida" : "Namnsida")
                .onTapGesture {
                    flipCard()
                }
                .gesture(
                    withAnimation(.linear) {
                        DragGesture()
                            .onChanged { value in
                                isDragging = true
                                dragOffset = value.translation.width
                            }
                            .onEnded { value in
                                isDragging = false
                                handleDragEnd(value: value)
                            }
                    }
                )
                .padding(.bottom, 100)
            }
            
            VStack {
                Spacer()
                
                HStack {
                    Button(action: {
                        var transaction = Transaction()
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            path.removeLast()
                        }
                    }) {
                        Text("Stäng")
                            .foregroundStyle(.white)
                            .font(.custom("Arial", size: 20))
                            .padding(.leading, 0)
                            .padding(.trailing, 48)
                    }
                    
                    Button(action: {
                        circle = 1
                    }) {
                        ZStack {
                            Circle()
                                .frame(width: 32)
                                .foregroundStyle(circle == 1 ? .white : .black)
                            
                            Text("1")
                                .foregroundStyle(circle == 1 ? .black : .white)
                            
                        }
                        .padding(.trailing, 0)
                    }
                    .disabled(circle == 1)
                    
                    Button(action: {
                        circle = 2
                    }) {
                        ZStack {
                            Circle()
                                .frame(width: 32)
                                .foregroundStyle(circle == 2 ? .white : .black)
                            
                            Text("2")
                                .foregroundStyle(circle == 2 ? .black : .white)
                            
                        }
                        .padding(.horizontal, 0)
                    }
                    .disabled(circle == 2)
                    
                    Button(action: {
                        circle = 3
                    }) {
                        ZStack {
                            Circle()
                                .frame(width: 32)
                                .foregroundStyle(circle == 3 ? .white : .black)
                            
                            Text("3")
                                .foregroundStyle(circle == 3 ? .black : .white)
                            
                        }
                        .padding(.leading, 0)
                    }
                    .disabled(circle == 3)
                    
                    Image("qr")
                        .resizable()
                        .frame(width: 29, height: 29)
                        .padding(.leading, 48)
                        .onTapGesture {
                            withAnimation {
                                isShowingQR = true // Show the QR card when QR image is pressed
                            }
                        }
                    
                    Image("refresh")
                        .resizable()
                        .frame(width: 30, height: 35)
                        .onTapGesture {
                            showLoadingCard() // Show loading card when refresh is pressed
                        }
                }
            }
            
            // Show the QR card full screen when isShowingQR is true
            if isShowingQR {
                ZStack {
                    Color.black.opacity(0.7)
                    
                    VStack {
                        Image("qrcard")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 370)
                            .onTapGesture {
                                // Prevent the card from closing when it's tapped
                            }
                    }
                }
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    // Close the QR card when tapping outside the image
                    withAnimation {
                        isShowingQR = false
                    }
                }
            }
            
            // Show the loading card when isLoadingCard is true
            if isLoadingCard {
                ZStack {
                    Color.STUK_GRAY.opacity(1)
                    
                    VStack {
                        Image("loadingcard")
                            .resizable()
                            .scaledToFit()
                    }
                }
                .edgesIgnoringSafeArea(.all)
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            showNameSide()
        }
        .onChange(of: circle) { _ in
            showNameSide()
        }
    }

    private func showNameSide() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isFlipped = false
            frontDegree = 90
            backDegree = 0
        }
    }
    
    func flipCard() {
        isFlipped = !isFlipped
        if !isFlipped {
            withAnimation(.linear(duration: durationDelay)) {
                frontDegree = 90
            }
            withAnimation(.linear(duration: durationDelay)
                .delay(durationDelay)) {
                    backDegree = 0
                }
            
        } else {
            withAnimation(.linear(duration: durationDelay)) {
                backDegree = -90
            }
            withAnimation(.linear(duration: durationDelay)
                .delay(durationDelay)) {
                    frontDegree = 0
                }
        }
    }
    
    func showLoadingCard() {
        isLoadingCard = true
        
        // Automatically close the loading card after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                isLoadingCard = false
            }
        }
    }
    
    private func offset(for cardIndex: Int) -> CGFloat {
        let positionDifference = CGFloat(cardIndex - circle)
        return dragOffset + positionDifference * UIScreen.main.bounds.width
    }
    
    // Calculate the opacity for each card
    private func opacity(for cardIndex: Int) -> Double {
        abs(cardIndex - circle) > 1 ? 0 : 1
    }
    
    // Ensure the active card is on top
    private func zIndex(for cardIndex: Int) -> Double {
        cardIndex == circle ? 1 : 0
    }
    
    // Handle when the drag gesture ends
    private func handleDragEnd(value: DragGesture.Value) {
        let threshold: CGFloat = 50.0
        if value.translation.width > threshold && circle > 1 {
            // Swiped right
            circle -= 1
        } else if value.translation.width < -threshold && circle < 3 {
            // Swiped left
            circle += 1
        } else {
            // Snap back to the current card
            dragOffset = 0
        }
    }
}

#Preview {
    CardView(path: .constant(NavigationPath()))
}
