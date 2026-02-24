import SwiftUI

struct TreemapView: View {
    @Environment(AppState.self) private var appState
    @State private var tooltipPosition: CGPoint = .zero
    @State private var showTooltip = false

    var body: some View {
        @Bindable var state = appState

        VStack(spacing: 0) {
            TreemapBreadcrumb(currentNode: appState.currentTreemapNode)

            Divider()

            ZStack(alignment: .topLeading) {
                TreemapRenderer(
                    node: appState.currentTreemapNode,
                    hoveredNode: $state.hoveredNode,
                    onSelect: { node in
                        appState.selectNode(node)
                        if node.isDirectory {
                            appState.drillDown(into: node)
                        }
                    }
                )

                if showTooltip, let hovered = appState.hoveredNode {
                    TreemapTooltip(node: hovered)
                        .position(x: tooltipPosition.x + 80, y: max(tooltipPosition.y - 40, 40))
                        .allowsHitTesting(false)
                }
            }
        }
    }
}
