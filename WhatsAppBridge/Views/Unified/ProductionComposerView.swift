import SwiftUI
import UIKit

struct ProductionComposerView: View {
    @Binding
    var text: String
    var isSending: Bool = false
    var isRecording: Bool = false

    let replyingTo: Message?

    let onCancelReply: () -> Void
    let onAttachment: () -> Void
    let onCamera: () -> Void
    let onSend: () -> Void
    let onVoice: () -> Void

    @FocusState private var isFocused: Bool

    private var hasText: Bool {
        !text
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
            .isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            if let replyingTo {
                replyPreview(replyingTo)
            }

            HStack(
                alignment: .bottom,
                spacing: 8
            ) {
                Button(action: onAttachment) {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(UltraPalette.accent)
                        .frame(width: 36, height: 36)
                        .background(UltraPalette.accent.opacity(0.1), in: Circle())
                }
                .accessibilityLabel("צירוף")

                HStack(
                    alignment: .bottom,
                    spacing: 8
                ) {
                    TextField(
                        "הודעה",
                        text: $text,
                        axis: .vertical
                    )
                    .lineLimit(1...6)
                    .submitLabel(.send)
                    .onSubmit { if hasText { onSend() } }
                    .font(UltraType.bubble)
                    .focused($isFocused)
                    .foregroundStyle(UltraPalette.ink)
                    .padding(.leading, 4)
                    .padding(.vertical, 9)

                    Button(action: onCamera) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(UltraPalette.accent)
                    }
                    .padding(.trailing, 2)
                    .padding(.bottom, 10)
                    .accessibilityLabel("מצלמה")
                }
                .padding(.horizontal, 10)
                .background(
                    UltraPalette.canvas,
                    in: RoundedRectangle(cornerRadius: UltraRadius.composer, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: UltraRadius.composer, style: .continuous)
                        .stroke(isFocused ? UltraPalette.accent : UltraPalette.hairline, lineWidth: isFocused ? 1.4 : 1)
                }

                Button {
                    UltraHaptic.selection()
                    if isRecording { onVoice() } else if hasText { onSend() } else { onVoice() }
                } label: {
                    ZStack {
                        Circle()
                            .fill(isRecording ? UltraPalette.danger : UltraPalette.accentDeep)
                        Image(systemName: isRecording ? "stop.fill" : hasText ? "arrow.up" : "mic.fill")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Color.white)
                            .contentTransition(.symbolEffect(.replace))
                    }
                    .frame(width: 42, height: 42)
                    .scaleEffect(isSending ? 0.9 : 1)
                }
                .buttonStyle(.plain)
                .disabled(isSending)
                .accessibilityLabel(isRecording ? "סיום הקלטה" : hasText ? "שליחת הודעה" : "התחלת הקלטה")
            }
            .padding(.horizontal, 10)
            .padding(.top, 8)
            .padding(.bottom, 8)
            .animation(UltraMotion.snap, value: hasText)
            .animation(UltraMotion.snap, value: isSending)
            .animation(UltraMotion.snap, value: isRecording)
        }
        .background(WhatsAppVisualDesign.surface)
        .overlay(alignment: .top) {
            Rectangle().fill(WhatsAppVisualDesign.border).frame(height: 0.5)
        }
    }

    private func replyPreview(
        _ message: Message
    ) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(UltraPalette.accent)
                .frame(width: 3)
            VStack(alignment: .leading, spacing: 2) {
                Text(message.fromMe ? "הודעה שלך" : "תגובה")
                    .font(UltraType.meta)
                    .foregroundStyle(UltraPalette.accent)
                Text(message.text.isEmpty ? message.type : message.text)
                    .font(UltraType.preview)
                    .foregroundStyle(UltraPalette.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Button(action: onCancelReply) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(UltraPalette.muted)
            }
            .accessibilityLabel("ביטול תגובה")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(UltraPalette.fill.opacity(0.55))
    }
}
