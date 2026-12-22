# ietf-rfc-5246

Use this package when you build or parse TLS 1.2 wire structures, or derive TLS 1.2 secrets with its PRF, and bring your own cryptography.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5246", branch: "main")`
- `.product(name: "IETF RFC 5246", package: "ietf-rfc-5246")`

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
