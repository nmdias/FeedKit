//
// DateTests.swift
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

@testable import FeedKit
import Foundation
import Testing

@Suite("Date Formatting")
struct DateTests {
  // MARK: Lifecycle

  init() {
    calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US_POSIX")
    calendar.timeZone = TimeZone(secondsFromGMT: 0)!
  }

  // MARK: Internal

  var calendar: Calendar

  // MARK: - RFC339

  @Test
  func rfc3339() throws {
    // Given
    let spec: DateSpec = .rfc3339
    let dateString = "2016-01-15T15:54:10-01:00"

    let expected: DateComponents = .init(year: 2016, month: 1, day: 15, hour: 16, minute: 54, second: 10)

    // When
    let date: Date? = FeedDateCoder.date(from: dateString, spec: spec)
    let actual = try calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: #require(date))

    // Then
    #expect(expected == actual)
  }

  @Test
  func rfc3339Spec() {
    // Given
    let spec: DateSpec = .rfc3339
    let dateStrings = [
      "2016-06-05T09:30:01Z",
      "2016-06-05T03:18:00Z",
      "2016-06-05T04:30:29Z",
      "1985-04-12T23:20:50.52Z",
      "2016-06-02T18:07:16+01:00",
      "2016-06-05T05:00:03-04:00",
      "2016-04-30T11:51:54-04:00",
      "2016-06-03T17:01:48-07:00",
      "2016-06-05T03:12:10+00:00",
      "2015-02-22T13:13:48-05:00",
      "2016-06-03T23:33:00-04:00",
      "1996-12-19T16:39:57-08:00"
    ]

    // When
    let dates = dateStrings.compactMap { dateString -> Date? in
      FeedDateCoder.date(from: dateString, spec: spec)
    }

    // Then
    #expect(dateStrings.count == dates.count)
  }

  // MARK: - RFC822

  @Test
  func rfc822() throws {
    // Given
    let spec: DateSpec = .rfc822
    let dateString = "Tue, 04 Feb 2014 22:03:45 Z"

    let expected: DateComponents = .init(year: 2014, month: 2, day: 4, hour: 22, minute: 3, second: 45)

    // When
    let date: Date? = FeedDateCoder.date(from: dateString, spec: spec)
    let actual = try calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: #require(date))

    // Then
    #expect(expected == actual)
  }

  @Test
  func rfc822Spec() {
    // Given
    let spec: DateSpec = .rfc822
    let dateStrings = [
      "Tue, 04 Feb 2014 22:10:15 Z",
      "Sun, 05 Jun 2016 08:35:14 Z",
      "Sun, 05 Jun 2016 08:54 +0000",
      "Mon, 21 Mar 2016 13:31:23 GMT",
      "Sat, 04 Jun 2016 16:26:37 EDT",
      "Sat, 04 Jun 2016 11:55:28 PDT",
      "Sun, 5 Jun 2016 01:51:07 -0700",
      "Sun, 5 Jun 2016 01:30:30 -0700",
      "Thu, 02 June 2016 14:43:37 GMT",
      "Sun, 5 Jun 2016 01:49:56 -0700",
      "Fri, 27 May 2016 14:32:19 -0400",
      "Sun, 05 Jun 2016 01:45:00 -0700",
      "Sun, 05 Jun 2016 08:32:03 +0000",
      "Sat, 04 Jun 2016 22:33:02 +0000",
      "Sun, 05 Jun 2016 01:52:30 -0700",
      "Thu, 02 Jun 2016 15:24:37 +0000"
    ]

    // When
    let dates = dateStrings.compactMap { dateString -> Date? in
      FeedDateCoder.date(from: dateString, spec: spec)
    }

    // Then
    #expect(dateStrings.count == dates.count)
  }

