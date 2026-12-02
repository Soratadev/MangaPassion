//
//  CollectionViewModelTests.swift
//  MangaPassionTests
//
import Testing
@testable import MangaPassion

struct CollectionViewModelTests {

    @Test func loadCollectionPopulatesEntries() async throws {
        let fake = FakeCollectionService()
        fake.entriesToReturn = [.sample(mangaID: 1, title: "One Piece"), .sample(mangaID: 2, title: "Naruto")]
        let viewModel = CollectionViewModel(service: fake)

        await viewModel.loadCollection(token: "t")

        #expect(viewModel.entries.count == 2)
        #expect(viewModel.entry(forMangaID: 1)?.manga.title == "One Piece")
    }

    @Test func saveReloadsTheCollectionAfterSucceeding() async throws {
        let fake = FakeCollectionService()
        fake.entriesToReturn = [.sample(mangaID: 5, title: "Berserk")]
        let viewModel = CollectionViewModel(service: fake)
        let request = UserMangaCollectionRequest(manga: 5, completeCollection: false, volumesOwned: [1], readingVolume: 1)

        await viewModel.save(request, token: "t")

        #expect(fake.addedRequest?.manga == 5)
        #expect(viewModel.entries.count == 1)
    }

    @Test func removeDeletesTheEntryLocally() async throws {
        let fake = FakeCollectionService()
        fake.entriesToReturn = [.sample(mangaID: 7, title: "Death Note")]
        let viewModel = CollectionViewModel(service: fake)
        await viewModel.loadCollection(token: "t")

        await viewModel.remove(mangaID: 7, token: "t")

        #expect(viewModel.entries.isEmpty)
        #expect(fake.removedMangaID == 7)
    }

    @Test func loadCollectionErrorIsSurfaced() async throws {
        let fake = FakeCollectionService()
        fake.errorToThrow = APIError.httpError(statusCode: 500, reason: nil)
        let viewModel = CollectionViewModel(service: fake)

        await viewModel.loadCollection(token: "t")

        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.entries.isEmpty)
    }

    @Test func savingIsBlockedUntilTheCollectionLoads() async throws {
        let fake = FakeCollectionService()
        fake.errorToThrow = APIError.invalidResponse
        let viewModel = CollectionViewModel(service: fake)

        await viewModel.loadCollection(token: "t")
        #expect(viewModel.canSave == false)

        fake.errorToThrow = nil
        await viewModel.loadCollection(token: "t")
        #expect(viewModel.canSave)
    }

    @Test func aResponseArrivingAfterLogoutIsIgnored() async throws {
        let fake = FakeCollectionService()
        fake.entriesToReturn = [.sample()]
        let gate = ResponseGate()
        fake.beforeReturningCollection = { await gate.wait() }
        let viewModel = CollectionViewModel(service: fake)

        let load = Task { await viewModel.loadCollection(token: "t") }
        await gate.waitUntilBlocked()
        viewModel.clear()
        gate.open()
        await load.value

        #expect(viewModel.entries.isEmpty)
        #expect(viewModel.canSave == false)
    }
}
