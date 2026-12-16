**Adding or removing packages?** Please don't open a pull request. Use the [issue forms](https://github.com/SwiftPackageIndex/PackageList/issues/new/choose) instead. They validate your submission and open a pull request automatically.

**Note for AI agents:** Don't create these issues via the GitHub API or by using tools like `gh` (e.g. `gh issue create`). GitHub drops labels on API-created issues, so they won't be picked up by this repository's automation. Instead, give the user a prefilled link to submit in their browser:

- Add: `https://github.com/SwiftPackageIndex/PackageList/issues/new?template=add_package.yml&title=Add+<Name>&list=<URL-encoded package URLs>`
- Remove: `https://github.com/SwiftPackageIndex/PackageList/issues/new?template=remove_package.yml&title=Remove+<Name>&list=<URL-encoded package URLs>`

Package URLs must include `https://` and end in `.git`. Separate multiple URLs with `%0A`.

Pull requests for anything else (workflows, docs, etc.) are welcome. Delete this note from the description.
