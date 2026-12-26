import SwiftUI

struct ZigZagEdge: Shape {
    let teethCount: Int
    let isTop: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let toothWidth = rect.width / CGFloat(teethCount)
        if isTop {
            path.move(to: CGPoint(x: 0, y: rect.height))
            for i in 0..<teethCount {
                let x = CGFloat(i) * toothWidth
                path.addLine(to: CGPoint(x: x + toothWidth / 2, y: 0))
                path.addLine(to: CGPoint(x: x + toothWidth, y: rect.height))
            }
            path.closeSubpath()
        } else {
            path.move(to: CGPoint(x: 0, y: 0))
            for i in 0..<teethCount {
                let x = CGFloat(i) * toothWidth
                path.addLine(to: CGPoint(x: x + toothWidth / 2, y: rect.height))
                path.addLine(to: CGPoint(x: x + toothWidth, y: 0))
            }
            path.closeSubpath()
        }
        return path
    }
}

struct VectorBarcodeView: View {
    let color: Color
    private let widths: [CGFloat] = [2, 1, 3, 1, 2, 4, 1, 2, 1, 3, 2, 1, 1, 3, 2, 2, 1, 4, 1, 2, 1, 3, 1, 2, 2, 1]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Array(widths.enumerated()), id: \.offset) { _, w in
                Rectangle()
                    .fill(color)
                    .frame(width: w, height: 24)
            }
        }
    }
}
