import XCTest
@testable import kmsg

final class TranscriptReaderTests: XCTestCase {
    private let transcript = CGRect(x: 0, y: 0, width: 1000, height: 400)

    private func row(midX: CGFloat?, text: String? = nil, author: String? = nil,
                     images: [CGRect] = [], attachments: Int = 0) -> RowAnalysis {
        let frame = midX.map { CGRect(x: $0 - 20, y: 0, width: 40, height: 40) }
        let media = images.filter {
            KakaoTalkTranscriptReader.isLikelyMessageImageFrame($0, bodyFrame: frame, rowFrame: transcript,
                                                                transcriptFrame: transcript)
        }
        let direction = KakaoTalkTranscriptReader.inferMessageDirection(bodyFrame: frame ?? media.first,
                                                                        imageFrames: [], transcriptFrame: transcript)
        let candidate = text.map { MessageBodyCandidate(body: $0, frame: frame) }
        let system = KakaoTalkTranscriptReader.isLikelySystemRow(
            metadataTokens: attachments > 0 ? ["sample.pdf"] : [], buttonTitles: [],
            bodyCandidate: candidate, referenceDate: Date()
        )
        return RowAnalysis(bodyCandidate: candidate,
                           explicitAuthor: author, timeRaw: nil, side: direction, imageCount: media.count,
                           linkCount: 0, attachmentCount: attachments, isSystemLikeRow: system, axHelpDate: nil)
    }

    private func json(_ rows: [RowAnalysis]) throws -> [[String: Any]] {
        let messages = KakaoTalkTranscriptReader.messages(from: rows, limit: 20, includeSystemMessages: false,
                                                          referenceDate: Date(), runner: AXActionRunner(traceEnabled: false))
        let data = try JSONEncoder().encode(messages)
        return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [[String: Any]])
    }

    func testIncomingRowsWithAndWithoutAnAuthorAnchor() throws {
        let rows = try json([row(midX: 560, text: "First"), row(midX: 530, text: "Second"),
                             row(midX: 400, text: "Third", author: "Sender"), row(midX: 400, text: "Fourth")])
        XCTAssertEqual(rows.compactMap { $0["direction"] as? String }, Array(repeating: "incoming", count: 4))
        XCTAssertEqual(rows.compactMap { $0["author"] as? String }, ["(unknown)", "(unknown)", "Sender", "Sender"])
    }

    func testOutgoingIntermediateAndMissingFrames() throws {
        let rows = try json([row(midX: 620, text: "Right"), row(midX: 590, text: "Middle"), row(midX: nil, text: "Unframed")])
        XCTAssertEqual(rows.compactMap { $0["direction"] as? String }, ["outgoing", "unknown", "unknown"])
        XCTAssertEqual(rows.compactMap { $0["author"] as? String }, ["(me)", "(unknown)", "(unknown)"])
    }

    func testMediaRowsKeepTheirCountsAndEmptyBody() throws {
        let image = CGRect(x: 700, y: 0, width: 150, height: 120)
        let rows = try json([row(midX: nil, images: [image]), row(midX: nil, attachments: 1)])
        XCTAssertEqual(rows.compactMap { $0["body"] as? String }, ["", ""])
        XCTAssertEqual(rows.compactMap { $0["image_count"] as? Int }, [1, 0])
        XCTAssertEqual(rows.compactMap { $0["has_image"] as? Bool }, [true, false])
        XCTAssertEqual(rows.compactMap { $0["has_attachment"] as? Bool }, [false, true])
    }

    func testAvatarOnlyAndEmptyRowsAreSkipped() throws {
        let avatar = CGRect(x: 0, y: 0, width: 56, height: 56)
        XCTAssertTrue(try json([row(midX: nil, images: [avatar]), row(midX: nil)]).isEmpty)
    }
}
