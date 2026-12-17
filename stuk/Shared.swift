//
//  Shared.swift
//  stuk
//
//  Created by Axel Langenskiöld on 2024-09-19.
//

import Foundation
import Combine

enum SemesterDates {
    static let couponExpiry = "31 dec 2026"
}

final class Shared: ObservableObject {
    static let hostName = "Axel Langenskiöld"
    static let hostPersonNbr = "020117-3713"
    static let shared = Shared()
    private let defaults: UserDefaults
    
    static func sanitizeString(_ input: String) -> String {
        let lettersOnly = input.replacingOccurrences(of: "[^a-zA-Z ]", with: "", options: .regularExpression)
        let formattedString = lettersOnly.replacingOccurrences(of: " ", with: "_")
        return formattedString
    }
    
    //21 chars
    //////////////////////////////////////////////////////////////////////////////////////////////////
//    /AXEL LANGENSKIÖLD AXEL LANGENSKIÖLD AXEL LANGENSKIÖLD
//
    @Published var name: String = Shared.hostName {
        didSet { defaults.set(name, forKey: "name") }
    }

    @Published var initials: String = "AL" {
        didSet { defaults.set(initials, forKey: "initials") }
    }

    @Published var email: String = "axel@langenskiold.se" {
        didSet { defaults.set(email, forKey: "mail") }
    }

    @Published var personNbr: String = Shared.hostPersonNbr {
        didSet { defaults.set(personNbr, forKey: "personnummer") }
    }

    @Published var isLangs: Bool = true {
        didSet { defaults.set(isLangs, forKey: "isBigLangs") }
    }

    @Published var isHost: Bool = true {
        didSet { defaults.set(isHost, forKey: "isHost") }
    }

    @Published var autoAlignCardText: Bool = true {
        didSet { defaults.set(autoAlignCardText, forKey: "autoAlignCardText") }
    }
    
    @Published var firstPadding: CGFloat = 73 {
        didSet { defaults.set(Double(firstPadding), forKey: "firstPadding") }
    }
    
    @Published var secondPadding: CGFloat = 0 {
        didSet { defaults.set(Double(secondPadding), forKey: "secondPadding") }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        // Defaults are fallbacks for a fresh install, never replacements for saved edits.
        defaults.register(defaults: [
            "name": name,
            "personnummer": personNbr,
            "mail": email,
            "initials": initials,
            "isBigLangs": isLangs,
            "isHost": isHost,
            "autoAlignCardText": autoAlignCardText,
            "firstPadding": Double(firstPadding),
            "secondPadding": Double(secondPadding)
        ])

        name = defaults.string(forKey: "name") ?? name
        personNbr = defaults.string(forKey: "personnummer") ?? personNbr
        email = defaults.string(forKey: "mail") ?? email
        initials = defaults.string(forKey: "initials") ?? initials
        isLangs = defaults.bool(forKey: "isBigLangs")
        isHost = defaults.bool(forKey: "isHost")
        autoAlignCardText = defaults.bool(forKey: "autoAlignCardText")
        firstPadding = CGFloat(defaults.double(forKey: "firstPadding"))
        secondPadding = CGFloat(defaults.double(forKey: "secondPadding"))
    }
    ////////////////////////////////////////////////////////////////////////////////////////////////
    ///VICTOR EKSTORM VICTOR EKSTORM VICTOR EKSTORM

//    var name: String = "Victor Ekstorm"
//
//    var initials: String = "VE"
//
//    var email: String = "victor.ekstorm@gamil.com"
//
//    var personNbr: String = "020322-6691"
//
//    var isLangs: Bool = false
//
//    var secondPadding: CGFloat = 78
//    ////////////////////////////////////////////////////////////////////////////////////////////////////////
    ///MAURITZ SAHLIN MAURITZ SAHLIN MAURITZ SAHLIN
//    
//    var name: String = "Mauritz Sahlin"
//    
//    var initials: String = "MS"
//    
//    var email: String = "moje.sahlin@gmail.com"
//    
//    var personNbr: String = "020526-8352"
//
//    var isLangs: Bool = false
//
//    var secondPadding: CGFloat = 78
    /////////////////////////////////////////////////////////////////////////////////////////////////////
    ///ADAM LADENVALL ADAM LADENVALL ADAM LADENVALL
    
//    var name: String = "Adam Ladenvall"
//    
//    var initials: String = "AL"
//    
//    var email: String = "adam.ladenvall@hotmail.com"
//    
//    var personNbr: String = "020315-6975"
//    
//    var isLangs: Bool = false
//
//    var secondPadding: CGFloat = 78
    //////////////////////////////////////////////////////////////////////////////////////////////////////
    ///MIKAEL BAMBERG
//    var name: String = "Mikael Bamberg"
//    
//    var initials: String = "MB"
//    
//    var email: String = "mikaelbamberg@gmail.com"
//    
//    var personNbr: String = "030605-7977"
//    
//    var isLangs: Bool = false
//
//    var secondPadding: CGFloat = 75

