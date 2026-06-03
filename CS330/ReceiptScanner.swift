import Foundation

#if os(iOS)
import UIKit
import Vision

enum ReceiptScanner {
    /// Runs on-device Vision OCR over an image and returns the recognized text lines.
    static func recognizeText(in image: UIImage) async -> [String] {
        guard let cgImage = image.cgImage else { return [] }

        return await withCheckedContinuation { continuation in
            let request = VNRecognizeTextRequest { request, _ in
                let lines = (request.results as? [VNRecognizedTextObservation])?
                    .compactMap { $0.topCandidates(1).first?.string } ?? []
                continuation.resume(returning: lines)
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(returning: [])
                }
            }
        }
    }

    /// Full pipeline: image -> OCR -> parsed pantry items.
    static func scan(_ image: UIImage) async -> [PantryItem] {
        let lines = await recognizeText(in: image)
        return IngredientCatalog.parse(lines: lines)
    }
}
#endif
