//
// XMLDecoderUnkeyedTests.swift
//
// Copyright (c) 2016 - 2026 Nuno Dias
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

import Foundation
import Testing
import XMLKit

@Suite("XMLDecoder - Unkeyed")
struct XMLDecoderUnkeyedTests: XMLKitTestable {
  @Test
  func decodeUnkeyedValues() throws {
    // Given
    let decoder: XMLDecoder = .init()

    let data = try #require("""
    <root>
      <value>abc</value>
      <value>efg</value>
      <value>xyz</value>
    </root>
    """.data(using: .utf8))

    let expected: Root = .init(value: ["abc", "efg", "xyz"])

    // When
    let actual = try decoder.decode(Root.self, from: data)

    // Then
    #expect(expected == actual)
  }

  @Test
  func decodeUnkeyedSingleValue() throws {
    // Given
    let decoder: XMLDecoder = .init()

    let data = try #require("""
    <root>
      <value>abc</value>
    </root>
    """.data(using: .utf8))

    let expected: Root = .init(value: ["abc"])

    // When
    let actual = try decoder.decode(Root.self, from: data)

    // Then
    #expect(expected == actual)
  }

  @Test
  func decodeUnkeyedNil() throws {
    // Given
    let decoder: XMLDecoder = .init()

    let data = try #require("""
    <root/>
    """.data(using: .utf8))

    let expected: Root = .init(value: nil)

    // When
    let actual = try decoder.decode(Root.self, from: data)

    // Then
    #expect(expected == actual)
  }

  @Test
  func decodeUnkeyedTypeSpecificStringsAdvanceCursor() throws {
    // Given
    // A type whose `init(from:)` drives the unkeyed container with the
    // type-specific `decode(String.self)` overload, as a hand-written decoder
    // does, rather than through `Array`'s conformance (which uses the generic
    // overload). Each `decode(_:)` must consume one element and advance.
    let decoder: XMLDecoder = .init()

    let data = try #require("""
    <root>
      <value>abc</value>
      <value>efg</value>
      <value>xyz</value>
    </root>
    """.data(using: .utf8))

    let expected: StringsRoot = .init(value: .init(values: ["abc", "efg", "xyz"]))

    // When
    let actual = try decoder.decode(StringsRoot.self, from: data)

    // Then
    #expect(expected == actual)
  }

  @Test
  func decodeUnkeyedTypeSpecificIntsAdvanceCursor() throws {
    // Given
    let decoder: XMLDecoder = .init()

    let data = try #require("""
    <root>
      <value>1</value>
      <value>2</value>
      <value>3</value>
    </root>
    """.data(using: .utf8))

    let expected: IntsRoot = .init(value: .init(values: [1, 2, 3]))

    // When
    let actual = try decoder.decode(IntsRoot.self, from: data)

    // Then
    #expect(expected == actual)
  }
}

extension XMLDecoderUnkeyedTests {
  struct Root: Decodable, Equatable {
    var value: [String]?
  }

  /// Decodes a sequence of strings by driving the unkeyed container directly
  /// with the type-specific `decode(String.self)` overload.
  struct ManualStrings: Decodable, Equatable {
    var values: [String]

    init(values: [String]) {
      self.values = values
    }

    init(from decoder: Decoder) throws {
      var container = try decoder.unkeyedContainer()
      var values: [String] = []
      // The cap keeps the test from hanging if the cursor ever stops advancing
      // again; a container cannot legitimately yield more than `count` values.
      let cap = (container.count ?? 0) + 1
      while !container.isAtEnd, values.count < cap {
        values.append(try container.decode(String.self))
      }
      self.values = values
    }
  }

  /// Decodes a sequence of integers by driving the unkeyed container directly
  /// with the type-specific `decode(Int.self)` overload.
  struct ManualInts: Decodable, Equatable {
    var values: [Int]

    init(values: [Int]) {
      self.values = values
    }

    init(from decoder: Decoder) throws {
      var container = try decoder.unkeyedContainer()
      var values: [Int] = []
      let cap = (container.count ?? 0) + 1
      while !container.isAtEnd, values.count < cap {
        values.append(try container.decode(Int.self))
      }
      self.values = values
    }
  }

  struct StringsRoot: Decodable, Equatable {
    var value: ManualStrings
  }

  struct IntsRoot: Decodable, Equatable {
    var value: ManualInts
  }
}
