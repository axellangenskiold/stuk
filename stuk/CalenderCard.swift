//
//  CalenderCard.swift
//  stuk
//
//  Created by Axel Langenskiöld on 2024-09-12.
//

import SwiftUI

struct CalenderCard: View {
    @State var image: String
    @State var event: String
    @State var nation: String
    
    private var date: String {
        (EventStore.events.first { $0.title == event } ?? EventStore.events[0]).date
    }
    
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .foregroundStyle(.white)
                .frame(width: 360, height: 240)
                .shadow(radius: 1)
                .overlay() {
                    VStack {
                        Image(image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 360, height: 180)
                            .clipped()
                            .clipShape(RoundedCorner(radius: 10, corners: [.topLeft, .topRight]))
                        HStack {
                            VStack(alignment: .leading, content: {
                                Text(date)
                                    .foregroundStyle(.gray)
                                    .font(.custom("Arial", size: 10))
                                
                                Text(event)
                                    .font(.custom("Arial", size: 14))
                                    .bold()
                                
                                Text(nation)
                                    .foregroundStyle(.gray)
                                    .font(.custom("Arial", size: 10))
                            })
                            .padding(.leading, 10)
                            Spacer()
                        }
                        .padding(.vertical, 5)
                    }
                }
        }
    }
}

#Preview {
    CalenderCard(image: "kryckans", event: "Kryckans Hörna", nation: "Malmö Nation")
}
