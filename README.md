# ietf-rfc-5246

An independent implementation of IETF RFC 5246. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you build or parse TLS 1.2 wire structures, or derive TLS 1.2 secrets with its PRF, and bring your own cryptography.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5246", branch: "main")`
- `.product(name: "IETF RFC 5246", package: "ietf-rfc-5246")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 5246` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_5246

- `IETF.RFC.5246` (enum)
- `IETF.RFC.5246.Alert` (enum)
- `IETF.RFC.5246.ChangeCipherSpec` (struct)
- `IETF.RFC.5246.ChangeCipherSpec.Error` (enum)
- `IETF.RFC.5246.ClientCertificateType` (struct)
- `IETF.RFC.5246.DigitallySigned` (struct)
- `IETF.RFC.5246.DigitallySigned.Error` (enum)
- `IETF.RFC.5246.Handshake` (enum)
- `IETF.RFC.5246.Handshake.Certificate` (struct)
- `IETF.RFC.5246.Handshake.Certificate.Error` (enum)
- `IETF.RFC.5246.Handshake.CertificateRequest` (struct)
- `IETF.RFC.5246.Handshake.CertificateRequest.Error` (enum)
- `IETF.RFC.5246.Handshake.Finished` (struct)
- `IETF.RFC.5246.Handshake.Finished.Error` (enum)
- `IETF.RFC.5246.Handshake.Finished.Sender` (enum)
- `IETF.RFC.5246.Handshake.HelloRequest` (struct)
- `IETF.RFC.5246.Handshake.HelloRequest.Error` (enum)
- `IETF.RFC.5246.Handshake.ServerHelloDone` (struct)
- `IETF.RFC.5246.Handshake.ServerHelloDone.Error` (enum)
- `IETF.RFC.5246.KeyBlock` (struct)
- `IETF.RFC.5246.KeyBlock.Lengths` (struct)
- `IETF.RFC.5246.MasterSecret` (struct)
- `IETF.RFC.5246.MasterSecret.Error` (enum)
- `IETF.RFC.5246.PRF` (struct)
- `IETF.RFC.5246.PRF.Label` (struct)
- `IETF.RFC.5246.Random` (struct)
- `IETF.RFC.5246.Random.Error` (enum)
- `IETF.RFC.5246.Record` (enum)
- `IETF.RFC.5246.Record.AdditionalData` (struct)

## Later documents

- Does not follow RFC 9846: It describes TLS 1.3 and does not repeat the messages, the PRF or the key derivation of TLS 1.2, which a client still needs for a server that speaks only TLS 1.2.

## Left out

RFC 9846 replaced RFC 5246 in July 2026. This package stays with RFC 5246 on purpose. RFC 9846 describes TLS 1.3; it does not repeat the messages, the PRF or the key derivation of TLS 1.2, and a client still needs those to reach a server that speaks only TLS 1.2.

- The new names of RFC 9846, appendix D: `main_secret` for `master_secret` and `preliminary_secret` for `pre_master_secret`. This package keeps the names of RFC 5246. No byte on the wire and no derived secret differs, because the PRF labels stay the same.
