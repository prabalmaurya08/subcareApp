# Requirements Document

## Introduction

This feature adds a self-contained Razorpay payment testing module to the existing **subcare** Flutter application. The module lives entirely inside `lib/features/razorpay_payment/` and does not modify any existing app code. It is intended for learning and validating end-to-end Razorpay integration against a real Django backend. The flow covers: calling the Django Create Order API, receiving order credentials, opening Razorpay Checkout, and handling all three callback outcomes (success, failure, external wallet). State management uses GetX; networking uses the `http` package already present in the project.

## Glossary

- **Payment_Feature**: The isolated feature module located at `lib/features/razorpay_payment/`
- **PaymentController**: The GetX controller that orchestrates all payment logic
- **PaymentApiService**: The repository/service class responsible for HTTP communication with the Django backend
- **CreateOrderRequest**: The Dart model representing the request body sent to the Create Order API
- **CreateOrderResponse**: The Dart model representing the response from the Create Order API (`order_id`, `amount`, `key`)
- **PaymentTestScreen**: The Flutter screen that displays the "Pay ₹500" button and payment status feedback
- **Razorpay_SDK**: The `razorpay_flutter` Flutter package providing the native Razorpay Checkout interface
- **Django_Backend**: The remote server exposing `POST https://avert-hungry-rippling.ngrok-free.dev/api/create-order/`
- **Checkout_Options**: The map of options (`key`, `amount`, `order_id`, `name`, `description`, `prefill.email`, `prefill.contact`) passed to Razorpay Checkout
- **Success_Callback**: The `PaymentSuccessResponse` object returned by Razorpay on successful payment
- **Failure_Callback**: The `PaymentFailureResponse` object returned by Razorpay on failed payment
- **Wallet_Callback**: The `ExternalWalletResponse` object returned by Razorpay when an external wallet is selected

---

## Requirements

### Requirement 1: SDK and Dependency Setup

**User Story:** As a developer, I want the Razorpay Flutter SDK added to the project, so that the native Razorpay Checkout sheet can be opened from Flutter code.

#### Acceptance Criteria

1. THE Payment_Feature SHALL depend on `razorpay_flutter` declared in `pubspec.yaml` at a pinned version compatible with Flutter SDK `^3.11.5`.
2. WHEN the app is built for Android, THE Payment_Feature SHALL compile without errors and include the Razorpay Android SDK.
3. WHEN the app is built for iOS, THE Payment_Feature SHALL compile without errors and include the Razorpay iOS SDK.
4. THE Payment_Feature SHALL be located entirely within `lib/features/razorpay_payment/` and SHALL NOT modify any files outside this directory except `pubspec.yaml` and routing registration files.

---

### Requirement 2: Data Models

**User Story:** As a developer, I want strongly-typed request and response models, so that API communication is type-safe and easy to maintain.

#### Acceptance Criteria

1. THE CreateOrderRequest SHALL contain a field `amount` of type `int` with a default value of `500`.
2. THE CreateOrderRequest SHALL expose a `toJson()` method that serialises the request body as:
   ```json
   { "status": "true", "message": "success", "data": { "amount": 500 } }
   ```
3. THE CreateOrderResponse SHALL contain fields `orderId` (String), `amount` (int), and `key` (String).
4. WHEN the Django_Backend returns a JSON object, THE CreateOrderResponse SHALL deserialise `order_id` into `orderId`, `amount` into `amount`, and `key` into `key` via a `fromJson` factory constructor.
5. IF any required field (`order_id`, `amount`, `key`) is absent in the JSON, THEN THE CreateOrderResponse SHALL throw a `FormatException` with a descriptive message identifying the missing field.

---

### Requirement 3: API Service

**User Story:** As a developer, I want a dedicated API service class that calls the Django Create Order endpoint, so that networking logic is separated from UI and controller code.

#### Acceptance Criteria

1. THE PaymentApiService SHALL expose a method `createOrder(CreateOrderRequest request)` that returns a `Future<CreateOrderResponse>`.
2. WHEN `createOrder` is called, THE PaymentApiService SHALL send an HTTP POST request to `https://avert-hungry-rippling.ngrok-free.dev/api/create-order/` with header `Content-Type: application/json` and the body produced by `CreateOrderRequest.toJson()`.
3. WHEN the HTTP response status code is `200` or `201`, THE PaymentApiService SHALL parse the response body into a `CreateOrderResponse` and return it.
4. IF the HTTP response status code is not `200` or `201`, THEN THE PaymentApiService SHALL throw an `Exception` containing the status code and response body.
5. IF a network-level error occurs (timeout, socket exception, etc.), THEN THE PaymentApiService SHALL re-throw the error wrapped in an `Exception` with a human-readable message.
6. THE PaymentApiService SHALL log all outgoing requests and incoming responses using `dart:developer` `log()` with the name `'PaymentApiService'`.

---

### Requirement 4: Payment Controller

**User Story:** As a developer, I want a GetX controller that manages payment state and orchestrates the full Razorpay flow, so that the screen remains a pure view with no business logic.

#### Acceptance Criteria

