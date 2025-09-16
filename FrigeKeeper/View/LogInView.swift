//
//  LogInView.swift
//  FrigeKeeper
//
//  Created by 岛潮月 on 2025-09-15.
//

import SwiftUI

struct LogInView: View {
    @EnvironmentObject var authVM: AuthViewModel   // 用这一份就够了

    var body: some View {
        ZStack {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("欢迎回来 👋").font(.largeTitle).bold()
                    Text("使用邮箱登录以同步你的冰箱清单")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // 📌 邮箱输入
                TextField("邮箱", text: $authVM.email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(alignment: .trailing) {
                        if !authVM.email.isEmpty {
                            Image(systemName: authVM.isEmailValid ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundStyle(authVM.isEmailValid ? .green : .red)
                                .padding(.trailing, 10)
                        }
                    }

                // 📌 密码输入
                SecureField("密码（示例：123456）", text: $authVM.password)
                    .textContentType(.password)
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))

                // 错误提示
                if let msg = authVM.errorMessage {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text(msg)
                    }
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity)
                    .onTapGesture { authVM.clearError() }
                }

                // 登录按钮
                Button(action: authVM.signIn) {
                    HStack {
                        Text("登录").bold()
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!authVM.canSubmit)
                .opacity(authVM.canSubmit ? 1.0 : 0.6)

                Spacer()

                Text("登录即表示同意我们的服务条款与隐私政策")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(24)

            // 加载蒙层
            if authVM.isLoading {
                Color.black.opacity(0.2).ignoresSafeArea()
                ProgressView("正在登录…")
                    .padding(20)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .animation(.snappy, value: authVM.isLoading)
        .animation(.snappy, value: authVM.errorMessage)
    }
}

#Preview {
    LogInView()
        .environmentObject(AuthViewModel(service: MockAuthService())) // 预览也要注入
}
