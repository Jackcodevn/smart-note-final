# Supabase email templates

Authentication > Email Templates. Both templates must contain `{{ .Token }}`
(the 6-digit code the app asks for). Keep the link too – on the Web it works
directly.

## Magic Link  (used for account activation)
Subject: Verify your Smart Notes account

```html
<h2>Verify your email</h2>
<p>Your verification code is:</p>
<p style="font-size:28px;font-weight:bold;letter-spacing:4px">{{ .Token }}</p>
<p>Enter it in Smart Notes (Settings banner → Verify now), or click:
<a href="{{ .ConfirmationURL }}">verify in the browser</a></p>
```

## Reset Password
Subject: Your Smart Notes password reset code

```html
<h2>Reset your password</h2>
<p>Your code is:</p>
<p style="font-size:28px;font-weight:bold;letter-spacing:4px">{{ .Token }}</p>
<p>Enter it on the "Choose a new password" screen. If you did not ask for this, ignore this email.</p>
```
