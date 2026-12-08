# Through the Noise

A full-stack project for a film festival
(Tell them more)

## What We Did

After a close friend completed the design in college, I went further with this and implemented a backend system.

## Tech Stack

* Flutter (front-end)
* Supabase (back-end)

## How To Run

### 1. Add these servers

* Papercut-SMTP (emails) --> Find this on Docker
* Supabase (database) --> Host remotely or by yourself

### 2. Add a .env file

Add these environment variables
```
SUPABASE_URL="your_supabase_url"
SUPABASE_KEY="your_supabase_publishable_key"
STRIPE_PUBLISHABLE_KEY="your_stripe_key"
TURNSTILE_SITE_KEY="optional_key"
```

Run this script
```bash
flutter run -d chrome --web-hostname=localhost --web-port=5000
```

Open up this tab
[http://localhost:8000](http://localhost:8000) --> Papercut server

### Troubleshooting

#### I ran my server, but the site still can't be reached

Check that the container was started with `-p 2525:2525 -p 8080:8080` (`docker ps` lists its ports). Then check your device's firewall settings. Ensure that port 8080 from your device is allowing network traffic.

#### I paid, but no email arrived

Check that the email worker is running and printed no errors. Stripe itself doesn't send receipt emails automatically in a sandbox (test mode). Order emails always come from the email worker. To send yourself a real Stripe receipt, open the payment in the Stripe Dashboard and choose **Send receipt**.

## Limitations

This app was designed exactly from the prototype from Figma.
If I did this differently, I would make the following changes:
* Timed cart session --> expired carts would be removed and seats would open up again

## Credits

This project is dedicated to my best friend. Check out their works here:
* Film Festival: [link](https://www.figma.com/design/Er2lZFhoOP3NqsFfzj2WEi/Collins_Film_Festival)
