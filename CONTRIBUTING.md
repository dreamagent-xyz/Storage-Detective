# Contributing to Storage Detective

We welcome contributions from the community! To maintain the quality, privacy integrity, and Apple guidelines compliance of Storage Detective, please observe the following rules:

---

## 1. Principles & Ground Rules

1. **Strict Sandbox Compliance**: We will reject any PR attempting to use private APIs, scrape internal iOS settings, or bypass sandbox limits.
2. **Zero Fabricated Metrics**: All storage numbers must originate from real public system attributes or user-authorized items.
3. **No Third-Party Analytics**: No telemetry, tracking, or network transmission SDKs.
4. **Offline First**: All core processing must work without Internet connectivity.

---

## 2. Development Workflow

1. Fork this repository.
2. Create a feature branch: `git checkout -b feature/my-feature`.
3. Adhere to Swift style guidelines:
   - Use Swift Concurrency (`async/await`, `actor`, `@MainActor`).
   - Support Dynamic Type and VoiceOver accessibility labels on all new UI components.
   - Maintain unit test coverage for calculation and model logic.
4. Run tests: ensure all tests pass (`Cmd + U`).
5. Open a Pull Request with a clear description and screenshots of any UI changes.
