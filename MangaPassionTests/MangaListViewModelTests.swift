//
//  MangaListViewModelTests.swift
//  MangaPassionTests
//
import Testing
@testable import MangaPassion

struct MangaListViewModelTests {

    @Test func loadFirstPageLoadsAllMangasByDefault() async throws {
        let fake = FakeMangaService()
        fake.mangasToReturn = [.sample(id: 1, title: "One"), .sample(id: 2, title: "Two")]
        fake.totalToReturn = 2
        let viewModel = MangaListViewModel(service: fake)

        await viewModel.loadFirstPage()

        #expect(viewModel.mangas.count == 2)
        #expect(viewModel.mangas.first?.title == "One")
        #expect(viewModel.errorMessage == nil)
    }

    @Test func settingASearchSourceCallsSearchMangas() async throws {
        let fake = FakeMangaService()
        fake.mangasToReturn = [.sample(id: 3, title: "Dragon Ball")]
        fake.totalToReturn = 1
        let viewModel = MangaListViewModel(service: fake)

        await viewModel.setSource(.search("dragon"))

        #expect(fake.lastSearchText == "dragon")
        #expect(viewModel.mangas.map(\.title) == ["Dragon Ball"])
    }

    @Test func settingACategorySourceCallsFilteredFetch() async throws {
        let fake = FakeMangaService()
        let viewModel = MangaListViewModel(service: fake)

        await viewModel.setSource(.category(.genre("Romance")))

        #expect(fake.lastCategory == .genre("Romance"))
    }

    @Test func reselectingTheSameSourceDoesNotReload() async throws {
        let fake = FakeMangaService()
        let viewModel = MangaListViewModel(service: fake)
        await viewModel.setSource(.category(.genre("Romance")))
        let callsAfterFirstSelection = fake.totalFetchCalls

        await viewModel.setSource(.category(.genre("Romance")))

        #expect(fake.totalFetchCalls == callsAfterFirstSelection)
    }

    @Test func loadNextPageIfNeededDoesNothingWhenNotAtLastItem() async throws {
        let fake = FakeMangaService()
        fake.mangasToReturn = [.sample(id: 1), .sample(id: 2)]
        fake.totalToReturn = 10
        let viewModel = MangaListViewModel(service: fake)
        await viewModel.loadFirstPage()
        let notLastManga = viewModel.mangas[0]

        await viewModel.loadNextPageIfNeeded(currentItem: notLastManga)

        #expect(viewModel.mangas.count == 2)
    }

    @Test func errorFromServiceIsSurfacedAsErrorMessage() async throws {
        let fake = FakeMangaService()
        fake.errorToThrow = APIError.httpError(statusCode: 500, reason: nil)
        let viewModel = MangaListViewModel(service: fake)

        await viewModel.loadFirstPage()

        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.mangas.isEmpty)
    }

    @Test func aLateResponseFromAnOldSearchIsIgnored() async throws {
        let fake = FakeMangaService()
        let gate = ResponseGate()
        fake.searchHandler = { text, page in
            if text == "Monster" { await gate.wait() }
            return PagedResponse(items: [.sample(title: text)], metadata: Metadata(total: 1, page: page, per: 20))
        }
        let viewModel = MangaListViewModel(service: fake)

        let monster = Task { await viewModel.setSource(.search("Monster")) }
        await gate.waitUntilBlocked()
        await viewModel.setSource(.search("Berserk"))
        gate.open()
        await monster.value

        #expect(viewModel.mangas.map(\.title) == ["Berserk"])
        #expect(viewModel.isLoading == false)
    }

    @Test func retryingAFailedPageRequestsTheSamePage() async throws {
        let fake = FakeMangaService()
        fake.mangasToReturn = [.sample(id: 1)]
        fake.totalToReturn = 3
        let viewModel = MangaListViewModel(service: fake)
        await viewModel.loadFirstPage()

        fake.errorToThrow = APIError.invalidResponse
        await viewModel.loadNextPageIfNeeded(currentItem: viewModel.mangas[0])
        #expect(viewModel.errorMessage != nil)

        fake.errorToThrow = nil
        fake.mangasToReturn = [.sample(id: 2)]
        await viewModel.retryPage()

        #expect(fake.requestedPages == [1, 2, 2])
        #expect(viewModel.mangas.map(\.id) == [1, 2])
    }

    @Test func aCancelledSearchCanBeRequestedAgain() async throws {
        let fake = FakeMangaService()
        let gate = ResponseGate()
        fake.searchHandler = { _, _ in
            await gate.wait()
            try Task.checkCancellation()
            return PagedResponse(items: [.sample()], metadata: Metadata(total: 1, page: 1, per: 20))
        }
        let viewModel = MangaListViewModel(service: fake)

        let first = Task { await viewModel.setSource(.search("Monster")) }
        await gate.waitUntilBlocked()
        first.cancel()
        gate.open()
        await first.value
        #expect(viewModel.errorMessage == nil)

        fake.searchHandler = nil
        fake.mangasToReturn = [.sample()]
        await viewModel.setSource(.search("Monster"))

        #expect(viewModel.mangas.count == 1)
    }
}
