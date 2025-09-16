//
//  AuthViewStore.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import Foundation
import Combine

final class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var session: AuthSession? = nil

    var isSignedIn: Bool { session != nil }
    private let service: AuthServicing

    init(service: AuthServicing) {
        self.service = service
    }

    var isEmailValid: Bool { email.contains("@") && email.contains(".") }
    var isPasswordValid: Bool { password.count >= 6 }
    var canSubmit: Bool { isEmailValid && isPasswordValid && !isLoading }

    func signIn() {
        guard canSubmit else { return }
        isLoading = true
        errorMessage = nil

        Task { [weak self] in
            guard let self else { return }
            do {
                let s = try await service.signIn(email: email.trimmingCharacters(in: .whitespaces),
                                                 password: password)
                await MainActor.run {
                    self.session = s
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = (error as? LocalizedError)?.errorDescription ?? "未知错误"
                    self.isLoading = false
                }
            }
        }
    }

    func clearError() { errorMessage = nil }
    func signOut() {
        session = nil
        email = ""
        password = ""
    }
}
