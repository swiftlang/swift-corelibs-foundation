// This source file is part of the Swift.org open source project
//
// Copyright (c) 2014 - 2015 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//

class TestNSAttributedString : XCTestCase {
    func test_initWithString() {
        let string = "Lorem 😀 ipsum dolor sit amet, consectetur adipiscing elit. ⌘ Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit. ಠ_ರೃ"
        let attrString = NSAttributedString(string: string)
        XCTAssertEqual(attrString.string, string)
        XCTAssertEqual(attrString.length, string.utf16.count)
        
        var range = NSRange()
        let attrs = attrString.attributes(at: 0, effectiveRange: &range)
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, string.utf16.count)
        XCTAssertEqual(attrs.count, 0)

        let attribute = attrString.attribute(NSAttributedString.Key("invalid"), at: 0, effectiveRange: &range)
        XCTAssertNil(attribute)
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, string.utf16.count)
    }
    
    func test_initWithStringAndAttributes() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key") : "attribute.placeholder.value"]
        
        let attrString = NSAttributedString(string: string, attributes: attributes)
        XCTAssertEqual(attrString.string, string)
        XCTAssertEqual(attrString.length, string.utf16.count)
        
        var range = NSRange()
        let attrs = attrString.attributes(at: 0, effectiveRange: &range)
        guard let value = attrs[NSAttributedString.Key("attribute.placeholder.key")] as? String else {
            XCTAssert(false, "attribute value not found")
            return
        }
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, attrString.length)
        XCTAssertEqual(value, "attribute.placeholder.value")

        let invalidAttribute = attrString.attribute(NSAttributedString.Key("invalid"), at: 0, effectiveRange: &range)
        XCTAssertNil(invalidAttribute)
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, string.utf16.count)

        let attribute = attrString.attribute(NSAttributedString.Key("attribute.placeholder.key"), at: 0, effectiveRange: &range)
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, attrString.length)
        guard let validAttribute = attribute as? NSString else {
            XCTAssert(false, "attribute not found")
            return
        }
        XCTAssertEqual(validAttribute, "attribute.placeholder.value")
    }
    
    func test_initWithAttributedString() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key") : "attribute.placeholder.value"]
        let mutableAttrString = NSMutableAttributedString(string: string, attributes: attributes)

        let initializedAttrString = NSAttributedString(attributedString: mutableAttrString)
        XCTAssertTrue(initializedAttrString.isEqual(to: mutableAttrString))

        // changing the mutable attr string should not affect the initialized attr string
        mutableAttrString.append(mutableAttrString)
        XCTAssertEqual(initializedAttrString.string, string)
    }
    
    func test_attributedSubstring() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key") : "attribute.placeholder.value"]
        
        let attrString = NSAttributedString(string: string, attributes: attributes)
        let subStringRange = NSRange(location: 0, length: 26)
        let substring = attrString.attributedSubstring(from: subStringRange)
        XCTAssertEqual(substring.string, "Lorem ipsum dolor sit amet")
        
        var range = NSRange()
        let attrs = attrString.attributes(at: 0, effectiveRange: &range)
        guard let value = attrs[NSAttributedString.Key("attribute.placeholder.key")] as? String else {
            XCTAssert(false, "attribute value not found")
            return
        }
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, attrString.length)
        XCTAssertEqual(value, "attribute.placeholder.value")
    }
    
    func test_longestEffectiveRange() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        
        let attrKey = NSAttributedString.Key("attribute.placeholder.key")
        let attrValue = "attribute.placeholder.value"
        
        let attrRange1 = NSRange(location: 0, length: 20)
        let attrRange2 = NSRange(location: 18, length: 10)
        
        let attrString = NSMutableAttributedString(string: string)
        attrString.addAttribute(attrKey, value: attrValue, range: attrRange1)
        attrString.addAttribute(attrKey, value: attrValue, range: attrRange2)
        
        let searchRange = NSRange(location: 0, length: attrString.length)
        var range = NSRange()
        
        _ = attrString.attribute(attrKey, at: 0, longestEffectiveRange: &range, in: searchRange)
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, 28)
        
        _ = attrString.attributes(at: 0, longestEffectiveRange: &range, in: searchRange)
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, 28)
    }
    
    func test_longestEffectiveRangeInRangeThatCutsARun() {
        let attrKey = NSAttributedString.Key("attribute.placeholder.key")
        let attrValue = "attribute.placeholder.value"

        // One run covers the whole string; the range limit starts, or ends, inside it
        let attrString = NSAttributedString(string: "ab\ncd", attributes: [attrKey : attrValue])
        var range = NSRange()

        XCTAssertEqual(attrString.attribute(attrKey, at: 3, longestEffectiveRange: &range, in: NSRange(location: 3, length: 2)) as? String, attrValue)
        XCTAssertEqual(describe(range: range), "(3,2)")

        XCTAssertEqual(attrString.attribute(attrKey, at: 0, longestEffectiveRange: &range, in: NSRange(location: 0, length: 2)) as? String, attrValue)
        XCTAssertEqual(describe(range: range), "(0,2)")

        XCTAssertEqual(attrString.attribute(attrKey, at: 2, longestEffectiveRange: &range, in: NSRange(location: 1, length: 3)) as? String, attrValue)
        XCTAssertEqual(describe(range: range), "(1,3)")

        // Several runs: the run at the index starts before the range limit and its neighbours share the value
        let otherKey = NSAttributedString.Key("attribute.other.key")
        let mutableAttrString = NSMutableAttributedString(string: "Lorem ipsum dolor")
        mutableAttrString.addAttribute(attrKey, value: attrValue, range: NSRange(location: 0, length: 11))
        mutableAttrString.addAttribute(otherKey, value: "other", range: NSRange(location: 5, length: 3))

        XCTAssertEqual(mutableAttrString.attribute(attrKey, at: 6, longestEffectiveRange: &range, in: NSRange(location: 6, length: 4)) as? String, attrValue)
        XCTAssertEqual(describe(range: range), "(6,4)")

        XCTAssertEqual(mutableAttrString.attribute(attrKey, at: 9, longestEffectiveRange: &range, in: NSRange(location: 3, length: 10)) as? String, attrValue)
        XCTAssertEqual(describe(range: range), "(3,8)")

        XCTAssertNil(mutableAttrString.attribute(attrKey, at: 12, longestEffectiveRange: &range, in: NSRange(location: 3, length: 10)))
        XCTAssertEqual(describe(range: range), "(11,2)")
    }

    func test_enumerateAttributeInRangeThatCutsARun() {
        let attrKey = NSAttributedString.Key("attribute.placeholder.key")
        let attrValue = "attribute.placeholder.value"
        let otherKey = NSAttributedString.Key("attribute.other.key")
        let attrString = NSMutableAttributedString(string: "Lorem ipsum dolor")
        attrString.addAttribute(attrKey, value: attrValue, range: NSRange(location: 0, length: 11))
        attrString.addAttribute(otherKey, value: "other", range: NSRange(location: 5, length: 3))
        let enumerationRange = NSRange(location: 3, length: 10)

        var rangeDescriptionString = ""
        var attrDescriptionString = ""
        attrString.enumerateAttribute(attrKey, in: enumerationRange) { attr, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrDescriptionString.append(self.describe(attr: attr))
        }
        XCTAssertEqual(rangeDescriptionString, "(3,8)(11,2)")
        XCTAssertEqual(attrDescriptionString, "\(attrValue)|nil|")

        rangeDescriptionString = ""
        attrDescriptionString = ""
        attrString.enumerateAttribute(attrKey, in: enumerationRange, options: [.reverse]) { attr, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrDescriptionString.append(self.describe(attr: attr))
        }
        XCTAssertEqual(rangeDescriptionString, "(11,2)(3,8)")
        XCTAssertEqual(attrDescriptionString, "nil|\(attrValue)|")
    }

    func test_enumerateAttributeWithName() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let attrRange1 = NSRange(location: 0, length: 20)
        let attrRange2 = NSRange(location: 18, length: 10)
        
        let attrKey3 = NSAttributedString.Key("attribute.placeholder.key3")
        let attrValue3 = "attribute.placeholder.value3"
        let attrRange3 = NSRange(location: 40, length: 5)
        
        let attrString = NSMutableAttributedString(string: string)
        attrString.addAttribute(attrKey1, value: attrValue1, range: attrRange1)
        attrString.addAttribute(attrKey1, value: attrValue1, range: attrRange2)
        attrString.addAttribute(attrKey3, value: attrValue3, range: attrRange3)

        let fullRange = NSRange(location: 0, length: attrString.length)

        var rangeDescriptionString = ""
        var attrDescriptionString = ""
        attrString.enumerateAttribute(attrKey1, in: fullRange) { attr, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrDescriptionString.append(self.describe(attr: attr))
        }
        XCTAssertEqual(rangeDescriptionString, "(0,28)(28,116)")
        XCTAssertEqual(attrDescriptionString, "\(attrValue1)|nil|")
        
        rangeDescriptionString = ""
        attrDescriptionString = ""
        attrString.enumerateAttribute(attrKey1, in: fullRange, options: [.reverse]) { attr, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrDescriptionString.append(self.describe(attr: attr))
        }
        XCTAssertEqual(rangeDescriptionString, "(28,116)(0,28)")
        XCTAssertEqual(attrDescriptionString, "nil|\(attrValue1)|")
        
        rangeDescriptionString = ""
        attrDescriptionString = ""
        attrString.enumerateAttribute(attrKey1, in: fullRange, options: [.longestEffectiveRangeNotRequired]) { attr, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrDescriptionString.append(self.describe(attr: attr))
        }
        XCTAssertEqual(rangeDescriptionString, "(0,28)(28,12)(40,5)(45,99)")
        XCTAssertEqual(attrDescriptionString, "\(attrValue1)|nil|nil|nil|")
    }
    
    func test_enumerateAttributes() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let attrRange1 = NSRange(location: 0, length: 20)
        
        let attrKey2 = NSAttributedString.Key("attribute.placeholder.key2")
        let attrValue2 = "attribute.placeholder.value2"
        let attrRange2 = NSRange(location: 18, length: 10)
        
        let attrKey3 = NSAttributedString.Key("attribute.placeholder.key3")
        let attrValue3 = "attribute.placeholder.value3"
        let attrRange3 = NSRange(location: 40, length: 5)
        
        let attrString = NSMutableAttributedString(string: string)
        attrString.addAttribute(attrKey1, value: attrValue1, range: attrRange1)
        attrString.addAttribute(attrKey2, value: attrValue2, range: attrRange2)
        attrString.addAttribute(attrKey3, value: attrValue3, range: attrRange3)
        
        let fullRange = NSRange(location: 0, length: attrString.length)
        
        var rangeDescriptionString = ""
        var attrsDescriptionString = ""
        attrString.enumerateAttributes(in: fullRange) { attrs, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrsDescriptionString.append(self.describe(attrs: attrs))
        }
        XCTAssertEqual(rangeDescriptionString, "(0,18)(18,2)(20,8)(28,12)(40,5)(45,99)")
        XCTAssertEqual(attrsDescriptionString, "[attribute.placeholder.key1:attribute.placeholder.value1][attribute.placeholder.key1:attribute.placeholder.value1,attribute.placeholder.key2:attribute.placeholder.value2][attribute.placeholder.key2:attribute.placeholder.value2][:][attribute.placeholder.key3:attribute.placeholder.value3][:]")
        
        rangeDescriptionString = ""
        attrsDescriptionString = ""
        attrString.enumerateAttributes(in: fullRange, options: [.reverse]) { attrs, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrsDescriptionString.append(self.describe(attrs: attrs))
        }
        XCTAssertEqual(rangeDescriptionString, "(45,99)(40,5)(28,12)(20,8)(18,2)(0,18)")
        XCTAssertEqual(attrsDescriptionString, "[:][attribute.placeholder.key3:attribute.placeholder.value3][:][attribute.placeholder.key2:attribute.placeholder.value2][attribute.placeholder.key1:attribute.placeholder.value1,attribute.placeholder.key2:attribute.placeholder.value2][attribute.placeholder.key1:attribute.placeholder.value1]")
        
        let partialRange = NSRange(location: 0, length: 10)
        
        rangeDescriptionString = ""
        attrsDescriptionString = ""
        attrString.enumerateAttributes(in: partialRange) { attrs, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrsDescriptionString.append(self.describe(attrs: attrs))
        }
        XCTAssertEqual(rangeDescriptionString, "(0,10)")
        XCTAssertEqual(attrsDescriptionString, "[attribute.placeholder.key1:attribute.placeholder.value1]")
        
        rangeDescriptionString = ""
        attrsDescriptionString = ""
        attrString.enumerateAttributes(in: partialRange, options: [.reverse]) { attrs, range, stop in
            rangeDescriptionString.append(self.describe(range: range))
            attrsDescriptionString.append(self.describe(attrs: attrs))
        }
        XCTAssertEqual(rangeDescriptionString, "(0,10)")
        XCTAssertEqual(attrsDescriptionString, "[attribute.placeholder.key1:attribute.placeholder.value1]")
    }
    
    func test_copy() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key") : "attribute.placeholder.value"]
        
        let originalAttrString = NSAttributedString(string: string, attributes: attributes)
        let attrStringCopy = originalAttrString.copy()
        XCTAssertTrue(attrStringCopy is NSAttributedString)
        XCTAssertFalse(attrStringCopy is NSMutableAttributedString)
        XCTAssertTrue((attrStringCopy as! NSAttributedString).isEqual(to: originalAttrString))

        let originalMutableAttrString = NSMutableAttributedString(string: string, attributes: attributes)
        let mutableAttrStringCopy = originalMutableAttrString.copy()
        XCTAssertTrue(mutableAttrStringCopy is NSAttributedString)
        XCTAssertFalse(mutableAttrStringCopy is NSMutableAttributedString)
        XCTAssertTrue((mutableAttrStringCopy as! NSAttributedString).isEqual(to: originalMutableAttrString))
    }
    
    func test_mutableCopy() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key") : "attribute.placeholder.value"]

        let originalAttrString = NSAttributedString(string: string, attributes: attributes)
        let attrStringMutableCopy = originalAttrString.mutableCopy()
        XCTAssertTrue(attrStringMutableCopy is NSMutableAttributedString)
        XCTAssertTrue((attrStringMutableCopy as! NSMutableAttributedString).isEqual(to: originalAttrString))

        let originalMutableAttrString = NSMutableAttributedString(string: string, attributes: attributes)
        let mutableAttrStringMutableCopy = originalMutableAttrString.mutableCopy()
        XCTAssertTrue(mutableAttrStringMutableCopy is NSMutableAttributedString)
        XCTAssertTrue((mutableAttrStringMutableCopy as! NSMutableAttributedString).isEqual(to: originalMutableAttrString))
    }
    
    func test_isEqual() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key") : "attribute.placeholder.value"]

        let attrString = NSAttributedString(string: string, attributes: attributes)
        
        let attrString2 = NSAttributedString(string: string, attributes: attributes)
        XCTAssertTrue(attrString.isEqual(to: attrString2))
        
        let mutableAttrString = NSMutableAttributedString(string: string, attributes: attributes)
        XCTAssertTrue(attrString.isEqual(to: mutableAttrString))
        XCTAssertTrue(mutableAttrString.isEqual(to: attrString))
        
        let newAttrs: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key2") : "attribute.placeholder.value2"]
        let newAttrsRange = NSRange(string.startIndex..., in: string)
        mutableAttrString.addAttributes(newAttrs, range: newAttrsRange)
        XCTAssertFalse(attrString.isEqual(to: mutableAttrString))
        XCTAssertFalse(mutableAttrString.isEqual(to: attrString))
    }
    
    func test_archivingRoundtrip() throws {
        let string = try Fixtures.attributedString.make()
        
        let data = NSMutableData()
        let archiver = NSKeyedArchiver(forWritingWith: data)
        archiver.requiresSecureCoding = true
        archiver.encode(string, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()
        
        let unarchiver = NSKeyedUnarchiver(forReadingWith: data as Data)
        unarchiver.requiresSecureCoding = true
        let unarchived = unarchiver.decodeObject(of: NSAttributedString.self, forKey: NSKeyedArchiveRootObjectKey)
        
        XCTAssertNil(unarchiver.error)
        XCTAssertEqual(string, unarchived)
    }
    
    func test_unarchivingFixtures() throws {
        let string = try Fixtures.attributedString.make()
        try Fixtures.attributedString.loadEach { (unarchived, variant) in
            XCTAssertEqual(string, unarchived, "Object loaded from \(variant) didn't match fixture.")
        }
    }
}

