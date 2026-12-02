//
//  AuthorDetailViewModel.swift
//  MangaPassion
//
import Foundation

@Observable
final class AuthorDetailViewModel {
    private let service: MangaServicing
    private let authorID: UUID
    private let perPage = 20
    private let pager = MangaPager(failureMessage: String(
        localized: "The list of manga could not be loaded.",
        comment: "Error shown when the manga list fails to load."
    ))

    init(authorID: UUID, service: MangaServicing = MangaService()) {
        self.authorID = authorID
        self.service = service
    }

    var mangas: [Manga] { pager.mangas }
    var isLoading: Bool { pager.isLoading }
    var errorMessage: String? { pager.errorMessage }
    var canLoadMore: Bool { pager.canLoadMore }

    func loadFirstPage() async {
        let service = service
        let authorID = authorID
        let perPage = perPage
        await pager.restart { page in
            try await service.fetchMangas(byAuthor: authorID, page: page, per: perPage)
        }
    }

    func loadNextPageIfNeeded(currentItem manga: Manga) async {
        await pager.loadNextPageIfNeeded(after: manga)
    }

    func retryPage() async {
        await pager.loadNextPage()
    }
}
