//
//  AdvancedSearchViewModel.swift
//  MangaPassion
//
//  Created by Alejandro Ortega García on 07/09/2026.
//
import Foundation

@Observable
final class AdvancedSearchViewModel {
    var title = ""
    var authorFirstName = ""
    var authorLastName = ""
    var selectedGenres: Set<String> = []
    var selectedThemes: Set<String> = []
    var selectedDemographics: Set<String> = []
    var matchAnywhereInText = true

    private(set) var hasSearched = false

    private let service: MangaServicing
    private let perPage = 20
    private let pager = MangaPager(failureMessage: String(
        localized: "The search could not be completed.",
        comment: "Error shown when the advanced search fails."
    ))

    init(service: MangaServicing = MangaService()) {
        self.service = service
    }

    var results: [Manga] { pager.mangas }
    var isLoading: Bool { pager.isLoading }
    var errorMessage: String? { pager.errorMessage }
    var canLoadMore: Bool { pager.canLoadMore }

    private var currentSearch: CustomSearch {
        CustomSearch(
            searchTitle: title.isEmpty ? nil : title,
            searchAuthorFirstName: authorFirstName.isEmpty ? nil : authorFirstName,
            searchAuthorLastName: authorLastName.isEmpty ? nil : authorLastName,
            searchGenres: selectedGenres.isEmpty ? nil : Array(selectedGenres),
            searchThemes: selectedThemes.isEmpty ? nil : Array(selectedThemes),
            searchDemographics: selectedDemographics.isEmpty ? nil : Array(selectedDemographics),
            searchContains: matchAnywhereInText
        )
    }

    func search() async {
        hasSearched = true
        let service = service
        let query = currentSearch
        let perPage = perPage
        await pager.restart { page in
            try await service.searchMangas(customSearch: query, page: page, per: perPage)
        }
    }

    func loadNextPageIfNeeded(currentItem manga: Manga) async {
        await pager.loadNextPageIfNeeded(after: manga)
    }

    func retryPage() async {
        await pager.loadNextPage()
    }
}
