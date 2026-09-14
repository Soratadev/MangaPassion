//
//  AccountServicing.swift
//  MangaPassion
//
import Foundation

protocol AccountServicing {
    func register(_ credentials: UserCredentials) async throws
    func login(_ credentials: UserCredentials) async throws -> String
    func renewToken(_ token: String) async throws -> String
}

extension AccountService: AccountServicing {}
