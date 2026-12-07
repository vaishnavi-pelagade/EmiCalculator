# EMI Calculator

A loan EMI calculator built with **Flutter Web** and **GetX**. You enter the loan amount, interest rate and tenure. It shows the **monthly EMI**, **total interest** and **total amount payable**, and checks every input as you type.

<p align="center">
  <img src="docs/desktop.png" width="68%" alt="Desktop view" />
  <img src="docs/mobile.png" width="24%" alt="Mobile view" />
</p>

**Live demo:** `https://<your-username>.github.io/emi_calculator/` · **Embed demo:** `.../embed.html`

## Features

- **Inputs:** amount, interest rate and tenure. Each one has a text field and a slider that stay in sync. Tenure can be entered in years or months.
- **Validation:** checked as you type, with a clear message under the field. While any field is invalid, the result is hidden.
  | Field    | Rule                                                     |
  | -------- | -------------------------------------------------------- |
  | Amount   | Required, ₹10,000 – ₹2,00,00,000                          |
  | Rate     | Required, 0.1% – 30%, up to 2 decimal places             |
  | Tenure   | Required, whole number, 1–30 years or 1–360 months       |
- **Output:** monthly EMI, total interest and total payable. The numbers animate when they change, and a donut chart shows the split between principal and interest.
- **Extras:** a year-by-year repayment schedule, Indian number formatting (₹5,00,000), a log-scale amount slider, a responsive layout for desktop and mobile, and a reset button.

## Formula

```
EMI = P × r × (1 + r)^n / ((1 + r)^n − 1)
P = principal, r = annual rate / 12 / 100, n = tenure in months
Total interest = EMI × n − P
```

## Architecture

```
lib/
├── main.dart                         # GetMaterialApp + routes
└── app/
    ├── core/
    │   ├── constants/loan_limits.dart   # single source of input limits
    │   ├── theme/                       # colours + Material 3 theme
    │   └── utils/                       # formatters, validators (pure)
    ├── data/
    │   ├── models/emi_result.dart       # immutable result + schedule
    │   └── services/emi_calculator_service.dart  # EMI maths (pure)
    ├── modules/emi/
    │   ├── bindings/emi_binding.dart    # GetX dependency injection
    │   ├── controllers/emi_controller.dart  # reactive state (Rx)
    │   ├── views/emi_calculator_view.dart   # page
    │   └── widgets/                     # EmiCalculatorCard + parts
    └── routes/                          # AppRoutes / AppPages
```

- **GetX** handles state (`Rx`/`Obx`), dependency injection (`Bindings`, `Get.lazyPut`) and routing (`GetPage`).
- The view only reads observables and passes user events to the controller. The controller validates input and calls the service. The service is pure Dart, so it can be unit tested without the UI.
- Each `Obx` wraps only the widget that needs to rebuild, so typing in one field doesn't redraw the whole page.

## Using it as a web component

`web/flutter_bootstrap.js` looks for an `<emi-calculator>` element on the page. If it finds one, the app renders inside that element (Flutter's `hostElement` embedding). If not, the app takes the full page. To drop it into any website:

```html
<emi-calculator style="display:block;height:960px"></emi-calculator>
<script src="flutter_bootstrap.js" async></script>
```

`web/embed.html` is a working demo of this.

## Running locally

```bash
flutter pub get
flutter run -d chrome          # dev
flutter test                   # unit + widget tests
flutter build web --release    # output in build/web
```

Built with Flutter 3.38 / Dart 3.10.

## Tests

- **Service:** checks EMI values against known reference numbers, the zero-interest case, and that the yearly schedule adds up and ends at a zero balance.
- **Validators:** the boundary and format cases for each field.
- **Controller:** the result clears on invalid input, years/months conversion, slider-to-text sync, and reset.
- **Widget:** the full page at desktop and mobile sizes, including the error state.

## Deployment

`.github/workflows/deploy.yml` runs analyze and the tests, then deploys `build/web` to GitHub Pages on every push to `main`. To turn it on, go to **Settings → Pages → Source: GitHub Actions**.
