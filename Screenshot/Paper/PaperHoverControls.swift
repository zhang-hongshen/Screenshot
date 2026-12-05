import SwiftUI

/// Compact controls over the screenshot or note while the pointer is inside the Pin.
struct PaperHoverControls: View {
    @Bindable var paper: PinnedPaper
    weak var window: PaperWindow?
    let manager: PaperManager

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack {
            Button {
                window?.close()
            } label: {
                Label("Close Pin", systemImage: "xmark")
                    .frame(width: 24, height: 24)
                    .contentShape(.circle)
            }
            .background(.regularMaterial, in: Circle())
            .help("Close Pin")

            Spacer(minLength: 8)

            HStack(spacing: 0) {
                Button {
                    window?.flip(animated: !reduceMotion)
                } label: {
                    Label(
                        paper.isShowingNote ? "Show Screenshot" : "Show Note",
                        systemImage: paper.isShowingNote ? "photo" : "note.text"
                    )
                    .frame(width: 24, height: 24)
                    .contentShape(.rect)
                }
                .help(paper.isShowingNote ? "Show screenshot" : "Flip to note")

                pinMenu
            }
            .padding(.horizontal, 2)
            .background(.regularMaterial, in: Capsule())
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.plain)
        .controlSize(.small)
        .font(.system(size: 11, weight: .medium))
    }

    private var pinMenu: some View {
        Menu {
            Picker("Opacity", selection: $paper.opacity) {
                ForEach([25, 40, 55, 70, 85, 100], id: \.self) { percent in
                    Text((Double(percent) / 100).formatted(.percent))
                        .tag(Double(percent) / 100)
                }
            }
            .pickerStyle(.menu)

            Toggle("Include in Combination", isOn: $paper.isSelected)

            if manager.selectedCount > 1 {
                Divider()
                Button("Copy Selected Pins", systemImage: "doc.on.doc") {
                    Task { await manager.combine(saving: false) }
                }
                .disabled(manager.isCombining)
                Button("Export Selected Pins…", systemImage: "square.and.arrow.up") {
                    Task { await manager.combine(saving: true) }
                }
                .disabled(manager.isCombining)
            }
        } label: {
            Label("Pin Options", systemImage: "ellipsis")
                .frame(width: 24, height: 24)
                .contentShape(.rect)
        }
        .menuIndicator(.hidden)
        .menuStyle(.borderlessButton)
        .help("Pin Options")
    }
}
