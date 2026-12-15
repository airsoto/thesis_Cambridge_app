// Run on the macOS builder, outside the app target.
import Foundation
import AppKit
import PDFKit

let url = URL(fileURLWithPath: CommandLine.arguments[1])
guard let pdf = PDFDocument(url: url), !pdf.isLocked, pdf.pageCount > 0,
      let first = pdf.page(at: 0), pdf.page(at: pdf.pageCount - 1) != nil else {
    fatalError("PDFKit could not open the sample thesis")
}
let preview = first.thumbnail(of: CGSize(width: 128, height: 180), for: .mediaBox)
precondition(preview.size.width > 0 && preview.size.height > 0)
print("PDFKit rendered a preview and opened a thesis with \(pdf.pageCount) pages.")
