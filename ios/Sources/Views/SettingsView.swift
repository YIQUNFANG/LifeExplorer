import SwiftUI
import StoreKit

struct SettingsView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.requestReview) private var requestReview
    @State private var legal: LegalDocument?
    @State private var confirmErase = false
    @AppStorage(SoundPlayer.enabledKey) private var soundEnabled = true

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                List {
                    Section {
                        row("版本", value: "\(AppInfo.version) (\(AppInfo.build))")
                    } header: { Text("关于") }

                    Section {
                        Button("隐私政策") { legal = .privacy }
                        Button("使用条款") { legal = .terms }
                    } header: { Text("法律") }

                    Section {
                        if let url = AppInfo.feedbackURL {
                            Link("联系开发者", destination: url)
                        }
                        Button("给我们评分") { requestReview() }
                    } header: { Text("支持") }

                    Section {
                        Toggle("音效", isOn: $soundEnabled)
                    } header: { Text("偏好") } footer: {
                        Text("手机开启静音模式时，音效不会播放。")
                    }

                    Section {
                        Button("清除所有数据", role: .destructive) { confirmErase = true }
                    } header: { Text("数据") } footer: {
                        Text("所有记录只保存在这台手机上。清除后无法恢复。")
                    }
                }
                .scrollContentBackground(.hidden)
                .listRowBackground(Color.white.opacity(0.06))
                .tint(.gold)
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(item: $legal) { LegalView(document: $0) }
        .confirmationDialog("清除所有数据？", isPresented: $confirmErase, titleVisibility: .visible) {
            Button("清除", role: .destructive) { store.eraseAllData() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("已领取的牌、陈列盒、照片和文字都会被删除。")
        }
    }

    private func row(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(Color.dim)
        }
    }
}

struct LegalView: View {
    let document: LegalDocument
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(document.text.components(separatedBy: "\n").enumerated()), id: \.offset) { _, line in
                        render(line)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color.night.ignoresSafeArea())
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() }.tint(.gold) }
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func render(_ line: String) -> some View {
        if line.hasPrefix("# ") {
            Text(line.dropFirst(2)).font(.title2.bold())
        } else if line.hasPrefix("## ") {
            Text(line.dropFirst(3)).font(.headline).padding(.top, 8)
        } else if line.hasPrefix("- ") {
            HStack(alignment: .top, spacing: 8) {
                Text("•")
                Text(markdown(String(line.dropFirst(2))))
            }
            .font(.callout)
        } else if line.trimmingCharacters(in: .whitespaces).isEmpty {
            EmptyView()
        } else {
            Text(markdown(line)).font(.callout).foregroundStyle(Color.white.opacity(0.85))
        }
    }

    private func markdown(_ text: String) -> AttributedString {
        (try? AttributedString(markdown: text)) ?? AttributedString(text)
    }
}
