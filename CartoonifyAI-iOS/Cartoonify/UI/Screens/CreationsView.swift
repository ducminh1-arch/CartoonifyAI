import SwiftUI
import CartoonifyCore

public struct CreationsView: View {
    @ObservedObject public var viewModel: StudioViewModel
    @State private var selectedCreation: CreationItem?
    @State private var pendingDeleteCreation: CreationItem?

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private static let shortDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MMM d, HH:mm"
        return df
    }()

    public init(viewModel: StudioViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("My Creations")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("\(viewModel.creations.count) cartoonized portraits saved locally")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    Spacer()

                    if !viewModel.creations.isEmpty {
                        Button {
                            viewModel.activeTab = .studio
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                Text("New")
                            }
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AppTheme.bgPrimary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(AppTheme.cyanBlueGradient)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                if viewModel.creations.isEmpty {
                    emptyStateView
                        .padding(.horizontal, 16)
                } else {
                    LazyVGrid(columns: gridColumns, spacing: 12) {
                        ForEach(viewModel.creations) { item in
                            creationGridCard(item)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
        }
        .sheet(item: $selectedCreation) { item in
            CreationDetailSheet(
                item: item,
                resultImage: viewModel.loadResultImage(for: item),
                originalImage: viewModel.loadOriginalImage(for: item),
                onShare: { img in
                    viewModel.prepareShare(image: img)
                },
                onSaveToPhotos: {
                    viewModel.saveCreationToPhotos(item)
                },
                onReeditInStudio: {
                    selectedCreation = nil
                    viewModel.loadCreationIntoStudio(item)
                },
                onDelete: {
                    selectedCreation = nil
                    viewModel.deleteCreation(id: item.id)
                }
            )
        }
        .sheet(isPresented: $viewModel.isSharePresented) {
            if let shareImg = viewModel.shareImage {
                ShareSheet(activityItems: [shareImg])
            }
        }
        .alert(
            "Delete Creation?",
            isPresented: Binding(
                get: { pendingDeleteCreation != nil },
                set: { if !$0 { pendingDeleteCreation = nil } }
            )
        ) {
            Button("Delete", role: .destructive) {
                if let target = pendingDeleteCreation {
                    viewModel.deleteCreation(id: target.id)
                    pendingDeleteCreation = nil
                }
            }
            Button("Cancel", role: .cancel) {
                pendingDeleteCreation = nil
            }
        } message: {
            Text("This will permanently remove the saved portrait from your local Creations library.")
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.accentCyan.opacity(0.12))
                    .frame(width: 68, height: 68)
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundColor(AppTheme.accentCyan)
            }

            Text("No Creations Yet")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)

            Text("Go to Studio, transform a portrait into Anime or Caricature, and tap \"Save to Photo Library\"!")
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)

            Button {
                viewModel.activeTab = .studio
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "wand.and.stars")
                    Text("Open Studio")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(AppTheme.bgPrimary)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(AppTheme.cyanBlueGradient)
                .clipShape(Capsule())
                .shadow(color: AppTheme.accentCyan.opacity(0.35), radius: 10, x: 0, y: 3)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 52)
        .padding(.horizontal, 16)
        .background(AppTheme.bgGlass)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AppTheme.borderGlass, style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
        )
    }

    @ViewBuilder
    private func creationGridCard(_ item: CreationItem) -> some View {
        let styleName = Styles.find(id: item.styleId)?.name ?? item.styleId.capitalized
        let dateText = Self.shortDateFormatter.string(from: item.createdAt)

        ZStack(alignment: .bottom) {
            if let img = viewModel.loadResultImage(for: item) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 210)
                    .clipped()
            } else {
                AppTheme.bgTertiary.frame(height: 210)
            }

            LinearGradient(
                colors: [.clear, Color.black.opacity(0.88)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(styleName)
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundColor(AppTheme.accentCyan)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.black.opacity(0.58))
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .lineLimit(1)

                HStack {
                    Text(dateText)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(AppTheme.textSecondary)
                    Spacer()
                    Button {
                        pendingDeleteCreation = item
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(hex: 0xFF4E50))
                            .frame(width: 26, height: 26)
                            .background(Color(hex: 0xFF3B30, alpha: 0.25))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Delete creation")
                }
            }
            .padding(10)
        }
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.borderGlass, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            selectedCreation = item
        }
    }
}

// MARK: - Full-Screen Preview & Actions Sheet

private struct CreationDetailSheet: View {
    let item: CreationItem
    let resultImage: UIImage?
    let originalImage: UIImage?
    let onShare: (UIImage) -> Void
    let onSaveToPhotos: () -> Void
    let onReeditInStudio: () -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showOriginal: Bool = false
    @State private var showDeleteConfirm: Bool = false
    @State private var isShareSheetOpen: Bool = false

    private static let fullDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short
        return df
    }()

    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Styles.find(id: item.styleId)?.name ?? item.styleId.capitalized)
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .foregroundColor(AppTheme.accentCyan)
                        Text(Self.fullDateFormatter.string(from: item.createdAt))
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textSecondary)
                    }

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 34, height: 34)
                            .background(Color.white.opacity(0.12))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close preview")
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)

                // Image Preview
                ZStack(alignment: .topTrailing) {
                    if let displayImg = (showOriginal ? originalImage : resultImage) ?? resultImage {
                        Image(uiImage: displayImg)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    } else {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(AppTheme.bgTertiary)
                            .overlay(
                                Text("Preview Unavailable")
                                    .foregroundColor(AppTheme.textSecondary)
                            )
                    }

                    if originalImage != nil {
                        Button {
                            showOriginal.toggle()
                        } label: {
                            Text(showOriginal ? "ORIGINAL" : "CARTOON")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(showOriginal ? .white : AppTheme.bgPrimary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(showOriginal ? Color.black.opacity(0.75) : AppTheme.accentCyan)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(12)
                        .accessibilityLabel("Toggle original and cartoon view")
                    }
                }
                .padding(.horizontal, 16)

                // Background tag info
                if let bg = BackgroundTemplates.find(id: item.backgroundTemplate), bg.id != "none" {
                    HStack(spacing: 6) {
                        Image(systemName: "photo.stack")
                            .foregroundColor(AppTheme.accentNeonGreen)
                        Text("Background: \(bg.name)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }

                // Action Buttons
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        Button {
                            if resultImage != nil {
                                isShareSheetOpen = true
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share")
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(AppTheme.shareGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(resultImage == nil)

                        Button {
                            onSaveToPhotos()
                            dismiss()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.down.to.line")
                                Text("Save to Photos")
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(AppTheme.bgPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(AppTheme.cyanBlueGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(spacing: 10) {
                        Button {
                            onReeditInStudio()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "slider.horizontal.3")
                                Text("Re-edit in Studio")
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(AppTheme.bgTertiary)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(AppTheme.borderGlassBright, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            showDeleteConfirm = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "trash")
                                Text("Delete")
                            }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color(hex: 0xFF4E50))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 13)
                            .background(Color(hex: 0xFF4E50, alpha: 0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color(hex: 0xFF4E50, alpha: 0.35), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 18)
            }
        }
        .sheet(isPresented: $isShareSheetOpen) {
            if let img = resultImage {
                ShareSheet(activityItems: [img])
            }
        }
        .alert("Delete Creation?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                onDelete()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the saved image and metadata from your device.")
        }
    }
}
