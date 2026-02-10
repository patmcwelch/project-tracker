# Contributing to Project Tracker System

Thanks for your interest in contributing! This is a personal tool that has been open-sourced, and contributions are welcome.

## Getting Started

1. **Fork the repository** on GitHub
2. **Clone your fork** locally
3. **Create a branch** for your feature: `git checkout -b feature/my-feature`
4. **Test your changes** with your own project data
5. **Submit a pull request**

## Development Setup

```bash
# Clone the repo
git clone https://github.com/yourusername/project-tracker-system.git
cd project-tracker-system

# Install locally (for testing)
./install.sh --projects-dir ~/test-projects

# Test the tools
project-view
session-hours
```

## Code Style

- **Shell scripts**: Follow Google Shell Style Guide
- **Indentation**: 2 spaces (no tabs)
- **Comments**: Explain *why*, not *what*
- **Functions**: Document complex functions with comments

## Testing

- Test on **macOS** (primary platform)
- Test with **bash 3.2+** (macOS default)
- Verify **Python 3** compatibility for token/session scripts
- Test edge cases (empty files, missing directories, invalid input)

## What to Contribute

### Welcome Contributions

- **Bug fixes** - Always appreciated!
- **Documentation improvements** - Clarify confusing sections
- **Platform support** - Make it work on Linux/Windows
- **Performance improvements** - Faster parsing, better efficiency
- **Test coverage** - Add tests for existing functionality

### Discuss First

- **New features** - Open an issue to discuss before implementing
- **Breaking changes** - Need careful consideration
- **Major refactors** - Coordinate to avoid conflicts

## Submitting Changes

1. **Describe your changes** clearly in the PR description
2. **Explain the motivation** - Why is this change needed?
3. **Include examples** - Show how to use new features
4. **Test thoroughly** - Verify no regressions

## Questions?

- **Open an issue** for bugs or feature requests
- **Start a discussion** for general questions
- **Read the docs** in `docs/` directory first

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for making this project better! 🙏
