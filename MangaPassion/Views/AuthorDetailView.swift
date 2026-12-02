//
//  AuthorDetailView.swift
//  MangaPassion
//
import SwiftUI

struct AuthorDetailView: View {
    let author: Author
    @State private var viewModel: AuthorDetailViewModel

    init(author: Author) {
        self.author = author
        _viewModel = State(initialValue: AuthorDetailViewModel(authorID: author.id))
    }

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.mangas.isEmpty {
                ProgressView()
            } else if let message = viewModel.errorMessage, viewModel.mangas.isEmpty {
                ErrorStateView(message: message) {
                    await viewModel.loadFirstPage()
                }
            } else if viewModel.mangas.isEmpty {
                ContentUnavailableView("No other works found", systemImage: "book.closed")
            } else {
                List {
                    ForEach(viewModel.mangas) { manga in
                        NavigationLink(value: manga) {
                            MangaRow(manga: manga)
                        }
                        .task { await viewModel.loadNextPageIfNeeded(currentItem: manga) }
                    }
                    if let message = viewModel.errorMessage {
                        PageRetryRow(message: message) {
                            await viewModel.retryPage()
                        }
                    }
                }
            }
        }
        .navigationTitle("\(author.firstName) \(author.lastName)")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if viewModel.mangas.isEmpty {
                await viewModel.loadFirstPage()
            }
        }
    }
}
