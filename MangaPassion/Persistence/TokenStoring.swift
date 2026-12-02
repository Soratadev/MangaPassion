//
//  TokenStoring.swift
//  MangaPassion
//
import Foundation

protocol TokenStoring {
    func save(_ token: String) throws
    func load() -> String?
    func delete() throws
}

extension KeychainTokenStore: TokenStoring {}
