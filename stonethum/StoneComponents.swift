import SwiftUI
import Combine

struct StonePrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(StoneTheme.fontBody(16))
                .foregroundColor(StoneTheme.textPrimary)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(StoneTheme.accent)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(StoneTheme.borderSoft, lineWidth: 1)
                        .opacity(0.55)
                )
                .shadow(color: StoneTheme.shadow.opacity(0.7), radius: 10, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StoneSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(StoneTheme.fontBody(16))
                .foregroundColor(StoneTheme.textPrimary.opacity(0.92))
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(StoneTheme.surfaceStrong)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(StoneTheme.borderSoft, lineWidth: 1)
                )
                .shadow(color: StoneTheme.shadow.opacity(0.7), radius: 10, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StoneIconButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(StoneTheme.textPrimary)
                .frame(width: 38, height: 38)
                .background(
                    Circle()
                        .fill(StoneTheme.surfaceStrong.opacity(0.92))
                )
                .overlay(
                    Circle()
                        .stroke(StoneTheme.borderSoft, lineWidth: 1)
                        .opacity(0.7)
                )
                .shadow(color: StoneTheme.shadow.opacity(0.7), radius: 10, x: 0, y: 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StoneCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(StoneTheme.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(StoneTheme.borderSoft, lineWidth: 1)
                    )
            )
            .shadow(color: StoneTheme.shadow.opacity(0.75), radius: 12, x: 0, y: 10)
    }
}

struct StoneDivider: View {
    var body: some View {
        Rectangle()
            .fill(StoneTheme.borderSoft)
            .frame(height: 1)
            .opacity(0.55)
    }
}

struct StonePill: View {
    let title: String

    var body: some View {
        Text(title)
            .font(StoneTheme.fontBody(13))
            .foregroundColor(StoneTheme.textPrimary.opacity(0.9))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule(style: .continuous)
                    .fill(StoneTheme.surfaceStrong)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(StoneTheme.borderSoft, lineWidth: 1)
                    .opacity(0.7)
            )
    }
}
