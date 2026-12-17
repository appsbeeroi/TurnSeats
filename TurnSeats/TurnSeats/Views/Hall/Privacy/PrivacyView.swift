import SwiftUI

struct PrivacyView: View {
    @State private var viewModel = PrivacyViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
            page
        }
        .screenBackground(.backgroundSheet)
        .onAppear(perform: viewModel.open)
    }

    private var header: some View {
        HStack(spacing: 14) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
            }
            .buttonStyle(OrbButtonStyle(size: 42))
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.host)
                    .eyebrow(.spruce)
                Text("Privacy Policy")
                    .font(.display(26))
                    .foregroundStyle(Color.cream)
            }
            Spacer(minLength: 0)
            Button(action: viewModel.reload) {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(OrbButtonStyle(tint: .spruce, size: 42))
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    private var page: some View {
        ZStack {
            ToastPane(glass: viewModel.glass)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(Color.cream.opacity(0.12), lineWidth: 1)
                }
                .opacity(viewModel.hasFailed ? 0 : 1)
            if viewModel.isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(Color.cream)
                    .controlSize(.large)
            }
            if viewModel.hasFailed {
                failure
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var failure: some View {
        VStack(spacing: 16) {
            EmptyStateView(illustration: .emptyLedger, title: "The page did not open", message: "Check the connection and try again. Nothing in the game needs the network.")
            Button("Try again", action: viewModel.reload)
                .buttonStyle(LanternButtonStyle(tint: .spruce, deep: Color.spruce.opacity(0.7), ink: .nightDeep))
                .padding(.horizontal, 30)
        }
    }
}