fileprivate extension TestNSAttributedString {
    
    func describe(range: NSRange) -> String {
        return "(\(range.location),\(range.length))"
    }
    
    func describe(attr: Any?) -> String {
        if let attr = attr {
            return "\(attr)" + "|"
        } else {
            return "nil" + "|"
        }
    }
    
    func describe(attrs: [NSAttributedString.Key: Any]) -> String {
        if attrs.count > 0 {
            let mapped: [String] = attrs.map({ "\($0.rawValue):\($1)" })
            let sorted: [String] = mapped.sorted(by: { $0 < $1 })
            let joined: String = sorted.joined(separator: ",")
            return "[" + joined + "]"
        } else {
            return "[:]"
        }
    }
}

class TestNSMutableAttributedString : XCTestCase {
    
    func test_initWithString() {
        let string = "Lorem 😀 ipsum dolor sit amet, consectetur adipiscing elit. ⌘ Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit. ಠ_ರೃ"
        let mutableAttrString = NSMutableAttributedString(string: string)
        XCTAssertEqual(mutableAttrString.mutableString, NSMutableString(string: string))
    }
    
    func test_initWithStringAndAttributes() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key") : "attribute.placeholder.value"]
        
        let mutableAttrString = NSMutableAttributedString(string: string, attributes: attributes)
        XCTAssertEqual(mutableAttrString.mutableString, NSMutableString(string: string))
        XCTAssertEqual(mutableAttrString.length, string.utf16.count)
        
