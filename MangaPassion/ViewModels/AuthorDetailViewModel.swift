//
//  AuthorDetailViewModel.swift
//  MangaPassion
//
import Foundation

@Observable
final class AuthorDetailViewModel {
    private(set) var mangas: [Manga] = []
    private(set) var isLoading = false
    var errorMessage: String?

    private let service: MangaServicing
    private let authorID: UUID
    private var currentPage = 1
    private let perPage = 20
    private var total = 0

    init(authorID: UUID, service: MangaServicing = MangaService()) {
        self.authorID = authorID
        self.service = service
    }

    var canLoadMore: Bool { mangas.count < total }

    func loadFirstPage() async {
        currentPage = 1
        mangas = []
        await loadCurrentPage()
    }

    func loadNextPageIfNeeded(currentItem manga: Manga) async {
        guard manga == mangas.last, canLoadMore, !isLoading else { return }
        currentPage += 1
        await loadCurrentPage()
    }

    private func loadCurrentPage() async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await service.fetchMangas(byAuthor: authorID, page: currentPage, per: perPage)
            mangas.append(contentsOf: response.items)
            total = response.metadata.total
        } catch {
            errorMessage = "The list of manga could not be loaded."
        }
        isLoading = false
    }
}
