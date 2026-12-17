import SwiftUI
import FirebaseFirestore

@MainActor
final class RemoteAccess: ObservableObject {
    enum Status { case checking, allowed, disabled, unavailable }

    @Published private(set) var status: Status = .checking
    let installationID: String
    private let defaults: UserDefaults
    private var isChecking = false
    private var installationListener: ListenerRegistration?
    private var profileListener: ListenerRegistration?
    private var watchedPersonNumber: String?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let savedID = defaults.string(forKey: "gcp.installationID") {
            installationID = savedID
        } else {
            installationID = UUID().uuidString.lowercased()
            defaults.set(installationID, forKey: "gcp.installationID")
        }
    }

    func refresh(requireVerification: Bool = false) async {
        if requireVerification { status = .checking }
        guard !isChecking else { return }
        isChecking = true
        defer { isChecking = false }

        let db = Firestore.firestore()
        let installation = db.collection("installations").document(installationID)
        let profile = Shared.shared
        let personNumber = profile.isHost ? Shared.hostPersonNbr : profile.personNbr

        do {
            var snapshot = try await installation.getDocument(source: .server)
            if !snapshot.exists {
                // A previously registered installation must never recreate a removed access record.
                guard !defaults.bool(forKey: "gcp.registered") else {
                    status = .unavailable
                    return
                }
                try await installation.setData([
                    "disabled": false,
                    "name": String(profile.name.prefix(200)),
                    "platform": "ios",
                    "bundleID": Bundle.main.bundleIdentifier ?? "",
                    "appVersion": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0",
                    "createdAt": FieldValue.serverTimestamp(),
                    "lastSeenAt": FieldValue.serverTimestamp()
                ])
                snapshot = try await installation.getDocument(source: .server)
            }
            guard let disabled = snapshot.data()?["disabled"] as? Bool else {
                status = .unavailable
                return
            }
            defaults.set(true, forKey: "gcp.registered")

            // Preserve the existing per-person switch as well as the new per-installation switch.
            let user = personNumber.isEmpty || personNumber.contains("/")
                ? nil : db.collection("users").document(personNumber)
            var personDisabled = false
            if let user {
                let userSnapshot = try await user.getDocument(source: .server)
                personDisabled = userSnapshot.data()?["disabled"] as? Bool ?? false
            }
            try await installation.updateData(["lastSeenAt": FieldValue.serverTimestamp(), "name": String(profile.name.prefix(200))])
            status = disabled || personDisabled ? .disabled : .allowed
            watch(installation: installation, user: user, personNumber: personNumber)
        } catch {
            // Cached data and failed requests never unlock the app.
            status = .unavailable
            NSLog("STUK access verification failed: %@", error.localizedDescription)
        }
    }

    func syncName() async {
        guard defaults.bool(forKey: "gcp.registered") else { return }
        do {
            try await Firestore.firestore().collection("installations").document(installationID)
                .updateData(["name": String(Shared.shared.name.prefix(200)), "lastSeenAt": FieldValue.serverTimestamp()])
        } catch {
            NSLog("STUK name sync will retry on the next access check: %@", error.localizedDescription)
        }
    }

    private func watch(installation: DocumentReference, user: DocumentReference?, personNumber: String) {
        if installationListener == nil {
            installationListener = installation.addSnapshotListener { [weak self] snapshot, error in
                Task { @MainActor in
                    guard let self else { return }
                    if error != nil { self.status = .unavailable; return }
                    guard let snapshot, !snapshot.metadata.isFromCache else { return }
                    if !snapshot.exists { self.status = .unavailable }
                    else if snapshot.data()?["disabled"] as? Bool == true { self.status = .disabled }
                    else if self.status == .disabled { await self.refresh() }
                }
            }
        }
        guard let user else {
            profileListener?.remove()
            profileListener = nil
            watchedPersonNumber = nil
            return
        }
        guard watchedPersonNumber != personNumber else { return }
        profileListener?.remove()
        watchedPersonNumber = personNumber
        profileListener = user.addSnapshotListener { [weak self] snapshot, error in
            Task { @MainActor in
                guard let self, self.watchedPersonNumber == personNumber else { return }
                if error != nil { self.status = .unavailable; return }
                guard let snapshot, !snapshot.metadata.isFromCache else { return }
                if snapshot.data()?["disabled"] as? Bool == true { self.status = .disabled }
                else if self.status == .disabled { await self.refresh() }
            }
        }
    }
}

struct AccessControlledAppView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var access = RemoteAccess()
    @State private var hasOpened = false
    @ObservedObject private var profile = Shared.shared

    var body: some View {
        ZStack {
            if hasOpened {
                HomeView()
                    .allowsHitTesting(access.status == .allowed)
                    .accessibilityHidden(access.status != .allowed)
            }
            if access.status != .allowed {
                Color.black.ignoresSafeArea()
                VStack(spacing: 20) {
                    if access.status == .checking {
                        ProgressView().tint(.white)
                        Text("Ansluter…")
                    } else {
                        Text(access.status == .disabled ? "Appen är inaktiverad" : "Kunde inte verifiera åtkomsten")
                            .font(.title2)
                        if access.status == .unavailable {
                            Text("Anslut till internet och försök igen.")
                            Button("Försök igen") {
                                Task { await access.refresh(requireVerification: true) }
                            }
                        }
                        Text("Installations-ID: \(access.installationID)")
                            .font(.caption)
                            .textSelection(.enabled)
                            .accessibilityIdentifier("access.installationID")
                    }
                }
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(24)
                .accessibilityIdentifier("access.gate")
            }
        }
        .onChange(of: access.status) { status in
            if status == .allowed { hasOpened = true }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                Task { await access.refresh(requireVerification: true) }
            }
        }
        .task(id: profile.name) {
            do { try await Task.sleep(nanoseconds: 600_000_000) }
            catch { return }
            await access.syncName()
        }
        .task {
            while !Task.isCancelled {
                if scenePhase == .active { await access.refresh() }
                do { try await Task.sleep(nanoseconds: 30_000_000_000) }
                catch { break }
            }
        }
    }
}
