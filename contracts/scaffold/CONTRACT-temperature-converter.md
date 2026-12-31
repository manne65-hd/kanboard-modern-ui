# Feature contract — Temperature conversion rehearsal

| Field | Value |
|---|---|
| Contract ID | `scaffold/temperature-converter` |
| Relative path | `contracts/scaffold/CONTRACT-temperature-converter.md` |
| Revision | 2 |
| Status | Approved |
| Approval | Manfred (Manne) Hoffmann, maintainer, 2026-12-30 |
| Scope | Disposable rehearsal only |
| Approved references | Self-contained exercise |

## Purpose and boundaries

Rehearse the controlled transfer of independent tests using a small, standalone Dart package. The package is temporary on both sides. No Kanboard functionality, Flutter widgets, storage, network access, user input parsing or display formatting is involved. Keep the exercise out of the application and its test suite.

## Public interface

Package: `temperature_rehearsal`. Import `package:temperature_rehearsal/temperature_converter.dart`. The library exposes two synchronous, top-level functions with one required positional argument each.

```dart
double celsiusToFahrenheit(double celsius);
double fahrenheitToCelsius(double fahrenheit);
```

These declarations specify the interface only. Both inputs and results are non-nullable.

## Observable requirements and acceptance criteria

| ID | Condition or input | Required observable outcome |
|---|---|---|
| R1 | Celsius input from `-273.15` to `1000` °C, inclusive | Return the equivalent Fahrenheit value on the linear scale where 0 °C corresponds to 32 °F and 100 °C corresponds to 212 °F. |
| R2 | Fahrenheit input from `-459.67` to `1000` °F, inclusive | Return the equivalent Celsius value on the inverse scale defined by R1. |
| R3 | Any valid input, including fractions and signed zero | Return a finite value within an absolute error of 1e-9 in the target unit. The input range does not constrain the output. Either sign of a zero result is acceptable. |
| R4 | Any finite input below the lower bound or above the upper bound for its input unit (R1 or R2) | Throw a RangeError synchronously. |
| R5 | NaN or either infinity | Throw an ArgumentError synchronously. A RangeError does not satisfy this requirement. |
| R6 | Repeated or interleaved calls | Results depend only on the supplied value and direction. Calls have no observable side effects. |

Exception messages and stack traces are outside the contract.

## Test environment and delivery

- Use Dart SDK 3.14.4 and `package:test` 1.34.0. No other direct test dependencies are needed.
- The package root contains `lib/temperature_converter.dart`. Minimal compilable declarations may be stubbed locally. Keep all stubs and runner scaffolding separate from the deliverable.
- Transfer only `test/specification/temperature_converter_test.dart` into the disposable development-side package. Use synthetic numeric inputs. No other fixtures or production files are needed.
- From the package root, run `dart test test/specification/temperature_converter_test.dart` when possible. Report unexecuted tests explicitly.
- Provide a separate handoff report for maintainer review with the contract ID and revision, requirement coverage, files, dependencies, execution status, assumptions and isolation status. Disclose that technical isolation has not been verified under the current organizational exception.
- The maintainer reviews and approves the tests before transfer. Resolve any ambiguity with the maintainer before authoring tests.

## Revision history

| Revision | Status | Changes |
|---|---|---|
| 1 | Superseded draft | Initial input range of `-1000` to `1000` for both units. |
| 2 | Approved on 2026-12-30 | R1 and R2 now use absolute zero in each input unit as the inclusive lower bound. R4 applies the corresponding bounds. The upper limit remains `1000` in each input unit. |
