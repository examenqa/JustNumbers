# Public SQLCipher compatibility fixture

`sqlcipher-4.17.0.sqlite` was generated locally with sqlite3 3.5.0 / SQLCipher
4.17.0 before the native update. Its key is **32 bytes of decimal 17** (hex `11`
repeated 32 times). It contains one synthetic note, not a ledger or private data.

`tool/create_cipher_fixture.dart` documents generation and refuses to overwrite
the existing fixture or generate a replacement with another engine version.
Regression tests always modify a temporary copy. Keep this original so an updated
engine is tested against a real older encrypted file, not a fixture regenerated
with the new engine.
