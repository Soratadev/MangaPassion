//
//  SessionViewModel.swift
//  MangaPassion
//
//  Created by Alejandro Ortega García on 08/09/2026.
//
import Foundation

@Observable
final class SessionViewModel {
    private(set) var token: String?
    private(set) var isRestoringSession = true
    var errorMessage: String?
    private(set) var storageErrorMessage: String?

    private let accountService: AccountServicing
    private let tokenStore: TokenStoring
    private(set) var needsRenewal = false
    private var isRenewing = false
    private var sessionGeneration = 0

    var isLoggedIn: Bool { token != nil }

    init(accountService: AccountServicing = AccountService(), tokenStore: TokenStoring = KeychainTokenStore()) {
        self.accountService = accountService
        self.tokenStore = tokenStore
    }

    func restoreSession() async {
        defer { isRestoringSession = false }
        guard let storedToken = tokenStore.load() else { return }
        await renew(storedToken)
    }

    func renewPendingSession() async {
        guard needsRenewal, let token else { return }
        await renew(token)
    }

    private func renew(_ currentToken: String) async {
        // Dos renovaciones a la vez invalidarían el token una a la otra
        guard !isRenewing else { return }
        isRenewing = true
        defer { isRenewing = false }
        let generation = sessionGeneration
        do {
            let renewedToken = try await accountService.renewToken(currentToken)
            guard generation == sessionGeneration else { return }
            token = renewedToken
            needsRenewal = false
            persist(renewedToken)
        } catch APIError.httpError(statusCode: 401, reason: _) {
            guard generation == sessionGeneration else { return }
            discardRejectedSession()
        } catch {
            // Sin red o con el servidor caído no sabemos si el token ha caducado: se conserva
            guard generation == sessionGeneration else { return }
            token = currentToken
            needsRenewal = true
        }
    }

    private func discardRejectedSession() {
        token = nil
        needsRenewal = false
        do {
            try tokenStore.delete()
        } catch {
            errorMessage = String(
                localized: "The expired session couldn't be removed from this device.",
                comment: "Keychain delete failed after the session expired."
            )
        }
    }

    func register(email: String, password: String) async -> Bool {
        errorMessage = nil
        do {
            try await accountService.register(UserCredentials(email: email, password: password))
            return true
        } catch {
            errorMessage = message(for: error)
            return false
        }
    }

    func login(email: String, password: String) async {
        errorMessage = nil
        do {
            let newToken = try await accountService.login(UserCredentials(email: email, password: password))
            sessionGeneration += 1
            needsRenewal = false
            token = newToken
            persist(newToken)
        } catch {
            errorMessage = message(for: error)
        }
    }

    // Si el token sigue en el Llavero, la sesión volvería al abrir la app: no la damos por cerrada
    func logout() {
        do {
            try tokenStore.delete()
            sessionGeneration += 1
            needsRenewal = false
            token = nil
            storageErrorMessage = nil
        } catch {
            storageErrorMessage = String(
                localized: "Couldn't log out because the session couldn't be removed from this device. Please try again.",
                comment: "Keychain delete failed on log out."
            )
        }
    }

    private func persist(_ token: String) {
        do {
            try tokenStore.save(token)
            storageErrorMessage = nil
        } catch {
            storageErrorMessage = String(
                localized: "Couldn't save your session on this device. You'll need to log in again next time.",
                comment: "Keychain write failed."
            )
        }
    }

    private func message(for error: Error) -> String {
        if case APIError.httpError(_, let reason) = error, let reason {
            return reason
        }
        return String(localized: "Something went wrong. Please try again.", comment: "Generic auth error fallback")
    }
}
