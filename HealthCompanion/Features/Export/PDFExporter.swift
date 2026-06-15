import SwiftUI

// MARK: - Renders a SwiftUI view to a single-page PDF on disk (on-device only).

@MainActor
enum PDFExporter {
    /// US Letter width in points; height grows to fit the content.
    static let pageWidth: CGFloat = 612

    static func render(_ view: some View, fileName: String) -> URL? {
        let renderer = ImageRenderer(content:
            view.frame(width: pageWidth)
                .background(Color.white)
        )
        renderer.proposedSize = ProposedViewSize(width: pageWidth, height: nil)

        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        var produced = false
        renderer.render { size, renderInContext in
            var box = CGRect(origin: .zero, size: size)
            guard let pdf = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
            pdf.beginPDFPage(nil)
            renderInContext(pdf)
            pdf.endPDFPage()
            pdf.closePDF()
            produced = true
        }
        return produced ? url : nil
    }
}
