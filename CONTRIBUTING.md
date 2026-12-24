# Contributing to Formal Verification 101

Thank you for your time! This repo is a learning-in-public notebook: notes on formal verification tools, small runnable examples, and a site and an e-book built from the notes.

## Report a problem or suggest a note

Open an [issue](https://github.com/jellydn/formal-verification-101/issues). Include:

- the page or example, and what is wrong or missing;
- for an example: the commands you ran, the output, and your tool versions;
- for a new tool: a link to its docs, and what you tried with it.

## Pull requests

1. Fork the repo and make a branch from `main`.
2. Make your change. For a new tool note, follow "Add a note" in the [README](README.md).
3. Run the checks for what you changed:

   ```sh
   ./scripts/build-docs.sh      # strict site build (pip install -r requirements-docs.txt)
   ./scripts/build-book.sh      # EPUB and PDF (needs Python 3.9+, pandoc, and typst; epubcheck is optional)
   ```

   For an example, run its commands from the README. Every example must show that its check can fail.

4. Open a pull request with a "What, Why, How" description.

## Writing rules

- Write in ASD-STE100 Simplified Technical English: short sentences, active voice, one idea per sentence.
- Keep only technical lessons. Do not add secrets, private project names, or business details.
- Link to articles and videos. Do not copy third-party content into the notes.
- Do not use raw HTML in Markdown. Put text such as `<module>` in backticks.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/), such as `docs: add a Kani note` or `ci: pin pandoc`. The release notes come from these messages.

## Release

A maintainer pushes a version tag from `main`:

```sh
git tag v0.1.0
git push origin v0.1.0
```

The `release` workflow then writes the release notes with [changelogithub](https://github.com/antfu/changelogithub) and attaches the EPUB, the PDF, `SHA256SUMS.txt`, and the OPDS catalog. The site then serves these release files, so the book on the site changes only at a release.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE).
