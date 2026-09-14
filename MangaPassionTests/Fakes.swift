//
//  Fakes.swift
//  MangaPassionTests
//
import Foundation
@testable import MangaPassion

extension Manga {
    static func sample(id: Int = 1, title: String = "Sample Manga", score: Double? = 8.0) -> Manga {
        let json = """
        {
          "id": \(id), "title": "\(title)", "titleEnglish": null, "titleJapanese": null,
          "authors": [], "genres": [], "themes": [], "demographics": [],
          "startDate": null, "endDate": null, "score": \(score.map { String($0) } ?? "null"),
          "status": "finished", "chapters": null, "volumes": null, "mainPicture": null,
          "sypnosis": null, "background": null, "url": null
        }
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try! decoder.decode(Manga.self, from: Data(json.utf8))
    }
}

extension CollectionEntry {
    static func sample(mangaID: Int = 1, title: String = "Sample Manga", volumesOwned: [Int] = [1, 2, 3], readingVolume: Int? = 2, completeCollection: Bool = false) -> CollectionEntry {
        let json = """
        {
          "id": "00000000-0000-0000-0000-000000000001",
          "manga": {
            "id": \(mangaID), "title": "\(title)", "titleEnglish": null, "titleJapanese": null,
            "authors": [], "genres": [], "themes": [], "demographics": [],
            "startDate": null, "endDate": null, "score": null, "status": "finished",
            "chapters": null, "volumes": null, "mainPicture": null, "sypnosis": null,
            "background": null, "url": null
          },
          "completeCollection": \(completeCollection),
          "volumesOwned": \(volumesOwned),
          "readingVolume": \(readingVolume.map { String($0) } ?? "null")
        }
        """
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try! decoder.decode(CollectionEntry.self, from: Data(json.utf8))
    }
}

final class FakeMangaService: MangaServicing {
    var mangasToReturn: [Manga] = []
    var totalToReturn = 0
    var genresToReturn: [String] = []
    var themesToReturn: [String] = []
    var demographicsToReturn: [String] = []
    var errorToThrow: Error?

    private(set) var totalFetchCalls = 0
    private(set) var lastCategory: MangaCategory?
    private(set) var lastSearchText: String?
    private(set) var lastCustomSearch: CustomSearch?
    private(set) var lastAuthorID: UUID?

    private func response(page: Int, per: Int) throws -> PagedResponse<Manga> {
        totalFetchCalls += 1
        if let errorToThrow { throw errorToThrow }
        return PagedResponse(items: mangasToReturn, metadata: Metadata(total: totalToReturn, page: page, per: per))
    }

    func fetchMangas(page: Int, per: Int) async throws -> PagedResponse<Manga> {
        try response(page: page, per: per)
    }
    func fetchGenres() async throws -> [String] { genresToReturn }
    func fetchThemes() async throws -> [String] { themesToReturn }
    func fetchDemographics() async throws -> [String] { demographicsToReturn }
    func fetchMangas(filteredBy category: MangaCategory, page: Int, per: Int) async throws -> PagedResponse<Manga> {
        lastCategory = category
        return try response(page: page, per: per)
    }
    func searchMangas(containing text: String, page: Int, per: Int) async throws -> PagedResponse<Manga> {
        lastSearchText = text
        return try response(page: page, per: per)
    }
    func searchMangas(customSearch: CustomSearch, page: Int, per: Int) async throws -> PagedResponse<Manga> {
        lastCustomSearch = customSearch
        return try response(page: page, per: per)
    }
    func fetchMangas(byAuthor authorID: UUID, page: Int, per: Int) async throws -> PagedResponse<Manga> {
        lastAuthorID = authorID
        return try response(page: page, per: per)
    }
}

final class FakeAccountService: AccountServicing {
    var tokenToReturn = "fake-token"
    var errorToThrow: Error?
    private(set) var registeredCredentials: UserCredentials?
    private(set) var loggedInCredentials: UserCredentials?
    private(set) var renewedToken: String?

    func register(_ credentials: UserCredentials) async throws {
        registeredCredentials = credentials
        if let errorToThrow { throw errorToThrow }
    }
    func login(_ credentials: UserCredentials) async throws -> String {
        loggedInCredentials = credentials
        if let errorToThrow { throw errorToThrow }
        return tokenToReturn
    }
    func renewToken(_ token: String) async throws -> String {
        renewedToken = token
        if let errorToThrow { throw errorToThrow }
        return tokenToReturn
    }
}

final class FakeCollectionService: CollectionServicing {
    var entriesToReturn: [CollectionEntry] = []
    var errorToThrow: Error?
    private(set) var addedRequest: UserMangaCollectionRequest?
    private(set) var removedMangaID: Int?

    func addOrUpdate(_ request: UserMangaCollectionRequest, token: String) async throws {
        addedRequest = request
        if let errorToThrow { throw errorToThrow }
    }
    func fetchCollection(token: String) async throws -> [CollectionEntry] {
        if let errorToThrow { throw errorToThrow }
        return entriesToReturn
    }
    func remove(mangaID: Int, token: String) async throws {
        removedMangaID = mangaID
        if let errorToThrow { throw errorToThrow }
    }
}

final class FakeTokenStore: TokenStoring {
    var storedToken: String?
    func save(_ token: String) { storedToken = token }
    func load() -> String? { storedToken }
    func delete() { storedToken = nil }
}