  /// Bluesky's profile RSS writes RFC 822 without a weekday, without seconds
  /// and with a numeric offset. No RFC 822 pattern accepted that shape, so the
  /// value fell through to the ISO 8601 patterns, which assembled a date from
  /// the fields they could match: "30 Sep 2026 03:22 +0000" read as 2036-03-18.
  @Test
  func rfc822WithoutSecondsAndWithNumericOffset() throws {
    // Given
    let cases: [(dateString: String, expected: DateComponents)] = [
      ("30 Sep 2026 03:22 +0000", .init(year: 2026, month: 9, day: 30, hour: 3, minute: 22, second: 0)),
      ("23 Oct 2026 08:59 +0000", .init(year: 2026, month: 10, day: 23, hour: 8, minute: 59, second: 0)),
      ("30 Sep 2026 03:22 +0530", .init(year: 2026, month: 9, day: 29, hour: 21, minute: 52, second: 0))
    ]

    // When / Then
    for (dateString, expected) in cases {
      let date: Date? = FeedDateCoder.date(from: dateString)
      let actual = try calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: #require(date))
      #expect(expected == actual, "\(dateString)")
    }
  }

  // MARK: - RFC822

  @Test
  func rfc8601() throws {
    // Given
    let spec: DateSpec = .iso8601
    let dateString = "1994-11-05T08:15:30-05:00"

    let expected: DateComponents = .init(year: 1994, month: 11, day: 5, hour: 13, minute: 15, second: 30)

    // When
    let date: Date? = FeedDateCoder.date(from: dateString, spec: spec)
    let actual = try calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: #require(date))

    // Then
    #expect(expected == actual)
  }

  @Test
  func rfc8601Spec() {
    // Given
    let spec: DateSpec = .iso8601
    let dateStrings = [
      "1994-11-05T08:15:30-05:00",
      "1994-11-05T08:15:30.00-05:00",
      "1994-11-05T08:15"
    ]

    // When
    let dates = dateStrings.compactMap { dateString -> Date? in
      FeedDateCoder.date(from: dateString, spec: spec)
    }

    // Then
    #expect(dateStrings.count == dates.count)
  }

  // MARK: - RFC1123

  @Test
  func rfc1123() throws {
    // Given
    let spec: DateSpec = .rfc1123
    let dateString = "Fri, 06 Sep 2024 12:34:56 GMT"

    let expected: DateComponents = .init(year: 2024, month: 9, day: 6, hour: 12, minute: 34, second: 56)

    // When
    let date: Date? = FeedDateCoder.date(from: dateString, spec: spec)
    let actual = try calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: #require(date))

    // Then
    #expect(expected == actual)
  }

  @Test
  func rfc1123Spec() {
    // Given
    let spec: DateSpec = .rfc1123
    let dateStrings = [
      "Fri, 06 Sep 2024 12:34:56 GMT",
      "Fri, 06 Sep 2024"
    ]

    // When
    let dates = dateStrings.compactMap { dateString -> Date? in
      FeedDateCoder.date(from: dateString, spec: spec)
    }

    // Then
    #expect(dateStrings.count == dates.count)
  }

  // MARK: - Permissive

  /// The family is chosen per value, because feeds mix them: Atom feeds carry
  /// RFC 822 dates and RSS feeds carry ISO ones, sometimes item by item.
  @Test
  func permissiveMixesFamiliesInOneFeed() {
    // Given
    let dateStrings = [
      "2005-07-31T12:29:29Z",
      "Fri, 30 May 2003 11:06:42 GMT",
      "2003-12-13T08:29:29-04:00",
      "Sun, 5 Jun 2016 08:54 +0000",
      "2000-01-01T12:00+00:00",
      "Sat, 04 Jun 2016 16:26:37 EDT"
    ]

    // When
    let dates = dateStrings.compactMap { FeedDateCoder.date(from: $0) }

    // Then
    #expect(dateStrings.count == dates.count)
  }

  /// RFC 822 allows the weekday to be spelled out in full, and feeds write
  /// "Tues" and "Thurs" as well as the three-letter form.
  @Test
  func weekdaySpelledOutInFull() throws {
    // Given
    let dateString = "Tues, 6 November 2007 12:00:00 GMT"
    let expected: DateComponents = .init(year: 2007, month: 11, day: 6, hour: 12, minute: 0, second: 0)

    // When
    let date: Date? = FeedDateCoder.date(from: dateString)
    let actual = try calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: #require(date))

    // Then
    #expect(expected == actual)
  }

