import SwiftUI

struct ByteFormatterView: View {
    let bytes: UInt64

    var body: some View {
        Text(ByteFormatter.format(bytes))
            .monospacedDigit()
    }
}
