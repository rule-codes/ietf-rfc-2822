extension IETF.RFC.`2822`.AddrSpec.Parse {
    @frozen public struct Output {
        public let localPart: Input
        public let domain: Input

        @inlinable
        public init(localPart: Input, domain: Input) {
            self.localPart = localPart
            self.domain = domain
        }
    }
}

extension IETF.RFC.`2822`.AddrSpec.Parse.Output: Swift.Equatable where Input: Swift.Equatable {}
extension IETF.RFC.`2822`.AddrSpec.Parse.Output: Swift.Hashable where Input: Swift.Hashable {}