  /// W3CDTF, the format Dublin Core recommends for `dc:date`, allows a date
  /// without a time.
  @Test
  func dateWithoutTime() throws {
    // Given
    let cases: [(dateString: String, expected: DateComponents)] = [
      ("2026-12-23", .init(year: 2026, month: 12, day: 23, hour: 0, minute: 0, second: 0)),
      ("2026-12", .init(year: 2026, month: 12, day: 1, hour: 0, minute: 0, second: 0)),
      ("2026", .init(year: 2026, month: 1, day: 1, hour: 0, minute: 0, second: 0))
    ]

    // When / Then
    for (dateString, expected) in cases {
      let date: Date? = FeedDateCoder.date(from: dateString)
      let actual = try calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: #require(date))
      #expect(expected == actual, "\(dateString)")
      #expect(FeedDateCoder.date(from: dateString, spec: .iso8601) == date, "\(dateString)")
    }
  }

  @Test
  func dateWithoutTimeThatDoesNotExistIsNotRead() {
    for dateString in ["2026-02-31", "2026-13-01", "2026-13", "2026-12-23T", "2026-12-23 and more", "202", "20261", "1703030400"] {
      #expect(FeedDateCoder.date(from: dateString) == nil, "\(dateString)")
      #expect(FeedDateCoder.date(from: dateString, spec: .iso8601) == nil, "\(dateString)")
    }
  }

  /// The formatters are immutable values held in `static` caches, so reading
  /// dates at the same time from several tasks gives each task the same answers
  /// as reading them one after another.
  @Test
  func parsingIsSafeToShare() async {
    // Given
    let dateStrings = [
      "2005-07-31T12:29:29Z",
      "Fri, 30 May 2003 11:06:42 GMT",
      "Sun, 5 Jun 2016 08:54 +0000",
      "1985-04-12T23:20:50.52Z",
      "Fri, 05 Oct 2007 09:00:00 CST"
    ]
    let expected = dateStrings.map { FeedDateCoder.date(from: $0) }

    // When
    let actual = await withTaskGroup(of: (Int, Date?).self) { group in
      for _ in 0 ..< 200 {
        for (index, dateString) in dateStrings.enumerated() {
          group.addTask { (index, FeedDateCoder.date(from: dateString)) }
        }
      }

      var results: [Int: Date?] = [:]
      for await (index, date) in group {
        results[index] = date
      }
      return dateStrings.indices.map { results[$0] ?? nil }
    }

    // Then
    #expect(expected == actual)
  }

  // MARK: - Documents

  @Test
  func feedDatesKeepTheEntireTimeAndOffset() throws {
    // A shorter pattern can match a prefix while dropping the time, seconds or offset.
    let cases = [
      ("Sun, 8 Nov 2026 10:00:00", "2026-11-08T10:00:00Z"),
      ("2026-11-08 10:00:00 +0100", "2026-11-08T09:00:00Z"),
      ("2026-11-28T12:23:40", "2026-11-28T12:23:40Z"),
      ("2026-06-17 20:08:32 +0800", "2026-06-17T12:08:32Z"),
      ("2026-06-17T21:31:00 +07:00", "2026-06-17T14:31:00Z"),
      ("2024-12-05 10:30:00 +0100 GMT", "2024-12-05T09:30:00Z"),
      ("2026-07-15 09:02:03 -0700 PST", "2026-07-15T16:02:03Z"),
      ("Wed, 15 Jul 2026 09:02:03 -0700 PST", "2026-07-15T16:02:03Z"),
      ("Wed, 15 Jul 2026 09:02:03 -0700 (PST)", "2026-07-15T16:02:03Z"),
      ("Sun, 08 November 2026", "2026-11-08T00:00:00Z"),
      ("Sun, 08 Nov 2026 09:02:03 GMT (UTC)", "2026-11-08T09:02:03Z"),
      ("Sun, 08 Nov 2026 09:02:03 +0000(UTC)", "2026-11-08T09:02:03Z"),
      ("Thu, 5 Dec 2024 10:30:00 +0100 (CET)", "2024-12-05T09:30:00Z"),
      ("Tue, 05 Mar 2024 10:00:00 (EDT)", "2024-03-05T14:00:00Z")
    ]

    for (text, expected) in cases {
      let xml = "<rss version=\"2.0\"><channel><item><pubDate>\(text)</pubDate></item></channel></rss>"
      let feed = try RSSFeed(data: Data(xml.utf8))
      let actual = try #require(feed.channel?.items?.first?.pubDate)
      let expectedDate = try Date(expected, strategy: .iso8601)
      #expect(actual == expectedDate, "\(text)")
    }
  }

