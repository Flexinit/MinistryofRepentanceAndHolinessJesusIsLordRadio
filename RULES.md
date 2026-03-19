# Project Rules & Guidelines

This document outlines the coding standards, architectural patterns, and development processes for this project.

## 🛠️ General Principles
- **KISS**: Keep It Simple, Stupid. Avoid over-engineering.
- **DRY**: Don't Repeat Yourself. Extract common logic into reusable components.
- **YAGNI**: You Ain't Gonna Need It. Don't implement features until they are necessary.

## 💙 Flutter & Dart Best Practices
- **Widget Composition**: Favor composition over inheritance. Break down large build methods into smaller, reusable widgets.
- **Immutability**: Use `final` for class members in `StatelessWidget` and `StatefulWidget`.
- **Naming Conventions**: 
  - Classes, enums, and extensions in `UpperCamelCase`.
  - Variables, functions, and parameters in `lowerCamelCase`.
  - Files and directories in `snake_case`.
- **State Management**: Use the selected state management solution consistently (e.g., Provider, Riverpod, BLoC).
- **Lints**: Follow the rules defined in `analysis_options.yaml`. Fix all warnings and errors before committing.

## 🏗️ Architecture
- Follow **Clean Architecture** principles (Data, Domain, Presentation layers).
- Keep business logic out of the UI layer.
- Use dependency injection to decouple components.

## 🧪 Testing
- Every new feature must be accompanied by unit or widget tests.
- Aim for high test coverage in the domain and data layers.
- Ensure all tests pass before submitting a pull request.

## 📝 Documentation
- Document complex logic with inline comments.
- Keep the `README.md` updated with setup instructions and project overview.
- Use DartDoc (`///`) for public APIs.

## 🚀 Git Workflow
- Use descriptive commit messages.
- Work on feature branches; never commit directly to `main`.
- Perform code reviews for all pull requests.
