//
//  CollectionViewModel.swift
//  MangaPassion
//
//  Created by Alejandro Ortega García on 08/09/2026.
//
import Foundation

@Observable
final class CollectionViewModel {
    private(set) var entries: [CollectionEntry] = []
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    var errorMessage: String?

    private let service: CollectionServicing
    private var loadGeneration = 0

    init(service: CollectionServicing = CollectionService()) {
        self.service = service
    }

    func entry(forMangaID mangaID: Int) -> CollectionEntry? {
        entries.first { $0.manga.id == mangaID }
    }

    // Sin una carga correcta no sabemos qué hay en el servidor, y guardar podría sobrescribirlo
    var canSave: Bool { hasLoaded && !isLoading }

    func loadCollection(token: String) async {
        loadGeneration += 1
        let generation = loadGeneration
        isLoading = true
        errorMessage = nil
        do {
            let fetched = try await service.fetchCollection(token: token)
            guard generation == loadGeneration else { return }
            entries = fetched
            hasLoaded = true
        } catch {
            guard generation == loadGeneration else { return }
            errorMessage = message(for: error)
        }
        isLoading = false
    }

    func save(_ request: UserMangaCollectionRequest, token: String) async {
        errorMessage = nil
        do {
            try await service.addOrUpdate(request, token: token)
            await loadCollection(token: token)
        } catch {
            errorMessage = message(for: error)
        }
    }

    func remove(mangaID: Int, token: String) async {
        errorMessage = nil
        do {
            try await service.remove(mangaID: mangaID, token: token)
            entries.removeAll { $0.manga.id == mangaID }
        } catch {
            errorMessage = message(for: error)
        }
    }

    func clear() {
        loadGeneration += 1
        entries = []
        hasLoaded = false
        isLoading = false
        errorMessage = nil
    }

    private func message(for error: Error) -> String {
        if case APIError.httpError(_, let reason) = error, let reason {
            return reason
        }
        return "Something went wrong. Please try again."
    }
}
