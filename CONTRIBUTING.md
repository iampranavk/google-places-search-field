# Contributing to google_places_search_field

Thanks for taking the time to contribute! Bug reports, fixes, docs and ideas are all welcome. This guide explains how to get your change merged smoothly.

## Table of contents

- [Code of conduct](#code-of-conduct)
- [Ways to contribute](#ways-to-contribute)
- [Reporting bugs](#reporting-bugs)
- [Suggesting features](#suggesting-features)
- [Security issues](#security-issues)
- [Development setup](#development-setup)
- [Making changes](#making-changes)
- [Pull request checklist](#pull-request-checklist)
- [Review and release](#review-and-release)
- [License](#license)

## Code of conduct

Be respectful and constructive. Harassment, personal attacks or discriminatory language aren't tolerated in issues, pull requests or discussions. Assume good intent, and keep feedback about the code, not the person.

## Ways to contribute

- Report a bug or a confusing behaviour
- Improve the README, dartdoc comments or the example app
- Fix an open issue (look for the `good first issue` and `help wanted` labels)
- Propose and build a new feature, after discussing it in an issue first

## Reporting bugs

Before opening an issue, search the [existing issues](https://github.com/iampranavk/google-places-search-field/issues) to avoid duplicates.

A good bug report includes:

- **Package version** and **Flutter version** (`flutter --version`)
- **Platform**: Android, iOS, web, macOS or Windows, and the OS version
- **API version**: `PlacesApiVersion.v1` or `legacy`
- **Steps to reproduce**, ideally with a minimal code sample
- **Expected vs actual behaviour**
- **Logs**: any `Places autocomplete failed` or `Place details failed` lines from the debug console
- Screenshots or a screen recording, if it's a UI issue

> ⚠️ **Never include your API key** in issues, code samples, logs or screenshots. If you posted one by mistake, delete the key in the Google Cloud Console and create a new one.

## Suggesting features

Open an issue describing:

- The problem or use case, not just the solution
- How you'd expect the API to look (a short code sample helps)
- Whether you'd like to build it yourself

Please wait for a reply before starting on a big change. It saves you from writing code that might not fit the package's direction.

## Security issues

Don't report security problems in public issues. Use [GitHub's private vulnerability reporting](https://github.com/iampranavk/google-places-search-field/security/advisories/new) instead, and we'll reply as soon as we can.

## Development setup

1. **Fork** the repository and clone your fork:

   ```bash
   git clone https://github.com/<your-username>/google-places-search-field.git
   cd google-places-search-field
   ```

2. **Install dependencies:**

   ```bash
   flutter pub get
   cd example && flutter pub get
   ```

3. **Get a Google API key** with **Places API (New)** enabled, restricted to the Places API. Use a separate test key, not one from a production app.

4. **Run the example** and pass the key at run time, so it never ends up in the code:

   ```bash
   cd example
   flutter run --dart-define=PLACES_API_KEY=your_key_here
   ```

   Run it on every platform your change affects: a phone or simulator, Chrome (`-d chrome`) and desktop (`-d macos` or `-d windows`).

## Making changes

### Branches

Create a branch from `main` with a short, descriptive name:

- `fix/web-selection`
- `feat/keyboard-navigation`
- `docs/readme-filters`

### Commits

Write clear commit messages in the imperative mood. [Conventional Commits](https://www.conventionalcommits.org/) are preferred:

```
fix: return coordinates when selecting a suggestion on web
feat: add suggestionBuilder for custom rows
docs: explain app-restricted API keys
```

Keep each commit focused. Reference the issue when there is one, e.g. `fixes #12`.

### Code style

- Format with `dart format .`
- `flutter analyze` must pass with **no warnings or infos**
- Follow the existing structure and naming in the file you're editing
- Every public class, parameter and method needs a dartdoc comment (`///`) explaining what it does and its default
- Don't add new dependencies unless there's no reasonable alternative; explain why in the PR
- Keep the package working with `material_ui`; don't import `package:flutter/material.dart`

### Backwards compatibility

This package is used in production apps, so:

- New parameters must be **optional** with a default that keeps today's behaviour
- Don't rename or remove public APIs in a minor release. If something must change, deprecate it first with `@Deprecated('Use X instead')`
- Behaviour changes that users will notice must be noted in the changelog

### Tests

- Add or update tests in `test/` for any logic change
- Use the `httpClient` parameter to inject a mock client, so tests never call Google
- Run all tests before pushing:

  ```bash
  flutter test
  ```

### Documentation

- Update the **README** if you add or change a public option
- Add your change to **CHANGELOG.md** under an `## Unreleased` heading, in the right group: `Added`, `Changed`, `Fixed` or `Removed`
- Update the **example app** if the change is visual or adds a new option

## Pull request checklist

Before opening your pull request, check that:

- [ ] The branch is up to date with `main`
- [ ] `dart format .` has been run
- [ ] `flutter analyze` shows no issues
- [ ] `flutter test` passes
- [ ] The example app was tested on the affected platforms
- [ ] Public APIs have dartdoc comments
- [ ] README and CHANGELOG are updated
- [ ] No API keys, secrets or personal data are in the code, commits or screenshots

In the PR description, explain **what** changed, **why**, and **how you tested it**. Screenshots or a short recording are very helpful for UI changes. Keep pull requests small: one fix or feature per PR is much quicker to review.

## Review and release

- A maintainer will review your PR, usually within a week. You may be asked for changes; that's a normal part of the process.
- Once approved, the PR is squash-merged into `main`.
- Releases follow [semantic versioning](https://semver.org/):
  - **Patch** (`3.3.1`): bug fixes only
  - **Minor** (`3.4.0`): new features, fully backwards compatible
  - **Major** (`4.0.0`): breaking changes
- The maintainer publishes new versions to pub.dev. Contributors don't need to bump the version in `pubspec.yaml`.

## License

By contributing, you agree that your contributions are licensed under the [BSD-3-Clause License](LICENSE) that covers this project.

Thank you for helping make this package better! 🙌