    //////////////////////////////////////////////////////////////////////////////////////////////////////
    //OSCAR VON SCHMALENSEE
//    var name: String = "Oskar von Schmalensee"
//    
//    var initials: String = "OS"
//    
//    var email: String = "oscars.vonschmalensee@gmail.com"
//    
//    var personNbr: String = "0206727-7717"
//    
//    var isLangs: Bool = false
//    
//    var firstPadding: CGFloat = 83
//
//    var secondPadding: CGFloat = 88
    //////////////////////////////////////////////////////////////////////////////////////////////////////
    ///OSKAR BLOMDAHL OSKAR BLOMDAHL OSKAR BLOMDAHL
//    var name: String = "Oskar Blomdahl"
//    
//    var initials: String = "OS"
//    
//    var email: String = "oskarblomdahl.gmail.com"
//    
//    var personNbr: String = "020401-5994"
//    
//    var isLangs: Bool = false
//    
//    var firstPadding: CGFloat = 74
//    
//    var secondPadding: CGFloat = 82
    //////////////////////////////////////////////////////////////////////////////////////////////////////
    ///EMIL SKÖLDBERG EMIL SKÖLDBERG EMIL SKÖLDBERG
//    var name: String = "Emil Sköldberg"
//
//    var initials: String = "ES"
//
//    var email: String = "emilskolberg@gmail.com"
//
//    var personNbr: String = "030202-0011"
//
//    var isLangs: Bool = false
//    
//    var firstPadding: CGFloat = 74
//
//    var secondPadding: CGFloat = 82
    //////////////////////////////////////////////////////////////////////////////////////////////////////
    ///HAMPUS STÅLHANDSKE HAMPUS STÅLHANDSKE HAMPUS STÅLHANDSKE
//    var name: String = "Hampus Stålhandske"
//
//    var initials: String = "HS"
//
//    var email: String = "hampus.stalhandske@gmail.com"
//
//    var personNbr: String = "020302-6653"
//
//    var isLangs: Bool = false
//
//    var secondPadding: CGFloat = 78
    //////////////////////////////////////////////////////////////////////////////////////////////////////
    ///LEO JANSSON LEO JANSSON LEO JANSSON LEO JANSSON LEO JANSSON
//    var name: String = "Leo Jansson"
//
//    var initials: String = "JS"
//
//    var email: String = "leo.jansson@gmail.com"
//
//    var personNbr: String = "021023-1817"
//
//    var isLangs: Bool = false
//
//    var secondPadding: CGFloat = 78
    //////////////////////////////////////////////////////////////////////////////////////////////////////
    ///OTTO SAHLIN OTTO SAHLIN OTTO SAHLIN OTTO SAHLIN
//    var name: String = "Otto Sahlin"
//
//    var initials: String = "OS"
//
//    var email: String = "otto.sahlin@gmail.com"
//
//    var personNbr: String = "050404-1930"
//
//    var isLangs: Bool = false
//
//    var secondPadding: CGFloat = 77
    //////////////////////////////////////////////////////////////////////////////////////////////////////
    ///OTTO SAHLIN OTTO SAHLIN OTTO SAHLIN OTTO SAHLIN
//    var name: String = "Hugo Jisland"
//
//    var initials: String = "OS"
//
//    var email: String = "otto.sahlin@gmail.com"
//
//    var personNbr: String = "021010-2653"
//
//    var isLangs: Bool = false
//
//    var secondPadding: CGFloat = 77
    //////////////////////////////////////////////////////////////////////////////////////////////////////
    ///MICHAEL ROSENQVIST MICHAEL ROSENQVIST MICHAEL ROSENQVIST
//    var name: String = "Michael Rosenqvist"
//
//    var initials: String = "MR"
//
//    var email: String = "michael.rosenqvist@gmail.com"
//
//    var personNbr: String = "020611-1031"
//
//    var isLangs: Bool = false
//    
//    var firstPadding: CGFloat = 80
//
//    var secondPadding: CGFloat = 77

    
    
}
