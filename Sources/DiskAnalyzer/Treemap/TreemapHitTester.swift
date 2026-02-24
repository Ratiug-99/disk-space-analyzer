import Foundation
import SwiftUI

@MainActor
enum TreemapHitTester {

    static func hitTest(point: CGPoint, rects: [TreemapRect]) -> FileNode? {
        for rect in rects {
            if rect.cgRect.contains(point) {
                return rect.node
            }
        }
        return nil
    }
}
