# proptest example: two bugs from a real log tool

- `short_label` cut text at byte 20 and panicked inside a multi-byte character.
- `Severity::Unknown` sorted above `Fatal`, so lines with no level looked severe.

The `bug` feature turns the original code back on.

```sh
cargo test                    # 3 tests pass
cargo test --features bug     # 3 tests fail; this is expected
```

See the [proptest note](../../notes/proptest.md).
