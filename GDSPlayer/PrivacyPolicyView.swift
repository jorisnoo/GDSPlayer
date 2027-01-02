#if APP_STORE
import SwiftUI

/// Read the same policy as the store listing, even without a connection.
struct PrivacyPolicyView: View {
    let policy: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(policy.split(separator: "\n"), id: \.self) { paragraph in
                    if paragraph.hasPrefix("# ") {
                        Text(paragraph.dropFirst(2)).font(.title.bold())
                    } else if paragraph.hasPrefix("## ") {
                        Text(paragraph.dropFirst(3)).font(.headline).padding(.top, 6)
                    } else if paragraph.hasPrefix("- ") {
                        Text("• \(paragraph.dropFirst(2))")
                    } else {
                        Text(LocalizedStringKey(String(paragraph)))
                    }
                }
            }
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .frame(minWidth: 400, idealWidth: 560, minHeight: 340, idealHeight: 600)
    }
}
#endif
