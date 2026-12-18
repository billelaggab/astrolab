# UI and UX Specification

## 1. Design Direction

Astrolab should be modern, calm, and functional. Use Material Design 3 as the foundation, with custom calculator components where standard components are insufficient.

The expression and result are the visual focus. Decorative elements must not interfere with input.

## 2. Main Screen Regions

1. **App bar**
   - History access.
   - Settings access.
   - Relevant calculator mode indicators.

2. **Display**
   - Current expression.
   - Cursor and selection behavior.
   - Live preview or final result.
   - DEG/RAD indicator.
   - Copy action when appropriate.

3. **Scientific panel**
   - Collapsible or adaptively positioned.
   - Grouped by function type.
   - Not cramped on narrow screens.

4. **Main keypad**
   - Digits and decimal input.
   - AC and backspace.
   - Basic operators.
   - Equals as a primary action.

## 3. Responsive Layout

### Portrait

Place the display above the keypad. The scientific panel may collapse or scroll without making the main keypad unusable.

### Landscape

Use horizontal space efficiently. Consider placing scientific functions beside the main keypad.

### Tablets

Avoid stretching every control across the screen. Preserve readable groups and reasonable content width.

Use `LayoutBuilder`, `SafeArea`, flexible layout widgets, and content-driven constraints instead of fixed screen dimensions.

## 4. Visual System

- Define light and dark `ColorScheme` instances.
- Use Material 3 color roles for surfaces, primary actions, errors, and text.
- Use a consistent spacing and corner-radius scale.
- Reserve error colors for errors and destructive actions.
- Maintain readable text and contrast.
- Avoid scattering raw color and text-style values throughout feature widgets.

## 5. Interaction Rules

- Button feedback is immediate and subtle.
- Haptics are optional.
- AC clears the expression intentionally.
- Backspace respects the cursor position.
- Equals does not unexpectedly discard a valid expression.
- Errors do not erase user input.
- Switching angle mode updates relevant previews.
- Orientation changes preserve the active calculation.
- Restoring history makes the resulting action clear.

## 6. Accessibility

- Minimum touch target: 48 x 48 logical pixels.
- Provide semantic labels such as “sine”, “backspace”, and “clear”.
- Support system text scaling without hiding critical actions.
- Do not rely on color alone to communicate state.
- Preserve visible focus for keyboard or assistive navigation where supported.
- Test custom-button labels with screen-reader semantics.

## 7. Arabic and RTL

- Application chrome follows the selected locale and text direction.
- Mathematical expressions remain LTR in Arabic mode.
- Test numbers, operators, function labels, cursor movement, and backspace together.
- Arabic-Indic digit support must be normalized into a documented canonical parser representation.

## 8. States to Design and Test

- Empty expression.
- Valid expression with preview.
- Final result.
- Incomplete expression.
- Mathematical error.
- Long expression.
- Empty history.
- Populated history.
- Clear-history confirmation.
- Light and dark themes.
- English LTR and Arabic RTL layouts.