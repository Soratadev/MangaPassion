//
//  MangaListViewModel.swift
//  MangaPassion
//
//  Created by Alejandro Ortega García on 24/08/2026.
//
import Foundation

@Observable
final class MangaListViewModel {
    enum Source: Equatable {
        case all
        case category(MangaCategory)
        case search(String)
    }

    private(set) var source: Source = .all

    private let service: MangaServicing
    private let perPage = 20
    private let pager = MangaPager(failureMessage: String(
        localized: "The list of manga could not be loaded.",
        comment: "Error shown when the manga list fails to load."
    ))

    init(service: MangaServicing = MangaService()) {
        self.service = service
    }

    var mangas: [Manga] { pager.mangas }
    var isLoading: Bool { pager.isLoading }
    var errorMessage: String? { pager.errorMessage }
    var canLoadMore: Bool { pager.canLoadMore }

    func setSource(_ source: Source) async {
        guard source != self.source || (pager.wasInterrupted && mangas.isEmpty) else { return }
        self.source = source
        await loadFirstPage()
    }

    func loadFirstPage() async {
        let service = service
        let source = source
        let perPage = perPage
        await pager.restart { page in
            switch source {
            case .all:
                try await service.fetchMangas(page: page, per: perPage)
            case .category(let category):
                try await service.fetchMangas(filteredBy: category, page: page, per: perPage)
            case .search(let text):
                try await service.searchMangas(containing: text, page: page, per: perPage)
            }
        }
    }

    func loadNextPageIfNeeded(currentItem manga: Manga) async {
        await pager.loadNextPageIfNeeded(after: manga)
    }

    func retryPage() async {
        await pager.loadNextPage()
    }
}
