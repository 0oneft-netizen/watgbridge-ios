import SwiftUI

struct ChatBackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        UltraPalette.chatCanvas
            .overlay {
                Canvas { context, size in
                    let step: CGFloat = 28
                    let mark = colorScheme == .dark ? Color.white.opacity(0.07) : UltraPalette.accent.opacity(0.16)
                    var column = 0
                    var y: CGFloat = 8
                    while y < size.height {
                        var x: CGFloat = (column.isMultiple(of: 2) ? 10 : 24)
                        var row = 0
                        while x < size.width {
                            let rect = CGRect(x: x, y: y, width: 7, height: 7)
                            switch (column + row) % 4 {
                            case 0:
                                context.fill(Path(ellipseIn: rect), with: .color(mark))
                            case 1:
                                context.fill(Path(roundedRect: rect.insetBy(dx: 1, dy: 1), cornerRadius: 1), with: .color(mark))
                            case 2:
                                var diamond = Path()
                                diamond.move(to: CGPoint(x: rect.midX, y: rect.minY))
                                diamond.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
                                diamond.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
                                diamond.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
                                diamond.closeSubpath()
                                context.fill(diamond, with: .color(mark))
                            default:
                                context.stroke(Path(ellipseIn: rect.insetBy(dx: 1, dy: 1)), with: .color(mark), lineWidth: 0.8)
                            }
                            x += step
                            row += 1
                        }
                        y += step
                        column += 1
                    }
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}
