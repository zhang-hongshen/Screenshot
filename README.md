# Screenshot

Native macOS screenshot utility with scrolling capture, PaperKit markup, Vision OCR and image collage.

## Features

- Capture a window or a selected region across displays.
- Annotate in place with PaperKit drawing, shapes and text, plus mosaic and text-erasing brushes.
- Stitch scrolling content vertically and horizontally, including multiple scroll areas.
- Extract text with Vision OCR and copy it to the clipboard.
- Rub over text with the eraser to remove it locally, with background repair and undo/redo in both markup editors.
- Combine captures into an image collage, then copy, save or share the result.
- Configure global shortcuts and reopen the latest capture from the menu bar.

## Requirements

- macOS 26 or later.

## Installation

1. **Download from GitHub Releases**

   Download the DMG from [GitHub Releases](https://github.com/zhang-hongshen/Screenshot/releases), open it, and move Screenshot to Applications. For an ad-hoc signed build, macOS may require approval in System Settings → Privacy & Security.

2. **Install via curl**

   ```bash
   curl -fsSL https://raw.githubusercontent.com/zhang-hongshen/Screenshot/master/install.sh | sh
   ```

## Permissions and automatic scrolling

Capture requires Screen Recording permission. Automatic scrolling additionally requires Accessibility permission and a build with App Sandbox disabled; the current project enables App Sandbox. Manual scrolling capture remains available.

## License

See [LICENSE](LICENSE).