  @Test
  func zoneAbbreviationsKeepTheirOffsetAcrossSeasons() throws {
    for (text, expected) in [
      ("Fri, 24 Jul 2026 10:00:00 CET", "2026-07-24T09:00:00Z"),
      ("Tue, 05 Jan 2026 10:00:00 NZST", "2026-01-04T22:00:00Z"),
      ("Fri, 24 Jul 2026 10:00:00 NZDT", "2026-07-23T21:00:00Z"),
      ("Tue, 05 Mar 2024 10:00:00 ACST", "2024-03-05T00:30:00Z")
    ] {
      let expectedDate = try Date(expected, strategy: .iso8601)
      #expect(FeedDateCoder.date(from: text) == expectedDate, "\(text)")
    }
  }

  @Test
  func invalidDatesDoNotRollOverOrFallBackToMidnight() {
    for text in [
      "Sun, 08 Nov 2026 25:00:00 GMT",
      "Sun, 31 Feb 2026 10:00:00 GMT",
      "Tue, 05 Mar 2024 10:00:00 +2500",
      "Fri, 29 Feb 2025 10:00:00 GMT",
      "2026-02-31T10:00:00Z",
      "2026-06-17T25:00:00Z",
      "2026-07-01T11:22:33+00:60",
      "2026-07-01T11:22:33+0060",
      "2026-07-02T12:59:43Z trailing",
      "2026-07-02T12:59:43+01:00:",
      "Fri, 05 Dec 2024 10:30:00 +0000 garbage",
      "Sun, 08 Nov 2026|unexpected"
    ] {
      #expect(FeedDateCoder.date(from: text) == nil, "\(text)")
    }
  }

  /// A date the library cannot read is a defect in the document, and the
  /// reader hears about it rather than reading the feed with a silent hole in
  /// it.
  @Test
  func unreadableDateFailsTheDocument() {
    // Given
    let xml = """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0">
      <channel>
        <title>Title</title>
        <link>https://example.com</link>
        <description>Description</description>
        <pubDate>hourly</pubDate>
      </channel>
    </rss>
    """

    // Then
    #expect(throws: (any Error).self) {
      try RSSFeed(data: Data(xml.utf8))
    }
  }

  /// The feeds of Nature, Cell and The Lancet write `dc:date` without a time.
  @Test
  func dublinCoreDateWithoutTimeIsRead() throws {
    // Given
    let xml = """
    <?xml version="1.0" encoding="UTF-8"?>
    <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns="http://purl.org/rss/1.0/">
      <channel rdf:about="https://example.com/journal.rss">
        <title>Journal</title>
        <link>https://example.com</link>
        <description>Description</description>
      </channel>
      <item rdf:about="https://example.com/article">
        <title>Article</title>
        <link>https://example.com/article</link>
        <dc:date>2026-12-23</dc:date>
      </item>
    </rdf:RDF>
    """

    // When
    let feed = try RDFFeed(data: Data(xml.utf8))

    // Then
    #expect(feed.items?.first?.dublinCore?.date == FeedDateCoder.date(from: "2026-12-23T00:00:00Z"))
  }

  /// A date that is not there at all is not a defect.
  @Test
  func absentDateIsNil() throws {
    // Given
    let xml = """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0">
      <channel>
        <title>Title</title>
        <link>https://example.com</link>
        <description>Description</description>
        <pubDate/>
      </channel>
    </rss>
    """

    // When
    let feed = try RSSFeed(data: Data(xml.utf8))

    // Then
    #expect(feed.channel?.pubDate == nil)
  }
}
