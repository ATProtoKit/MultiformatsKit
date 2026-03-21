//
//  Multihash.swift
//  MultiformatsKit
//
//  Created by Christopher Jr Riley on 2025-03-22.
//

import Foundation

/// A data structure representing a self-describing multihash, as defined by
/// the [Multihash spec](https://github.com/multiformats/multihash).
///
/// A multihash combines:
/// - A `Multicodec` indicating the hashing algorithm used.
/// - The digest bytes.
/// - A varint-encoded prefix indicating the hash function and length.
///
/// This struct is used in protocols like IPFS, IPLD, libp2p, and CID for verifying
/// data integrity.
public struct Multihash: Codable, Sendable, Equatable, Hashable {

    /// The multicodec indicating which hash function was used.
    public let codec: Multicodec.Codec

    /// The raw digest output from the hash function.
    public let digest: Data

    /// Returns the multihash in its encoded form:
    /// `[varint(codec code)] + [varint(digest length)] + [digest bytes]`.
    public var encoded: Data {
        let code = try? Varint.encode(UInt64(codec.codePrefix))
        let length = try? Varint.encode(UInt64(digest.count))
        return (code ?? Data()) + (length ?? Data()) + digest
    }

    /// Initializes a multihash using a codec and digest.
    ///
    /// - Parameters:
    ///   - codec: The multicodec describing the hash function.
    ///   - digest: The raw digest data.
    public init(codec: Multicodec.Codec, digest: Data) {
        self.codec = codec
        self.digest = digest
    }

    /// Decodes a multihash from its binary representation.
    ///
    /// - Parameter data: The encoded multihash.
    /// - Returns: A `Multihash` instance.
    ///
    /// - Throws: If the multicodec is not registered, or decoding fails.
    public static func decode(_ data: Data) async throws -> Multihash {
        let (code, bytesRead) = try Varint.decodeRaw(from: data)
        let remaining = data.dropFirst(bytesRead)

        let foundCode = Multicodec.allCases.first { $0.codePrefix == Int(code) }

        guard let foundCode = foundCode else {
            throw MulticodecError.notRegistered(id: String(code))
        }

        return Multihash(codec: foundCode, digest: Data(remaining))
    }
}
