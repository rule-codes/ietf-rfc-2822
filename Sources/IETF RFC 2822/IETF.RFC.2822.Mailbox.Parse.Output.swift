extension IETF.RFC.`2822`.Mailbox.Parse {
    @frozen public struct Output {
        public let displayName: Input?
        public let localPart: Input
        public let domain: Input

        @inlinable
        public init(displayName: Input?, localPart: Input, domain: Input) {
            self.displayName = displayName
            self.localPart = localPart
            self.domain = domain
        }
    }
}

extension IETF.RFC.`2822`.Mailbox.Parse.Output: Swift.Equatable where Input: Swift.Equatable {}
extension IETF.RFC.`2822`.Mailbox.Parse.Output: Swift.Hashable where Input: Swift.Hashable {}
