import SwiftUI

struct DirectoryTreeView: View {
    @Environment(AppState.self) private var appState
    let rootNode: FileNode

    var body: some View {
        List(selection: Binding(
            get: { appState.selectedNode },
            set: { node in
                if let node {
                    appState.selectNode(node)
                }
            }
        )) {
            OutlineGroup(rootNode.sortedChildren, children: \.optionalChildren) { node in
                DirectoryTreeRow(node: node, isSelected: appState.selectedNode === node)
                    .tag(node)
                    .onTapGesture(count: 2) {
                        if node.isDirectory {
                            appState.drillDown(into: node)
                        }
                    }
            }
        }
        .listStyle(.sidebar)
    }
}

extension FileNode {
    var optionalChildren: [FileNode]? {
        isDirectory && !children.isEmpty ? sortedChildren : nil
    }
}
