import SwiftUI

struct ThemePickerView: View {
    @EnvironmentObject var themeStore: ThemeStore
    @Environment(\.dismiss) private var dismiss

    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 14)]

    var body: some View {
        let theme = themeStore.theme
        ScrollView {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(ThemeCatalog.all) { t in
                    Button {
                        themeStore.selectedID = t.id
                    } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(LinearGradient(colors: [t.bgTop, t.bgBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(height: 72)
                                .overlay(
                                    Circle()
                                        .fill(t.accent)
                                        .frame(width: 28, height: 28)
                                        .padding(14),
                                    alignment: .topTrailing
                                )
                            Text(t.name)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(theme.primary)
                            Text(t.slogan)
                                .font(.system(size: 11))
                                .foregroundColor(theme.secondary)
                        }
                        .padding(14)
                        .background(t.card)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(themeStore.selectedID == t.id ? t.accent : Color.clear, lineWidth: 2)
                        )
                    }
                }
            }
            .padding(20)
        }
        .navigationTitle("选择主题")
        .toolbar {
            Button("完成") { dismiss() }
        }
    }
}
