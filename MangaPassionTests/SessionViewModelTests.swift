//
//  SessionViewModelTests.swift
//  MangaPassionTests
//
import Testing
@testable import MangaPassion

struct SessionViewModelTests {

    @Test func loginSuccessStoresTokenAndClearsError() async throws {
        let account = FakeAccountService()
        account.tokenToReturn = "abc123"
        let tokenStore = FakeTokenStore()
        let session = SessionViewModel(accountService: account, tokenStore: tokenStore)

        await session.login(email: "a@b.com", password: "secret123")

        #expect(session.token == "abc123")
        #expect(session.isLoggedIn == true)
        #expect(tokenStore.storedToken == "abc123")
        #expect(session.errorMessage == nil)
    }

    @Test func loginFailureSurfacesServerReason() async throws {
        let account = FakeAccountService()
        account.errorToThrow = APIError.httpError(statusCode: 401, reason: "Unauthorized")
        let session = SessionViewModel(accountService: account, tokenStore: FakeTokenStore())

        await session.login(email: "a@b.com", password: "wrong")

        #expect(session.token == nil)
        #expect(session.errorMessage == "Unauthorized")
    }

    @Test func registerSuccessReturnsTrue() async throws {
        let account = FakeAccountService()
        let session = SessionViewModel(accountService: account, tokenStore: FakeTokenStore())

        let success = await session.register(email: "new@b.com", password: "secret123")

        #expect(success == true)
        #expect(account.registeredCredentials?.email == "new@b.com")
    }

    @Test func restoreSessionRenewsAnExistingToken() async throws {
        let account = FakeAccountService()
        account.tokenToReturn = "renewed-token"
        let tokenStore = FakeTokenStore()
        tokenStore.storedToken = "old-token"
        let session = SessionViewModel(accountService: account, tokenStore: tokenStore)

        await session.restoreSession()

        #expect(session.token == "renewed-token")
        #expect(session.isRestoringSession == false)
        #expect(account.renewedToken == "old-token")
    }

    @Test func restoreSessionClearsAnExpiredToken() async throws {
        let account = FakeAccountService()
        account.errorToThrow = APIError.httpError(statusCode: 401, reason: "Users not authenticated.")
        let tokenStore = FakeTokenStore()
        tokenStore.storedToken = "expired-token"
        let session = SessionViewModel(accountService: account, tokenStore: tokenStore)

        await session.restoreSession()

        #expect(session.token == nil)
        #expect(tokenStore.storedToken == nil)
    }

    @Test func restoreSessionWithNoStoredTokenStaysLoggedOut() async throws {
        let session = SessionViewModel(accountService: FakeAccountService(), tokenStore: FakeTokenStore())

        await session.restoreSession()

        #expect(session.token == nil)
        #expect(session.isRestoringSession == false)
    }

    @Test func logoutClearsTokenFromMemoryAndStore() async throws {
        let tokenStore = FakeTokenStore()
        tokenStore.storedToken = "abc"
        let session = SessionViewModel(accountService: FakeAccountService(), tokenStore: tokenStore)
        await session.restoreSession()

        session.logout()

        #expect(session.token == nil)
        #expect(tokenStore.storedToken == nil)
    }
}
