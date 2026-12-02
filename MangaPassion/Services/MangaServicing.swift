//
//  MangaServicing.swift
//  MangaPassion
//
import Foundation

@MainActor
protocol MangaServicing: Sendable {
    func fetchMangas(page: Int, per: Int) async throws -> PagedResponse<Manga>
    func fetchGenres() async throws -> [String]
    func fetchThemes() async throws -> [String]
    func fetchDemographics() async throws -> [String]
    func fetchMangas(filteredBy category: MangaCategory, page: Int, per: Int) async throws -> PagedResponse<Manga>
    func searchMangas(containing text: String, page: Int, per: Int) async throws -> PagedResponse<Manga>
    func searchMangas(customSearch: CustomSearch, page: Int, per: Int) async throws -> PagedResponse<Manga>
    func fetchMangas(byAuthor authorID: UUID, page: Int, per: Int) async throws -> PagedResponse<Manga>
}

extension MangaService: MangaServicing {}
