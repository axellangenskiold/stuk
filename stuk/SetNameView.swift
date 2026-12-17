//
//  SetNameView.swift
//  stuk
//
//  Created by Axel Langenskiöld on 2025-02-28.
//

import SwiftUI
import FirebaseFirestore

struct SetNameView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var profile = Shared.shared

    @State private var paddingMLN: String
    @State private var paddingVanligt: String

    @FocusState private var isNameFocused: Bool
    @FocusState private var isPersonnummerFocused: Bool
    @FocusState private var isMailFocused: Bool
    @FocusState private var isInitialerFocused: Bool
    @FocusState private var isPaddingMLNFocused: Bool
    @FocusState private var isPaddingVanligtFocused: Bool

    init() {
        let profile = Shared.shared
        self.paddingMLN = Double(profile.firstPadding).formatted(.number.grouping(.never))
        self.paddingVanligt = Double(profile.secondPadding).formatted(.number.grouping(.never))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        Toggle("Is host", isOn: $profile.isHost)
                            .tint(.green)
                            .foregroundStyle(.white)
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(white: 0.10)))
                            .accessibilityIdentifier("settings.isHost")
                        Text(profile.isHost ? "Korten visar värdens namn och personnummer med samma textjustering som nedan." : "Korten visar uppgifterna nedan.")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.6))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        field(placeholder: "Firstname Lastname", text: $profile.name, focus: $isNameFocused)
                            .accessibilityIdentifier("settings.name")
                        field(placeholder: "personnummer: YYMMDD-XXXX", text: $profile.personNbr, focus: $isPersonnummerFocused)
                        field(placeholder: "mail", text: $profile.email, focus: $isMailFocused)
                            .accessibilityIdentifier("settings.email")
                        field(placeholder: "initialer: AL", text: $profile.initials, focus: $isInitialerFocused)
                        Toggle("Automatisk textjustering", isOn: $profile.autoAlignCardText)
                            .tint(.green)
                            .foregroundStyle(.white)
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(white: 0.10)))
                            .accessibilityIdentifier("settings.autoAlign")
                        Text(profile.autoAlignCardText ? "Namn och personnummer följer kortets tryckta vänsterkant." : "Justera textens placering med padding nedan.")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.6))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        field(placeholder: "padding malmökort (mellan 70 - 80)", text: $paddingMLN, focus: $isPaddingMLNFocused, keyboard: .decimalPad)
                            .disabled(profile.autoAlignCardText)
                            .opacity(profile.autoAlignCardText ? 0.45 : 1)
                            .accessibilityIdentifier("settings.firstPadding")
                        field(placeholder: "padding studentlundkort (mellan 70 - 80)", text: $paddingVanligt, focus: $isPaddingVanligtFocused, keyboard: .decimalPad)
                            .disabled(profile.autoAlignCardText)
                            .opacity(profile.autoAlignCardText ? 0.45 : 1)
                            .accessibilityIdentifier("settings.secondPadding")
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 18)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onChange(of: isPersonnummerFocused) { isFocused in
            let personnummer = profile.personNbr
            guard !isFocused, !personnummer.isEmpty else { return }

            let db = Firestore.firestore()
            let userRef = db.collection("users").document(personnummer)
            userRef.getDocument { _, error in
                if error != nil {
                    userRef.setData([
                        "timestamp": Timestamp(date: Date()),
                        "disabled": false,
                        "name": profile.name,
                        "personnummer": personnummer
                    ], merge: true) { err in
                        if let err = err {
                            print("Error saving device name to Firestore: \(err)")
                        } else {
                            print("Successfully saved device name to Firestore")
                        }
                    }
                }
            }
        }
        .onChange(of: paddingMLN) { value in
            if let padding = parsePadding(value) {
                profile.firstPadding = padding
            }
        }
        .onChange(of: paddingVanligt) { value in
            if let padding = parsePadding(value) {
                profile.secondPadding = padding
            }
        }
    }

    private func parsePadding(_ text: String) -> CGFloat? {
        guard let value = Double(text.replacingOccurrences(of: ",", with: ".")),
              value.isFinite else { return nil }
        return CGFloat(value)
    }

    private var headerBar: some View {
        ZStack {
            Text("Inställningar")
                .foregroundStyle(.white)
                .font(.system(size: 18, weight: .heavy))
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(Circle().fill(Color.white.opacity(0.1)))
                        .padding(.leading, 16)
                }
                .accessibilityLabel("Tillbaka")
                Spacer()
            }
        }
        .padding(.vertical, 14)
    }

    private func field(placeholder: String,
                       text: Binding<String>,
                       focus: FocusState<Bool>.Binding,
                       keyboard: UIKeyboardType = .default) -> some View {
        TextField("", text: text,
                  prompt: Text(placeholder).foregroundColor(.white.opacity(0.4)))
            .keyboardType(keyboard)
            .foregroundStyle(.white)
            .focused(focus)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(white: 0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
    }
}

#Preview {
    SetNameView()
}
