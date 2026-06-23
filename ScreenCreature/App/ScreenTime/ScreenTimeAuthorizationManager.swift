//
//  ScreenTimeAuthorizationManager.swift
//  ScreenCreature (App)
//
//  FamilyControls authorization. The grant is persisted to the App Group and
//  restored on launch, and we only PROMPT once (first launch) — so killing and
//  reopening the app never loses or re-asks for the permission.
//

import Foundation

#if canImport(FamilyControls)
import FamilyControls
#endif

@MainActor
@Observable
final class ScreenTimeAuthorizationManager {

    enum Status: Equatable {
        case unknown, notDetermined, approved, denied, unavailable

        var label: String {
            switch self {
            case .unknown:        return "未確認"
            case .notDetermined:  return "未許可"
            case .approved:       return "許可済み"
            case .denied:         return "拒否"
            case .unavailable:    return "この端末では利用不可"
            }
        }
        var isApproved: Bool { self == .approved }
    }

    private(set) var status: Status = .unknown

    private let defaults = UserDefaults(suiteName: AppGroupConfig.suiteName)
    private let approvedKey = "st_approved"
    private let requestedKey = "st_requested"

    init() {
        // Restore the last known grant immediately so the UI doesn't flicker
        // back to "未許可" on relaunch.
        if defaults?.bool(forKey: approvedKey) == true {
            status = .approved
        }
        refresh()
    }

    private var rememberedApproved: Bool {
        defaults?.bool(forKey: approvedKey) ?? false
    }

    var hasRequestedOnce: Bool {
        defaults?.bool(forKey: requestedKey) ?? false
    }

    /// Reconcile with the system, persisting the result.
    func refresh() {
        #if canImport(FamilyControls)
        switch AuthorizationCenter.shared.authorizationStatus {
        case .approved:
            status = .approved
            defaults?.set(true, forKey: approvedKey)
        case .denied:
            status = .denied
            defaults?.set(false, forKey: approvedKey)
        case .notDetermined:
            // Trust a previously-granted approval rather than resetting the UI.
            status = rememberedApproved ? .approved : .notDetermined
        @unknown default:
            status = rememberedApproved ? .approved : .unknown
        }
        #else
        status = .unavailable
        #endif
    }

    /// Prompt for authorization only the first time, ever. No-op afterwards.
    func requestOnce() async {
        guard !hasRequestedOnce else {
            refresh()
            return
        }
        await requestAuthorization()
    }

    func requestAuthorization() async {
        defaults?.set(true, forKey: requestedKey)
        #if canImport(FamilyControls)
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
        } catch {
            // Keep any remembered approval; just reconcile below.
        }
        refresh()
        #else
        status = .unavailable
        #endif
    }
}
