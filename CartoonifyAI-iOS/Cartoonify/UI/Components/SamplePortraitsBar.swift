import SwiftUI

public struct SamplePortraitsBar: View {
    public let selectedPortraitId: String?
    public let selectedPortraitTitle: String
    public let onSelectSample: (SamplePortrait) -> Void

    public init(
        selectedPortraitId: String?,
        selectedPortraitTitle: String,
        onSelectSample: @escaping (SamplePortrait) -> Void
    ) {
        self.selectedPortraitId = selectedPortraitId
        self.selectedPortraitTitle = selectedPortraitTitle
        self.onSelectSample = onSelectSample
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("TRY DEMO PORTRAITS")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(AppTheme.textMuted)
                Spacer()
                Text(selectedPortraitTitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(SamplePortraits.all) { sample in
                        let isSelected = selectedPortraitId == sample.id
                        Button {
                            onSelectSample(sample)
                        } label: {
                            ZStack(alignment: .bottom) {
                                if let image = ImageUtils.loadSampleImage(fileName: sample.imageFileName) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 64, height: 64)
                                        .clipped()
                                } else {
                                    AppTheme.bgTertiary
                                        .frame(width: 64, height: 64)
                                }

                                if isSelected {
                                    Text("ACTIVE")
                                        .font(.system(size: 8, weight: .black))
                                        .foregroundColor(AppTheme.bgPrimary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 2)
                                        .background(AppTheme.accentCyan.opacity(0.9))
                                }
                            }
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(
                                        isSelected ? AppTheme.accentCyan : AppTheme.borderGlass,
                                        lineWidth: isSelected ? 2 : 1
                                    )
                            )
                            .shadow(color: isSelected ? AppTheme.accentCyan.opacity(0.5) : .clear, radius: 8, x: 0, y: 0)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 2)
            }
        }
    }
}
