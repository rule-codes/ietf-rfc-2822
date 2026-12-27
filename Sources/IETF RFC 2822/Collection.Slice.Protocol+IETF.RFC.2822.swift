public import Parser

extension Collection.Slice.`Protocol` where Element == UInt8 {

    @inlinable
    mutating func removePrefix(while accepts: (UInt8) -> Bool) -> Self {
        var end = startIndex
        while end < endIndex, accepts(self[end]) { formIndex(after: &end) }
        let prefix = self[..<end]
        self = self[end...]
        return prefix
    }

    @inlinable
    mutating func removeFirst(ifEqual octet: UInt8) -> Bool {
        var isFirst = true
        let removed = removePrefix { candidate in
            defer { isFirst = false }
            return isFirst && candidate == octet
        }
        return !removed.isEmpty
    }

    @inlinable
    mutating func removePrefix(beforeLast octet: UInt8) -> Self? {
        var remaining = 0
        var scan = self
        while !scan.isEmpty {
            _ = scan.removePrefix { $0 != octet }
            if scan.removeFirst(ifEqual: octet) { remaining &+= 1 }
        }
        guard remaining > 0 else { return nil }
        return removePrefix { candidate in
            if candidate == octet { remaining &-= 1 }
            return remaining > 0
        }
    }
}
