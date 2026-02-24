import SwiftUI

struct TreemapRenderer: View {
    let node: FileNode
    @Binding var hoveredNode: FileNode?
    var onSelect: (FileNode) -> Void

    @State private var rects: [TreemapRect] = []

    var body: some View {
        Canvas { context, size in
            let canvasRect = CGRect(origin: .zero, size: size)
            let layoutRects = SquarifyLayout.layout(
                nodes: node.isDirectory ? node.sortedChildren : [node],
                in: canvasRect
            )

            for rect in layoutRects {
                guard let fileNode = rect.node else { continue }

                let isHovered = hoveredNode?.id == fileNode.id
                let isSelected = false
                let fillColor = TreemapColorScheme.color(
                    for: fileNode, isHovered: isHovered, isSelected: isSelected
                )
                let borderColor = TreemapColorScheme.borderColor(
                    for: fileNode, isSelected: isSelected
                )

                let path = Path(rect.cgRect)
                context.fill(path, with: .color(fillColor))

                context.stroke(path, with: .color(borderColor), lineWidth: 1)

                // Draw label when rect is large enough
                if rect.width > 60, rect.height > 20 {
                    let label = fileNode.name
                    let textRect = CGRect(
                        x: rect.x + 4,
                        y: rect.y + 2,
                        width: rect.width - 8,
                        height: rect.height - 4
                    )
                    let resolvedText = context.resolve(
                        Text(label)
                            .font(.system(size: min(12, rect.height * 0.4)))
                            .foregroundColor(.white)
                    )
                    context.draw(resolvedText, in: textRect)
                }
            }

            // Store rects for hit testing (through a task to avoid mutating state during render)
            DispatchQueue.main.async {
                self.rects = layoutRects
            }
        }
        .onContinuousHover { phase in
            switch phase {
            case .active(let location):
                hoveredNode = TreemapHitTester.hitTest(point: location, rects: rects)
            case .ended:
                hoveredNode = nil
            }
        }
        .onTapGesture { location in
            if let tapped = TreemapHitTester.hitTest(point: location, rects: rects) {
                onSelect(tapped)
            }
        }
    }
}
