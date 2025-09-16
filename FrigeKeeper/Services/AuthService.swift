//
//  AuthService.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import Foundation

// 面向协议，便于切换为 Firebase/自建后端
protocol AuthServicing {
    func signIn(email: String, password: String) async throws -> AuthSession
}

struct AuthSession: Sendable {
    let userId: String
    let email: String
    let token: String   // 真实项目里可存 Keychain
}

// 一个可直接跑的 Mock 实现（2 秒后成功/失败）
final class MockAuthService: AuthServicing {
    enum AuthError: LocalizedError {
        case invalidCredentials
        case network

        var errorDescription: String? {
            switch self {
            case .invalidCredentials: return "邮箱或密码不正确"
            case .network: return "网络异常，请稍后重试"
            }
        }
    }

    func signIn(email: String, password: String) async throws -> AuthSession {
        try await Task.sleep(nanoseconds: 2_000_000_000) // 模拟网络
        // 超简逻辑：密码不是 "123456" 就报错
        guard password == "123456" else { throw AuthError.invalidCredentials }
        return AuthSession(userId: UUID().uuidString, email: email, token: "mock-token-\(UUID().uuidString)")
    }
}

