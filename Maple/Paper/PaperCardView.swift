import AppKit
import SwiftUI

/// Displays the screenshot and editable note surfaces of a Pin.
struct PaperCardView: View {
    @Bindable var paper: PinnedPaper
    weak var window: PaperWindow?
    let manager: PaperManager

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isNoteFocused: Bool
    @State private var isHovering = false

    var body: some View {
        ZStack {
            screenshot
                .modifier(PaperFlip(angle: flipAngle, isBack: false))
                .accessibilityHidden(paper.isShowingNote)
                .allowsHitTesting(!paper.isShowingNote)

            note
                .modifier(PaperFlip(angle: flipAngle, isBack: true))
                .accessibilityHidden(!paper.isShowingNote)
                .allowsHitTesting(paper.isShowingNote)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.36), value: paper.isShowingNote)
        .overlay(alignment: .top) {
            PaperHoverControls(paper: paper, window: window, manager: manager)
                .padding(8)
                .opacity(isHovering ? 1 : 0)
                .allowsHitTesting(isHovering)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.15), value: isHovering)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .contentShape(.rect)
        .onHover { isHovering = $0 }
        .ignoresSafeArea()
        .allowsWindowActivationEvents()
        .onChange(of: paper.isShowingNote) { _, isShowingNote in
            isNoteFocused = isShowingNote
        }
    }

    private var flipAngle: Double { paper.isShowingNote ? 180 : 0 }
    private var surface: Color { Color(nsColor: .windowBackgroundColor) }

    private var screenshot: some View {
        Image(nsImage: paper.image)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(surface)
            .compositingGroup()
            .opacity(paper.opacity)
            .contentShape(.rect)
            .gesture(WindowDragGesture())
            .accessibilityHidden(true)
    }

    private var note: some View {
        TextEditor(text: $paper.note)
            .accessibilityLabel("Pin note")
            .scrollContentBackground(.hidden)
            .focused($isNoteFocused)
            .simultaneousGesture(TapGesture().onEnded {
                window?.makeKey()
                isNoteFocused = true
            })
            .padding([.horizontal, .bottom], 10)
            .padding(.top, 36)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(surface)
            .compositingGroup()
            .opacity(paper.opacity)
            .overlay(alignment: .top) {
                Color.clear
                    .frame(height: 36)
                    .contentShape(.rect)
                    .gesture(WindowDragGesture())
            }
    }
}

/// Turns one face of the card away and hides it when the opposite side is facing forward.
@Animatable
private struct PaperFlip: ViewModifier {
    var angle: Double
    @AnimatableIgnored let isBack: Bool

    func body(content: Content) -> some View {
        let isVisible = (angle >= 90) == isBack
        content
            .opacity(isVisible ? 1 : 0)
            .rotation3DEffect(.degrees(angle - (isBack ? 180 : 0)), axis: (0, 1, 0), perspective: 0.18)
    }
}
