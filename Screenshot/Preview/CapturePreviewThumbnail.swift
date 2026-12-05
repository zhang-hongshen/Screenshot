import SwiftUI

/// One screenshot in the floating preview, with pin and close buttons that appear on hover.
struct CapturePreviewThumbnail: View {
    let image: NSImage
    let open: () -> Void
    let pin: () -> Void
    let close: () -> Void

    @State private var isHovering = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .onTapGesture(perform: open)

            if isHovering {
                HStack(spacing: 6) {
                    Button("Pin", systemImage: "pin.circle.fill", action: pin)
                        .help("Pin")
                    Button("Close", systemImage: "xmark.circle.fill", action: close)
                        .help("Close")
                }
                .buttonStyle(.plain)
                .labelStyle(.iconOnly)
                .font(.title3)
                .symbolRenderingMode(.palette)
                .foregroundStyle(.white, .black.opacity(0.65))
                .padding(8)
                .transition(.opacity)
            }
        }
        .onHover { isHovering = $0 }
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(.white.opacity(0.25))
        }
        .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
        .contextMenu {
            Button("Pin", systemImage: "pin", action: pin)
        }
    }
}
