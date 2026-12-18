# Roadmap

Update this document as implementation progresses. Do not mark a feature complete merely because its UI exists; confirm that it works and is appropriately tested.

## Product Identity

- [x] Select product name: Astrolab.
- [x] Select Android application ID: `com.dzair.astrolab`.
- [x] Select Dart package name: `astrolab`.
- [x] Select English Play Store title: `Astrolab Scientific Calculator`.
- [x] Select Arabic Play Store title: `أسطرلاب: آلة حاسبة علمية`.
- [ ] Verify these values in the actual Flutter and Android project configuration.

## Milestone 1: Foundation

- [ ] Flutter project and analysis configuration.
- [ ] Feature-first module structure.
- [ ] Material 3 light and dark themes.
- [ ] Localization infrastructure for English and Arabic.
- [ ] Application shell and navigation.
- [ ] Documentation matches the actual repository.

## Milestone 2: Mathematical Engine

- [ ] Input normalization.
- [ ] Parser approach selected and documented.
- [ ] Arithmetic, parentheses, unary operators, and powers.
- [ ] Scientific functions and constants.
- [ ] DEG and RAD support.
- [ ] Typed mathematical errors.
- [ ] Finite-result validation and number formatting.
- [ ] Broad table-driven mathematical test suite.

## Milestone 3: Calculator Experience

- [ ] Immutable calculator state and controller.
- [ ] Cursor-based expression editing.
- [ ] Live preview.
- [ ] Equals and `Ans` behavior.
- [ ] Main keypad and display.
- [ ] Adaptive scientific panel.
- [ ] Responsive portrait and landscape layouts.
- [ ] Accessibility semantics and optional haptics.

## Milestone 4: Persistence

- [ ] SQLite history schema and repository.
- [ ] History list, restoration, deletion, and clear action.
- [ ] History retention limit.
- [ ] Settings repository.
- [ ] Theme, locale, angle mode, and haptics persistence.
- [ ] Orientation-state preservation.

## Milestone 5: Verification

- [ ] Static analysis completed.
- [ ] Unit tests completed.
- [ ] Widget tests completed.
- [ ] Practical integration tests completed or limitations documented.
- [ ] Arabic and English layouts verified.
- [ ] Small-screen and large-text checks completed.
- [ ] Debug Android build completed or tooling limitation documented.
- [ ] Documentation updated to match the implementation.

## V1 Release Preparation

- [ ] Verify final application ID and Android display name.
- [ ] Create launcher icon and store assets.
- [ ] Test on representative physical devices.
- [ ] Review dependency and asset licenses.
- [ ] Select and add a project license.
- [ ] Review privacy and Android backup behavior.
- [ ] Configure release signing securely outside source control.
- [ ] Prepare store listing and screenshots.

## Future Considerations

These are not V1 commitments:

- Unit conversion.
- Fractions and additional number bases.
- Statistics, permutations, and combinations.
- Memory keys.
- Equation solving.
- Function graphing.
- Matrices and complex numbers.
- Numerical calculus.
- Step-by-step explanations.
- Additional calculator themes.

Future features must not delay V1 mathematical correctness and stability.