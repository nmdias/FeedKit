//
// String + escapeCharacters.swift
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

extension String {
  /// Escapes characters in the string for use in XML strings.
  ///
  /// Characters escaped:
  /// - `&` → `&amp;`
  /// - `<` → `&lt;`
  /// - `>` → `&gt;`
  /// - `'` → `&apos;`
  /// - `"` → `&quot;`
  ///
  /// - Parameter quotes: Whether to escape `'` and `"`. Element text may contain
  ///   them as they are.
  /// - Returns: A new string with the special characters replaced by their
  ///            corresponding escape sequences.
  func escapeCharacters(quotes: Bool = true) -> String {
    // Mapping of special characters to their escapes entities.
    let escapeMap: [Unicode.Scalar: String] = [
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      "\"": "&quot;",
      "'": "&apos;"
    ]

    // String Builder pattern to efficiently construct the result.
    var result = ""
    result.reserveCapacity(utf8.count) // Optimize memory allocation.

    // Iterate unicode scalars rather than Characters: a special character
    // followed by a combining mark forms a single grapheme cluster (e.g. `<` +
    // U+0338) that would otherwise slip through unescaped.
    for character in unicodeScalars {
      if let escaped = escapeMap[character], quotes || (character != "\"" && character != "'") {
        // Append escaped version if character is in the map.
        result.append(escaped)
      } else {
        // Append the original character if no escaping is needed.
        result.unicodeScalars.append(character)
      }
    }

    return result
  }
}
