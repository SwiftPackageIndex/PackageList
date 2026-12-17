# Notes for AI agents and automated tools

## Adding or removing packages

All package additions and removals must go through GitHub issue forms. A workflow (`.github/workflows/issues.yml`) validates the submission and opens a pull request automatically. It only runs when the form's label (`Add Package` or `Remove Package`) is on the issue.

**Don't create these issues via the API or by using a tool such as `gh`** (e.g. `gh issue create`), and don't open a pull request that edits `packages.json` directly. GitHub drops labels on issues created through the API by anyone without triage rights, so those issues won't be processed. Instead, give the user a prefilled link to submit in their browser:

- Add: `https://github.com/SwiftPackageIndex/PackageList/issues/new?template=add_package.yml&title=Add+<Name>&list=<URL-encoded package URLs>`
- Remove: `https://github.com/SwiftPackageIndex/PackageList/issues/new?template=remove_package.yml&title=Remove+<Name>&list=<URL-encoded package URLs>`

Example (two packages):

```
https://github.com/SwiftPackageIndex/PackageList/issues/new?template=add_package.yml&title=Add+LeftPad+and+Arena&list=https%3A%2F%2Fgithub.com%2Fdaveverwer%2FLeftPad.git%0Ahttps%3A%2F%2Fgithub.com%2Ffinestructure%2FArena.git
```

### Form details

| Form | Template file | Label applied | Package list field id |
| --- | --- | --- | --- |
| Add Package(s) | `.github/ISSUE_TEMPLATE/add_package.yml` | `Add Package` | `list` |
| Remove Package(s) | `.github/ISSUE_TEMPLATE/remove_package.yml` | `Remove Package` | `list` |

- The `list` field is a textarea that takes one package URL per line. URL-encode the value and separate multiple URLs with `%0A`.
- Package URLs must include the protocol (`https://`) and end in `.git`, e.g. `https://github.com/daveverwer/LeftPad.git`.
- The remove form also has an optional `notes` field and an ownership checkbox, which the user should fill in themselves.
- See `add_package.yml` for the full list of requirements a package must meet.

## Other changes

Pull requests for anything else (workflows, docs, etc.) are welcome.
