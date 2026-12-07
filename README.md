# EMI Calculator

A loan EMI calculator built with **Flutter Web** and **GetX**. You enter the loan amount, interest rate and tenure. It shows the **monthly EMI**, **total interest** and **total amount payable**, and checks every input as you type.

<p align="center">
  <img src="docs/desktop.png" width="68%" alt="Desktop view" />
  <img src="docs/mobile.png" width="24%" alt="Mobile view" />
</p>

**Live demo:** `https://<your-github-username>.github.io/emi_calculator/` · **Embed demo:** `https://<your-github-username>.github.io/emi_calculator/embed.html`
(Replace `<your-github-username>` once GitHub Pages is enabled. See [Deployment](#deployment).)

## Features

- **Inputs:** amount, interest rate and tenure. Each one has a text field and a slider that stay in sync. Tenure can be entered in years or months.
- **Validation:** checked as you type, with a clear message under the field. While any field is invalid, the result is hidden.

  | Field  | Rule                                               |
  | ------ | -------------------------------------------------- |
  | Amount | Required, ₹10,000 – ₹2,00,00,000                   |
  | Rate   | Required, 0.1% – 30%, up to 2 decimal places       |
  | Tenure | Required, whole number, 1–30 years or 1–360 months |

- **Output:** monthly EMI, total interest and total payable. The numbers animate when they change, and a donut chart shows the split between principal and interest.
- **Extras:**
  - A year-by-year repayment schedule.
  - Indian number formatting (₹5,00,000), applied as you type.
  - A log-scale amount slider, so small and large loans are both easy to pick.
  - A responsive layout: two columns at 860 px and wider, one column below that.
  - A reset button.

Defaults on load: ₹5,00,000 at 8.5% for 5 years.

## Formula

```
EMI = P × r × (1 + r)^n / ((1 + r)^n − 1)
P = principal, r = annual rate / 12 / 100, n = tenure in months
Total interest = EMI × n − P
```

When the rate is 0, the EMI is simply `P / n`. The yearly schedule is built month by month. The last month pays off whatever balance is left, so rounding errors never leave a small amount unpaid.

## How it works

What happens when the user types in a field:

```
User types / drags slider
        │
        ▼
EmiCalculatorView / widgets  ──(onAmountChanged, onRateSlid, …)──►  EmiController
                                                                        │
                                                   LoanValidators ◄─────┤  1. validate the text
                                                                        │  2. store the valid value in an Rx
                                              EmiCalculatorService ◄────┤  3. if no errors: calculate
                                                                        │
                                                   result (Rxn<EmiResult>) updated
        ┌───────────────────────────────────────────────────────────────┘
        ▼
Obx widgets that read `result` / `*Error` rebuild (and nothing else)
```

1. **Startup:** `main.dart` starts a `GetMaterialApp` with one route, `/`. That route's `EmiBinding` registers `EmiCalculatorService` and `EmiController` with `Get.lazyPut`.
2. **Controller:** `EmiController` holds all of the page's state: three `TextEditingController`s, the last *valid* value of each input (`amount`, `rate`, `tenureMonths`), the error message for each field, and the `result`.
3. **Validation:** `LoanValidators` (pure functions) returns `null` when the input is valid, or an error message when it isn't. While any error is set, `result` stays `null` and the result panel shows an "invalid input" state.
4. **Calculation:** `EmiCalculatorService.calculate` returns an immutable `EmiResult`: the EMI, the totals and the yearly `AmortizationYear` rows.
5. **Sliders:** when the user drags a slider, the controller rounds the value to a sensible step (amount: ₹1K/₹5K/₹50K, rate: 0.05%), writes it back into the text field and clears that field's error.

## Project structure

```
lib/
├── main.dart                         # GetMaterialApp + routes
└── app/
    ├── core/
    │   ├── constants/loan_limits.dart   # single source of input limits & defaults
    │   ├── theme/                       # colours + Material 3 theme (Google Fonts)
    │   └── utils/                       # formatters, validators (pure)
    ├── data/
    │   ├── models/emi_result.dart       # immutable result + yearly schedule
    │   └── services/emi_calculator_service.dart  # EMI maths (pure)
    ├── modules/emi/
    │   ├── bindings/emi_binding.dart    # GetX dependency injection
    │   ├── controllers/emi_controller.dart  # reactive state (Rx)
    │   ├── views/emi_calculator_view.dart   # page: header, card, footer
    │   └── widgets/                     # EmiCalculatorCard + parts
    └── routes/                          # AppRoutes / AppPages
```

| Widget                 | What it shows                                                        |
| ---------------------- | -------------------------------------------------------------------- |
| `EmiCalculatorCard`    | The main card. Picks the two-column or one-column layout.            |
| `LoanInputsPanel`      | The three inputs, plus the years/months toggle and the reset button. |
| `LoanInputField`       | One labelled text field with its slider, error text and bounds.      |
| `TenureUnitToggle`     | The Years / Months switch.                                           |
| `EmiResultPanel`       | The EMI, totals and donut chart, or the invalid-input state.         |
| `DonutChart`           | A `CustomPainter` that draws the principal vs interest ring.         |
| `AnimatedAmount`       | Counts up or down to the new value when a number changes.            |
| `AmortizationCard`     | The year-by-year repayment table.                                    |

### Design choices

- **GetX** handles state (`Rx`/`Obx`), dependency injection (`Bindings`, `Get.lazyPut`) and routing (`GetPage`).
- The view only reads observables and passes user events to the controller. The controller validates input and calls the service. The service is pure Dart, so it can be unit tested without the UI.
- Each `Obx` wraps only the widget that needs to rebuild, so typing in one field doesn't redraw the whole page.

## Changing the limits

All input limits and defaults are in [`lib/app/core/constants/loan_limits.dart`](lib/app/core/constants/loan_limits.dart). The validators, sliders, slider bound labels and error messages all read from this file. To change a range, edit the constant there. If a test checks the old value at a boundary, update that test too.

## Using it as a web component

`web/flutter_bootstrap.js` looks for an `<emi-calculator>` element on the page. If it finds one, the app renders inside that element (Flutter's `hostElement` embedding). If not, the app takes the full page. To drop it into any website:

```html
<emi-calculator style="display:block;height:960px"></emi-calculator>
<script>customElements.define('emi-calculator', class extends HTMLElement {});</script>
<script src="flutter_bootstrap.js" async></script>
```

The element needs a fixed height, because the Flutter app fills its host element. `web/embed.html` is a working demo of this.

## Running locally

**You need:** Flutter 3.38+ (Dart 3.10+) and Chrome.

```bash
flutter pub get
flutter run -d chrome          # dev server with hot reload
flutter analyze                # lints (flutter_lints)
flutter test                   # unit + widget tests
flutter build web --release    # output in build/web
```

To try the embed demo locally, build the app, serve `build/web` (for example with `python3 -m http.server -d build/web`) and open `/embed.html`.

The project is set up for web only. The `android/`, `ios/` and desktop folders are the standard Flutter scaffolding and haven't been tested.

## Tests

```
test/
├── unit/
│   ├── emi_calculator_service_test.dart
│   ├── validators_test.dart
│   └── emi_controller_test.dart
└── widget/
    └── emi_calculator_view_test.dart
```

- **Service:** checks EMI values against known reference numbers, the zero-interest case, and that the yearly schedule adds up and ends at a zero balance.
- **Validators:** the boundary and format cases for each field.
- **Controller:** the result clears on invalid input, years/months conversion, slider-to-text sync, and reset.
- **Widget:** the full page at desktop and mobile sizes, including the error state.

## Deployment

`.github/workflows/deploy.yml` runs on every push to `main` (it can also be started by hand). It runs these steps:

1. `flutter analyze` and `flutter test`. If either fails, nothing is deployed.
2. `flutter build web --release`, with `--base-href` set to `/<repo-name>/`.
3. It uploads `build/web` and deploys it to GitHub Pages.

To turn it on, push the repo to GitHub, then go to **Settings → Pages → Source: GitHub Actions**.

## Tech stack

| Package        | Used for                                    |
| -------------- | ------------------------------------------- |
| `get`          | State management, DI, routing               |
| `intl`         | `en_IN` currency and number formatting      |
| `google_fonts` | Typography                                  |
| `flutter_lints`| Static analysis                             |
