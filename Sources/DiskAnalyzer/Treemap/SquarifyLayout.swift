import Foundation
import SwiftUI

struct TreemapRect: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let width: CGFloat
    let height: CGFloat
    let node: FileNode?

    var cgRect: CGRect {
        CGRect(x: x, y: y, width: width, height: height)
    }
}

@MainActor
enum SquarifyLayout {

    static func layout(nodes: [FileNode], in rect: CGRect) -> [TreemapRect] {
        let sorted = nodes.sorted { $0.totalSize > $1.totalSize }
        let totalArea = sorted.reduce(UInt64(0)) { $0 + $1.totalSize }
        guard totalArea > 0 else { return [] }

        let scale = Double(rect.width * rect.height) / Double(totalArea)
        let areas = sorted.map { Double($0.totalSize) * scale }

        var result: [TreemapRect] = []
        squarify(
            nodes: sorted,
            areas: areas,
            rect: rect,
            result: &result
        )
        return result
    }

    // MARK: - Squarified Treemap Algorithm

    private static func squarify(
        nodes: [FileNode],
        areas: [Double],
        rect: CGRect,
        result: inout [TreemapRect]
    ) {
        guard !nodes.isEmpty else { return }

        if nodes.count == 1 {
            let r = TreemapRect(
                x: rect.minX, y: rect.minY,
                width: rect.width, height: rect.height,
                node: nodes[0]
            )
            if r.width >= AppConstants.treemapMinRectSize &&
               r.height >= AppConstants.treemapMinRectSize {
                result.append(r)
            }
            return
        }

        let isWide = rect.width >= rect.height
        let sideLength = isWide ? rect.height : rect.width

        guard sideLength > 0 else { return }

        // Greedily add items to the current row while aspect ratio improves
        var row: [(node: FileNode, area: Double)] = []
        var rowArea: Double = 0
        var bestWorst = Double.infinity
        var splitIndex = 0

        for i in 0..<nodes.count {
            let candidate = areas[i]
            let newRowArea = rowArea + candidate
            let worst = worstAspectRatio(rowAreas: row.map(\.area) + [candidate],
                                         totalArea: newRowArea,
                                         sideLength: Double(sideLength))
            if worst <= bestWorst {
                row.append((nodes[i], areas[i]))
                rowArea = newRowArea
                bestWorst = worst
                splitIndex = i + 1
            } else {
                break
            }
        }

        // Lay out the current row
        let actualThickness: CGFloat = sideLength > 0
            ? CGFloat(rowArea / Double(sideLength))
            : 0

        var offset: CGFloat = 0
        for item in row {
            let itemLength = actualThickness > 0
                ? CGFloat(item.area / Double(actualThickness))
                : 0

            let r: TreemapRect
            if isWide {
                r = TreemapRect(
                    x: rect.minX, y: rect.minY + offset,
                    width: actualThickness, height: itemLength,
                    node: item.node
                )
            } else {
                r = TreemapRect(
                    x: rect.minX + offset, y: rect.minY,
                    width: itemLength, height: actualThickness,
                    node: item.node
                )
            }

            if r.width >= AppConstants.treemapMinRectSize &&
               r.height >= AppConstants.treemapMinRectSize {
                result.append(r)
            }
            offset += itemLength
        }

        // Recurse on remaining nodes in the leftover rectangle
        if splitIndex < nodes.count {
            let remaining: CGRect
            if isWide {
                remaining = CGRect(
                    x: rect.minX + actualThickness, y: rect.minY,
                    width: rect.width - actualThickness, height: rect.height
                )
            } else {
                remaining = CGRect(
                    x: rect.minX, y: rect.minY + actualThickness,
                    width: rect.width, height: rect.height - actualThickness
                )
            }

            squarify(
                nodes: Array(nodes[splitIndex...]),
                areas: Array(areas[splitIndex...]),
                rect: remaining,
                result: &result
            )
        }
    }

    /// Computes the worst (maximum) aspect ratio among items in a row.
    private static func worstAspectRatio(
        rowAreas: [Double],
        totalArea: Double,
        sideLength: Double
    ) -> Double {
        guard sideLength > 0, totalArea > 0 else { return .infinity }

        let rowWidth = totalArea / sideLength
        guard rowWidth > 0 else { return .infinity }

        var worst: Double = 0
        for area in rowAreas {
            let length = area / rowWidth
            guard length > 0 else { continue }
            let ratio = max(rowWidth / length, length / rowWidth)
            worst = max(worst, ratio)
        }
        return worst
    }
}
