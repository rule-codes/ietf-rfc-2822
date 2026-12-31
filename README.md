# ietf-rfc-2822

An independent implementation of IETF RFC 2822. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you read or write Internet messages in the RFC 2822 format: addresses, the date-time, message IDs, the header fields and the body.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-2822", branch: "main")`
- `.product(name: "IETF RFC 2822", package: "ietf-rfc-2822")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 2822` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_2822

- `IETF.RFC.2822` (enum)
- `IETF.RFC.2822.AddrSpec` (struct)
- `IETF.RFC.2822.AddrSpec.Domain` (struct)
- `IETF.RFC.2822.AddrSpec.Error` (enum)
- `IETF.RFC.2822.AddrSpec.Parse` (struct)
- `IETF.RFC.2822.AddrSpec.Parse.Body` (typealias)
- `IETF.RFC.2822.AddrSpec.Parse.Error` (enum)
- `IETF.RFC.2822.AddrSpec.Parse.Failure` (typealias)
- `IETF.RFC.2822.AddrSpec.Parse.Output` (struct)
- `IETF.RFC.2822.Address` (struct)
- `IETF.RFC.2822.Address.Error` (enum)
- `IETF.RFC.2822.Address.Kind` (enum)
- `IETF.RFC.2822.Fields` (struct)
- `IETF.RFC.2822.Fields.Error` (enum)
- `IETF.RFC.2822.Mailbox` (struct)
- `IETF.RFC.2822.Mailbox.Error` (enum)
- `IETF.RFC.2822.Mailbox.Parse` (struct)
- `IETF.RFC.2822.Mailbox.Parse.Body` (typealias)
- `IETF.RFC.2822.Mailbox.Parse.Error` (enum)
- `IETF.RFC.2822.Mailbox.Parse.Failure` (typealias)
- `IETF.RFC.2822.Mailbox.Parse.Output` (struct)
- `IETF.RFC.2822.Message` (struct)
- `IETF.RFC.2822.Message.Body` (struct)
- `IETF.RFC.2822.Message.Body.Error` (enum)
- `IETF.RFC.2822.Message.Error` (enum)
- `IETF.RFC.2822.Message.ID` (struct)
- `IETF.RFC.2822.Message.ID.Error` (enum)
- `IETF.RFC.2822.Message.Path` (struct)
- `IETF.RFC.2822.Message.Path.Error` (enum)
- `IETF.RFC.2822.Message.Received` (struct)
- `IETF.RFC.2822.Message.Received.Error` (enum)
- `IETF.RFC.2822.Message.Received.NameValuePair` (struct)
- `IETF.RFC.2822.Message.Received.NameValuePair.Error` (enum)
- `IETF.RFC.2822.Message.ResentBlock` (struct)
- `IETF.RFC.2822.Message.ResentBlock.Error` (enum)
- `IETF.RFC.2822.Parse` (enum)
- `IETF.RFC.2822.Timestamp` (struct)
- `IETF.RFC.2822.Timestamp.DayOfWeek` (enum)
- `IETF.RFC.2822.Timestamp.Error` (enum)
- `IETF.RFC.2822.Timestamp.Month` (enum)
- `IETF.RFC.2822.Timestamp.Zone` (enum)
