import Foundation

@Observable
final class MangaPager {
    typealias PageRequest = (Int) async throws -> PagedResponse<Manga>

    private(set) var mangas: [Manga] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var wasInterrupted = false

    private let failureMessage: String
    private var request: PageRequest?
    private var generation = 0
    private var nextPage = 1
    private var total = 0

    init(failureMessage: String) {
        self.failureMessage = failureMessage
    }

    var canLoadMore: Bool { mangas.count < total }

    func restart(with request: @escaping PageRequest) async {
        generation += 1
        self.request = request
        mangas = []
        total = 0
        nextPage = 1
        isLoading = false
        await loadNextPage()
    }

    func loadNextPageIfNeeded(after manga: Manga) async {
        guard manga == mangas.last, canLoadMore else { return }
        await loadNextPage()
    }

    // La página solo avanza cuando llega bien, así que reintentar pide la misma
    func loadNextPage() async {
        guard !isLoading, let request else { return }
        let requestGeneration = generation
        let page = nextPage
        isLoading = true
        errorMessage = nil
        wasInterrupted = false
        do {
            let response = try await request(page)
            // Una respuesta de una consulta anterior no puede tocar la lista actual
            guard requestGeneration == generation else { return }
            mangas.append(contentsOf: response.items)
            total = response.metadata.total
            nextPage = page + 1
        } catch {
            guard requestGeneration == generation else { return }
            if Task.isCancelled {
                wasInterrupted = true
            } else {
                errorMessage = failureMessage
            }
        }
        isLoading = false
    }
}
