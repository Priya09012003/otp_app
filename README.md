# OTP Login Demo (Flutter + MSG91)

This app demonstrates phone number login using MSG91 OTP APIs.

## Features
- Phone number input
- Send OTP using MSG91 `v5/otp` API
- 60-second countdown timer
- Resend OTP button
- Verify OTP using MSG91 `v5/otp/verify` API
- Navigate to main screen on success

## Note for Reviewer
- MSG91 account is currently in **test mode**.
- For verification, use `123456` as OTP (hardcoded in `AuthRepository`).
- Real API calls are made and responses are logged in console:
  - `MSG91 Send OTP Response: {...}`
  - `MSG91 Verify OTP Response: {...}`

This demonstrates API integration + state management (Bloc) + error handling.
