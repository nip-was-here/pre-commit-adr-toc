# ADR Table of content Pre-commit Hook

Repo with pre-commit hook as shell script to auto-generate ADR Table of content

## Usage

### Pre-commit

Add to your `.pre-commit-config.yaml`:

```yaml
repos:
- repo: https://github.com/nip-was-here/pre-commit-adr-toc
  rev: <latest-release-version>
  hooks:
    - id: adr-toc
      name: ADR Table of Content
      language: unsupported_script
      entry: adr-toc.sh
      pass_filenames: false
      files: '^doc/adr/(?!README\.md$).*\.md$'
      args: [
        "-f", "doc/adr/README.md"
      ]
```

## Dir structure

- [`/adr-toc.sh`](./adr-toc.sh) - Main shell script
- [`/doc/`](./doc/) - Docs directory
- [`/LICENSE`](./LICENSE) - License file
- [`/NOTICE`](./NOTICE) - License file
- [`/README.md`](./README.md) - Current file

## Additional tools

### ADR

It's helpful for maintain decisions about this repo

[Table of ADR's content](./doc/adr/README.md)

### Pre-commit

It's helpful for being stuff here structured and up-to-date

### Semantic release

It's helpful for being stuff here versioned and up-to-date

## License

This project is licensed under the Apache License 2.0 - see the [LICENSE](./LICENSE) file for details.