        var range = NSRange()
        let attrs = mutableAttrString.attributes(at: 0, effectiveRange: &range)
        guard let value = attrs[NSAttributedString.Key("attribute.placeholder.key")] as? String else {
            XCTAssert(false, "attribute value not found")
            return
        }
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, mutableAttrString.length)
        XCTAssertEqual(value, "attribute.placeholder.value")
        
        let invalidAttribute = mutableAttrString.attribute(NSAttributedString.Key("invalid"), at: 0, effectiveRange: &range)
        XCTAssertNil(invalidAttribute)
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, string.utf16.count)
        
        let attribute = mutableAttrString.attribute(NSAttributedString.Key("attribute.placeholder.key"), at: 0, effectiveRange: &range)
        XCTAssertEqual(range.location, 0)
        XCTAssertEqual(range.length, mutableAttrString.length)
        guard let validAttribute = attribute as? NSString else {
            XCTAssert(false, "attribute not found")
            return
        }
        XCTAssertEqual(validAttribute, "attribute.placeholder.value")
    }
    
    func test_initWithAttributedString() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attributes: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key") : "attribute.placeholder.value"]

        let mutableAttrString = NSMutableAttributedString(string: string, attributes: attributes)
        
        let initializedMutableAttrString = NSMutableAttributedString(attributedString: mutableAttrString)
        XCTAssertTrue(initializedMutableAttrString.isEqual(to: mutableAttrString))
        
        // changing the mutable attr string should not affect the initialized attr string
        mutableAttrString.append(mutableAttrString)
        XCTAssertEqual(initializedMutableAttrString.mutableString, NSMutableString(string: string))
    }
    
    func test_addAttribute() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        let mutableAttrString = NSMutableAttributedString(string: string)
        
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let attrRange1 = NSRange(location: 0, length: 20)
        mutableAttrString.addAttribute(attrKey1, value: attrValue1, range: attrRange1)
        
        let attrValue = mutableAttrString.attribute(attrKey1, at: 10, effectiveRange: nil)
        guard let validAttribute = attrValue as? NSString else {
            XCTAssert(false, "attribute not found")
            return
        }
        XCTAssertEqual(validAttribute, "attribute.placeholder.value1")
    }
    
    func test_addAttributes() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        let mutableAttrString = NSMutableAttributedString(string: string)
        
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let attrRange1 = NSRange(location: 0, length: 20)
        mutableAttrString.addAttribute(attrKey1, value: attrValue1, range: attrRange1)

        let attrs2 = [
            NSAttributedString.Key("attribute.placeholder.key2") : "attribute.placeholder.value2",
            NSAttributedString.Key("attribute.placeholder.key3") : "attribute.placeholder.value3",
        ]
        let attrRange2 = NSRange(location: 0, length: 20)
        mutableAttrString.addAttributes(attrs2, range: attrRange2)
        
        let result = mutableAttrString.attributes(at: 10, effectiveRange: nil) as? [NSAttributedString.Key: String]
        let expectedResult: [NSAttributedString.Key: String] = [
            NSAttributedString.Key("attribute.placeholder.key1") : "attribute.placeholder.value1",
            NSAttributedString.Key("attribute.placeholder.key2") : "attribute.placeholder.value2",
            NSAttributedString.Key("attribute.placeholder.key3") : "attribute.placeholder.value3",
        ]
        XCTAssertEqual(result, expectedResult)
    }
    
    func test_setAttributes() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        let mutableAttrString = NSMutableAttributedString(string: string)
        
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let attrRange1 = NSRange(location: 0, length: 20)
        mutableAttrString.addAttribute(attrKey1, value: attrValue1, range: attrRange1)
        
        let attrs2 = [
            NSAttributedString.Key("attribute.placeholder.key2") : "attribute.placeholder.value2",
            NSAttributedString.Key("attribute.placeholder.key3") : "attribute.placeholder.value3",
        ]
        let attrRange2 = NSRange(location: 0, length: 20)
        mutableAttrString.setAttributes(attrs2, range: attrRange2)
        
        let result = mutableAttrString.attributes(at: 10, effectiveRange: nil) as? [NSAttributedString.Key: String]
        let expectedResult: [NSAttributedString.Key: String] = [
            NSAttributedString.Key("attribute.placeholder.key2") : "attribute.placeholder.value2",
            NSAttributedString.Key("attribute.placeholder.key3") : "attribute.placeholder.value3",
        ]
        XCTAssertEqual(result, expectedResult)
        
        mutableAttrString.setAttributes(nil, range: attrRange2)
        let emptyResult = mutableAttrString.attributes(at: 10, effectiveRange: nil)
        XCTAssertTrue(emptyResult.isEmpty)
    }
    
    func test_replaceCharactersWithString() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let mutableAttrString = NSMutableAttributedString(string: string, attributes: [attrKey1 : attrValue1])

        let replacement = "Sample replacement "
        let replacementRange = NSRange(replacement.startIndex..., in: replacement)
        
        mutableAttrString.replaceCharacters(in: replacementRange, with: replacement)
        
        let expectedString = string.replacingCharacters(in: replacement.startIndex..<replacement.endIndex, with: replacement)
        XCTAssertEqual(mutableAttrString.string, expectedString)
        
        let attrValue = mutableAttrString.attribute(attrKey1, at: 0, effectiveRange: nil)
        guard let validAttribute = attrValue as? NSString else {
            XCTAssert(false, "attribute not found")
            return
        }
        XCTAssertEqual(validAttribute, "attribute.placeholder.value1")
    }

    func test_replaceCharactersWithAttributedString() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus consectetur et sem vitae consectetur. Nam venenatis lectus a laoreet blandit."
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let mutableAttrString = NSMutableAttributedString(string: string, attributes: [attrKey1 : attrValue1])

        let replacement = "Sample replacement "
        let replacementAttrKey = NSAttributedString.Key("attribute.replacement.key")
        let replacementAttributes: [NSAttributedString.Key: Any] = [replacementAttrKey : "attribute.replacement.value"]
        
        let replacementAttrString = NSAttributedString(string: replacement, attributes: replacementAttributes)
        let replacementRange = NSRange(location: 0, length: replacementAttrString.length)
        
        mutableAttrString.replaceCharacters(in: replacementRange, with: replacementAttrString)
        
        let expectedString = string.replacingCharacters(in: replacement.startIndex..<replacement.endIndex, with: replacement)
        XCTAssertEqual(mutableAttrString.string, expectedString)
        
        // the original attribute should be replaced
        XCTAssertNil(mutableAttrString.attribute(attrKey1, at: 0, effectiveRange: nil))
        
        guard let attrValue = mutableAttrString.attribute(replacementAttrKey, at: 0, effectiveRange: nil) as? NSString else {
            XCTAssert(false, "attribute not found")
            return
        }
        XCTAssertEqual(attrValue, "attribute.replacement.value")
    }

    func test_insert() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let mutableAttrString = NSMutableAttributedString(string: string, attributes: [attrKey1 : attrValue1])

        let insertString = "Sample insertion. "
        let insertAttrKey = NSAttributedString.Key("attribute.insertion.key")
        let insertAttributes: [NSAttributedString.Key: Any] = [insertAttrKey : "attribute.insertion.value"]
        let insertAttrString = NSAttributedString(string: insertString, attributes: insertAttributes)
        
        mutableAttrString.insert(insertAttrString, at: 0)
        
        let expectedString = insertString + string
        XCTAssertEqual(mutableAttrString.string, expectedString)
        
        let insertedAttributes = mutableAttrString.attributes(at: 0, effectiveRange: nil) as? [NSAttributedString.Key: String]
        let expectedInserted = [insertAttrKey : "attribute.insertion.value"]
        XCTAssertEqual(insertedAttributes, expectedInserted)
        
        let originalAttributes = mutableAttrString.attributes(at: insertAttrString.length, effectiveRange: nil) as? [NSAttributedString.Key: String]
        let expectedOriginal = [attrKey1 : attrValue1]
        XCTAssertEqual(originalAttributes, expectedOriginal)
    }

    func test_append() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let mutableAttrString = NSMutableAttributedString(string: string, attributes: [attrKey1 : attrValue1])
        
        let appendString = " Sample appending."
        let appendAttrKey = NSAttributedString.Key("attribute.appending.key")
        let appendAttributes : [NSAttributedString.Key: Any] = [appendAttrKey : "attribute.appending.value"]
        let appendAttrString = NSAttributedString(string: appendString, attributes: appendAttributes)
        
        mutableAttrString.append(appendAttrString)
        
        let expectedString = string + appendString
        XCTAssertEqual(mutableAttrString.string, expectedString)
        
        let originalAttributes = mutableAttrString.attributes(at: 0, effectiveRange: nil) as? [NSAttributedString.Key: String]
        let expectedOriginal = [attrKey1 : attrValue1]
        XCTAssertEqual(originalAttributes, expectedOriginal)
        
        let appendedAttributes = mutableAttrString.attributes(at: string.utf16.count, effectiveRange: nil) as? [NSAttributedString.Key: String]
        let expectedAppended = [appendAttrKey : "attribute.appending.value"]
        XCTAssertEqual(appendedAttributes, expectedAppended)
    }

    func test_deleteCharacters() {
        let string = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attrKey1 = NSAttributedString.Key("attribute.placeholder.key1")
        let attrValue1 = "attribute.placeholder.value1"
        let mutableAttrString = NSMutableAttributedString(string: string, attributes: [attrKey1 : attrValue1])

        let deleteRange = NSRange(location: 0, length: 10)
        mutableAttrString.deleteCharacters(in: deleteRange)
        
        let expectedString = String(string[string.index(string.startIndex, offsetBy: 10)...])
        XCTAssertEqual(mutableAttrString.string, expectedString)
        
        let expectedLongestEffectiveRange = NSRange(expectedString.startIndex..., in: expectedString)
        var longestEffectiveRange = NSRange()
        let searchRange = NSRange(location: 0, length: mutableAttrString.length)
        guard let value = mutableAttrString.attribute(attrKey1, at: 0, longestEffectiveRange: &longestEffectiveRange, in: searchRange) as? NSString else {
            XCTAssert(false, "attribute not found")
            return
        }
        XCTAssertEqual(value, "attribute.placeholder.value1")
        XCTAssertEqual(longestEffectiveRange.location, expectedLongestEffectiveRange.location)
        XCTAssertEqual(longestEffectiveRange.length, expectedLongestEffectiveRange.length)
    }
    
    func test_setAttributedString() {
        let string1 = "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
        let attributes1: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key1") : "attribute.placeholder.value1"]
        let mutableAttrString = NSMutableAttributedString(string: string1, attributes: attributes1)
        
        let string2 = "Sample set attributed string."
        let attributes2: [NSAttributedString.Key: Any] = [NSAttributedString.Key("attribute.placeholder.key2") : "attribute.placeholder.value2"]
        let replacementAttrString = NSMutableAttributedString(string: string2, attributes: attributes2)
        
        mutableAttrString.setAttributedString(replacementAttrString)
        XCTAssertTrue(mutableAttrString.isEqual(to: replacementAttrString))
        
        // changing the replacement attr string should not affect the replaced attr string
        replacementAttrString.append(replacementAttrString)
        XCTAssertEqual(mutableAttrString.string, string2)
    }
    
    func test_editsGoThroughReplaceCharacters() {
        let attrKey = NSAttributedString.Key("attribute.placeholder.key")
        let attributed = NSAttributedString(string: "cd", attributes: [attrKey : "attribute.placeholder.value"])

        let appended = RecordingMutableAttributedString(string: "ab")
        appended.append(attributed)
        XCTAssertEqual(appended.string, "abcd")
        XCTAssertEqual(appended.edits, ["(2,0) attributed cd"])

        let inserted = RecordingMutableAttributedString(string: "ab")
        inserted.insert(attributed, at: 1)
        XCTAssertEqual(inserted.string, "acdb")
        XCTAssertEqual(inserted.edits, ["(1,0) attributed cd"])

        let deleted = RecordingMutableAttributedString(string: "abc")
        deleted.deleteCharacters(in: NSRange(location: 1, length: 1))
        XCTAssertEqual(deleted.string, "ac")
        XCTAssertEqual(deleted.edits, ["(1,1) string "])

        let replaced = RecordingMutableAttributedString(string: "abc")
        replaced.setAttributedString(attributed)
        XCTAssertEqual(replaced.string, "cd")
        XCTAssertEqual(replaced.edits, ["(0,3) attributed cd"])
        XCTAssertEqual(replaced.attribute(attrKey, at: 0, effectiveRange: nil) as? String, "attribute.placeholder.value")
    }

    func test_archivingRoundtrip() throws {
        let string = try Fixtures.mutableAttributedString.make()
        
        let data = NSMutableData()
        let archiver = NSKeyedArchiver(forWritingWith: data)
        archiver.requiresSecureCoding = true
        archiver.encode(string, forKey: NSKeyedArchiveRootObjectKey)
        archiver.finishEncoding()
        
        let unarchiver = NSKeyedUnarchiver(forReadingWith: data as Data)
        unarchiver.requiresSecureCoding = true
        let unarchived = unarchiver.decodeObject(of: NSMutableAttributedString.self, forKey: NSKeyedArchiveRootObjectKey)
        
        XCTAssertNil(unarchiver.error)
        XCTAssertEqual(string, unarchived)
    }
    
    func test_unarchivingFixtures() throws {
        let mutableString = try Fixtures.mutableAttributedString.make()
        try Fixtures.mutableAttributedString.loadEach { (unarchived, variant) in
            XCTAssertEqual(mutableString, unarchived, "Object loaded from \(variant) didn't match fixture.")
        }
    }

    let extendReplaceString = "12345"
    let reductReplaceString = "0"
    let extendAttributedReplaceString = NSAttributedString(string: "12345", attributes: [.init("Bold"): true])
    let reductAttributedReplaceString = NSAttributedString(string: "0", attributes: [.init("Bold"): true])
    
    func test_direct_attribute_enumeration_with_extend_attributed_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttribute(.init("Font"), in: NSRange(location: 0, length: attrString.length), options: [], using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: extendAttributedReplaceString)
        })
        XCTAssertEqual(attrString.debugDescription,
                """
                12345{
                    Bold = true;
                }
                """)
    }
    
    func test_reverse_attribute_enumeration_with_extend_attributed_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttribute(.init("Font"), in: NSRange(location: 0, length: attrString.length), options: .reverse, using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: extendAttributedReplaceString)
        })
        XCTAssertEqual(attrString.debugDescription,
                """
                123455123451234512345{
                    Bold = true;
                }
                """)
    }
    
    func test_direct_attributes_enumeration_with_extend_attributed_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttributes(in: NSRange(location: 0, length: attrString.length), options: [], using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: extendAttributedReplaceString)
        })

        XCTAssertEqual(attrString.debugDescription,
                """
                123451234512345123451234512345{
                    Bold = true;
                }
                """)
    }
    
    func test_reverse_attributes_enumeration_with_extend_attributed_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttributes(in: NSRange(location: 0, length: attrString.length), options: .reverse, using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: extendAttributedReplaceString)
        })
        XCTAssertEqual(attrString.debugDescription,
                """
                123451234512345123451234512345{
                    Bold = true;
                }
                """)
    }
    
    func test_direct_attribute_enumeration_with_reduct_attributed_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttribute(.init("Font"), in: NSRange(location: 0, length: attrString.length), options: [], using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: reductAttributedReplaceString)
        })
        XCTAssertEqual(attrString.debugDescription,
                """
                0{
                    Bold = true;
                }
                """)
    }
    
    func test_reverse_attribute_enumeration_with_reduct_attributed_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttribute(.init("Font"), in: NSRange(location: 0, length: attrString.length), options: .reverse, using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: reductAttributedReplaceString)
        })
        XCTAssertEqual(attrString.debugDescription,
                """
                0{
                    Bold = true;
                }
                """)
    }
    
    func test_direct_attributes_enumeration_with_reduct_attributed_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttributes(in: NSRange(location: 0, length: attrString.length), options: [], using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: reductAttributedReplaceString)
        })
        XCTAssertEqual(attrString.debugDescription,
                """
                000000{
                    Bold = true;
                }
                """)
    }
    
    func test_reverse_attributes_enumeration_with_reduct_attributed_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttributes(in: NSRange(location: 0, length: attrString.length), options: .reverse, using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: reductAttributedReplaceString)
        })
        XCTAssertEqual(attrString.debugDescription,
                """
                000000{
                    Bold = true;
                }
                """)
    }
    
    func test_direct_attribute_enumeration_with_extend_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttribute(.init("Font"), in: NSRange(location: 0, length: attrString.length), options: [], using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: extendReplaceString)
        })
        XCTAssertEqual(attrString.debugDescription,
                """
                12345{
                }12345{
                    Font = Helvetica;
                    Size = 123;
                }12345{
                    Font = Times;
                    Size = 456;
                }12345{
                    Font = Helvetica;
                    Size = 123;
                }12345{
                    Font = Times;
                    Size = 456;
                }12345{
                }
                """)
    }
    
    func test_reverse_attribute_enumeration_with_extend_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttribute(.init("Font"), in: NSRange(location: 0, length: attrString.length), options: .reverse, using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: extendReplaceString)
        })

        XCTAssertEqual(attrString.debugDescription,
                """
                12345{
                }12345{
                    Font = Helvetica;
                    Size = 123;
                }12345{
                    Font = Times;
                    Size = 456;
                }12345{
                    Font = Helvetica;
                    Size = 123;
                }12345{
                    Font = Times;
                    Size = 456;
                }12345{
                }
                """)
    }
    
    func test_direct_attributes_enumeration_with_extend_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttributes(in: NSRange(location: 0, length: attrString.length), options: [], using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: extendReplaceString)
        })

        XCTAssertEqual(attrString.debugDescription,
                """
                12345{
                }12345{
                    Font = Helvetica;
                    Size = 123;
                }12345{
                    Font = Times;
                    Size = 456;
                }12345{
                    Font = Helvetica;
                    Size = 123;
                }12345{
                    Font = Times;
                    Size = 456;
                }12345{
                }
                """)
    }
    
    func test_reverse_attributes_enumeration_with_extend_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttributes(in: NSRange(location: 0, length: attrString.length), options: .reverse, using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: extendReplaceString)
        })

        XCTAssertEqual(attrString.debugDescription,
                """
                12345{
                }12345{
                    Font = Helvetica;
                    Size = 123;
                }12345{
                    Font = Times;
                    Size = 456;
                }12345{
                    Font = Helvetica;
                    Size = 123;
                }12345{
                    Font = Times;
                    Size = 456;
                }12345{
                }
                """)
    }
    
    func test_direct_attribute_enumeration_with_reduct_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttribute(.init("Font"), in: NSRange(location: 0, length: attrString.length), options: [], using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: reductReplaceString)
        })

        XCTAssertEqual(attrString.debugDescription,
        """
        0{
        }0{
            Font = Helvetica;
            Size = 123;
        }0{
            Font = Times;
            Size = 456;
        }0{
            Font = Helvetica;
            Size = 123;
        }0{
            Font = Times;
            Size = 456;
        }0{
        }
        """)
    }
    
    func test_reverse_attribute_enumeration_with_reduct_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttribute(.init("Font"), in:  NSRange(location: 0, length: attrString.length), options: .reverse, using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: reductReplaceString)
        })

        XCTAssertEqual(attrString.debugDescription,
        """
        0{
        }0{
            Font = Helvetica;
            Size = 123;
        }0{
            Font = Times;
            Size = 456;
        }0{
            Font = Helvetica;
            Size = 123;
        }0{
            Font = Times;
            Size = 456;
        }0{
        }
        """)
    }
    
    // Direct Attributes Enumeration With Reduction Replace
    func test_direct_attributes_enumeration_with_reduct_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttributes(in:NSRange(location: 0, length: attrString.length), options: [], using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: reductReplaceString)
        })

        XCTAssertEqual(attrString.debugDescription,
        """
        0{
        }0{
            Font = Helvetica;
            Size = 123;
        }0{
            Font = Times;
            Size = 456;
        }0{
            Font = Helvetica;
            Size = 123;
        }0{
            Font = Times;
            Size = 456;
        }0{
        }
        """)
    }
    
    // Reverse Attributes Enumeration With Reduction Replace
    func test_reverse_attributes_enumeration_with_reduct_replace() throws {
        let attrString = try Fixtures.mutableAttributedString.make()
        attrString.enumerateAttributes(in: NSRange(location: 0, length: attrString.length), options: .reverse, using: { value, range, stop in
            attrString.replaceCharacters(in: range, with: reductReplaceString)
        })

        XCTAssertEqual(attrString.debugDescription,
        """
        0{
        }0{
            Font = Helvetica;
            Size = 123;
        }0{
            Font = Times;
            Size = 456;
        }0{
            Font = Helvetica;
            Size = 123;
        }0{
            Font = Times;
            Size = 456;
        }0{
        }
        """)
    }
}

/// Records the edits that reach `replaceCharacters(in:with:)`, as a subclass such as a text storage sees them.
private class RecordingMutableAttributedString : NSMutableAttributedString {
    var edits: [String] = []

    override func replaceCharacters(in range: NSRange, with str: String) {
        edits.append("(\(range.location),\(range.length)) string \(str)")
        super.replaceCharacters(in: range, with: str)
    }

    override func replaceCharacters(in range: NSRange, with attrString: NSAttributedString) {
        edits.append("(\(range.location),\(range.length)) attributed \(attrString.string)")
        super.replaceCharacters(in: range, with: attrString)
    }
}
