//
// EscapeCharactersTests.swift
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
@testable import XMLKit

@Suite("escape Characters")
struct EscapeCharactersTests: XMLKitTestable {
  @Test
  func escapeCharacters() {
    // Given
    let input = "& < > \" '"
    let expected = "&amp; &lt; &gt; &quot; &apos;"

    // When
    let actual = input.escapeCharacters()

    // Then
    #expect(expected == actual)
  }

  @Test
  func escapeCharactersFollowedByCombiningMark() {
    // Given: a combining mark merges with the preceding special character into
    // a single grapheme cluster (e.g. "<" + U+0338), which must still be escaped.
    let input = "a<\u{0338}b &\u{0301} \"\u{0301}"
    let expected = "a&lt;\u{0338}b &amp;\u{0301} &quot;\u{0301}"

    // When
    let actual = input.escapeCharacters()

    // Then
    #expect(expected == actual)
  }
}