1. THE PaymentController SHALL extend `GetxController` and be registered with `Get.put()` or a `Binding` class before `PaymentTestScreen` is displayed.
2. THE PaymentController SHALL expose an `isLoading` observable of type `RxBool` initialised to `false`.
3. THE PaymentController SHALL expose a `statusMessage` observable of type `RxString` initialised to an empty string.
4. WHEN `initiatePayment()` is called, THE PaymentController SHALL set `isLoading` to `true`, call `PaymentApiService.createOrder()`, and on success open Razorpay Checkout with the `Checkout_Options` populated from `CreateOrderResponse`.
5. THE Checkout_Options SHALL include: `key` from `CreateOrderResponse.key`, `amount` equal to `CreateOrderResponse.amount` (in paise, already provided by backend), `order_id` from `CreateOrderResponse.orderId`, `name` set to `'Subcare'`, `description` set to `'Test Payment'`, `prefill.contact` set to `'9999999999'`, and `prefill.email` set to `'test@subcare.com'`.
6. IF `PaymentApiService.createOrder()` throws an exception, THEN THE PaymentController SHALL set `isLoading` to `false`, set `statusMessage` to a user-readable error string, and display a failure Snackbar.
7. WHEN Razorpay fires the `Success_Callback`, THE PaymentController SHALL set `isLoading` to `false`, set `statusMessage` to `'Payment Successful'`, log the full `PaymentSuccessResponse` to the debug console using `dart:developer` `log()`, and display a success Snackbar.
8. WHEN Razorpay fires the `Failure_Callback`, THE PaymentController SHALL set `isLoading` to `false`, set `statusMessage` to `'Payment Failed'`, log the full `PaymentFailureResponse` to the debug console, and display a failure Snackbar.
9. WHEN Razorpay fires the `Wallet_Callback`, THE PaymentController SHALL log the full `ExternalWalletResponse` to the debug console and display an informational Snackbar indicating the wallet name.
10. THE PaymentController SHALL register all three Razorpay event listeners (`onSuccess`, `onError`, `onExternalWallet`) in `onInit()` and dispose the Razorpay instance in `onClose()`.
11. THE PaymentController SHALL always set `isLoading` to `false` in a `finally` block so the loading state is never stuck regardless of outcome.

---

### Requirement 5: Payment Test Screen

**User Story:** As a developer, I want a dedicated test screen with a single "Pay ₹500" button, so that I can trigger and observe the full Razorpay payment flow visually.

#### Acceptance Criteria

1. THE PaymentTestScreen SHALL display an `AppBar` with the title `'Razorpay Payment Test'`.
2. THE PaymentTestScreen SHALL display a centered `ElevatedButton` with the label `'Pay ₹500'`.
3. WHEN the `'Pay ₹500'` button is tapped and `isLoading` is `false`, THE PaymentController SHALL call `initiatePayment()`.
4. WHILE `isLoading` is `true`, THE PaymentTestScreen SHALL replace the button label with a `CircularProgressIndicator` and disable further tap interactions.
5. WHEN `statusMessage` is non-empty, THE PaymentTestScreen SHALL display the message below the button using an `Obx` widget that reactively updates.
6. THE PaymentTestScreen SHALL use `Get.find<PaymentController>()` to access the controller and SHALL NOT instantiate business logic directly.

---

### Requirement 6: Snackbar Feedback

**User Story:** As a developer, I want clear Snackbar notifications for each payment outcome, so that the result is immediately visible without inspecting logs.

#### Acceptance Criteria

1. WHEN a payment succeeds, THE PaymentController SHALL display a green Snackbar with title `'Payment Successful'` and a message containing the Razorpay `paymentId` from the `Success_Callback`.
2. WHEN a payment fails, THE PaymentController SHALL display a red Snackbar with title `'Payment Failed'` and a message containing the error description from the `Failure_Callback`.
3. WHEN an external wallet is selected, THE PaymentController SHALL display a blue Snackbar with title `'External Wallet'` and a message containing the wallet name from the `Wallet_Callback`.
4. WHEN the Create Order API call fails, THE PaymentController SHALL display a red Snackbar with title `'Order Creation Failed'` and a message derived from the caught exception.
5. THE PaymentController SHALL use `Get.snackbar()` for all Snackbar displays and SHALL set `snackPosition` to `SnackPosition.BOTTOM`.

---

### Requirement 7: Debug Logging

**User Story:** As a developer, I want full callback payloads printed in the debug console, so that I can inspect Razorpay responses without additional tooling.

#### Acceptance Criteria

1. WHEN the `Success_Callback` is received, THE PaymentController SHALL log a message containing `paymentId`, `orderId`, and `signature` fields of `PaymentSuccessResponse` using `dart:developer` `log()` with name `'PaymentController'`.
2. WHEN the `Failure_Callback` is received, THE PaymentController SHALL log a message containing `code` and `message` fields of `PaymentFailureResponse` using `dart:developer` `log()` with name `'PaymentController'`.
3. WHEN the `Wallet_Callback` is received, THE PaymentController SHALL log the `walletName` field of `ExternalWalletResponse` using `dart:developer` `log()` with name `'PaymentController'`.
4. THE PaymentApiService SHALL log the full request body before sending and the full response body on receipt using `dart:developer` `log()` with name `'PaymentApiService'`.

---

### Requirement 8: Isolation and Non-Regression

**User Story:** As a developer, I want the Razorpay feature to be fully isolated from the rest of the app, so that it does not break any existing functionality.

#### Acceptance Criteria

1. THE Payment_Feature SHALL NOT import from or depend on any class outside `lib/features/razorpay_payment/`, `lib/core/`, or standard Flutter/Dart/pub packages.
2. THE Payment_Feature SHALL NOT modify `lib/main.dart`, any existing controller, model, or view outside its own directory.
3. WHEN the Razorpay feature route is not navigated to, THE Payment_Feature SHALL have zero runtime impact on the rest of the application.
4. THE PaymentController SHALL be scoped to `PaymentTestScreen` using a `GetX Binding` or `Get.put()` inside the screen, ensuring it is disposed when the screen is removed from the navigation stack.
