# Through the Noise

A full-stack project for a film festival
(Tell them more)

## What We Did

After a close friend completed the design in college, I went further with this and implemented a backend system.

## Tech Stack

* Flutter (front-end)
* MongoDB (database)
* Redis (realtime queue)

## How To Run

### Installing a development environment

Download VSCode or Android Studio. You can find the links below:
* `link`
* `link`

Inside the app you're using, clone the repository using:
```bash
git clone link
```

### Running the app

The web app always runs at `http://localhost:5000`:
```bash
flutter run -d chrome --web-hostname=localhost --web-port=5000
```
In Android Studio, the `main.dart` run configuration already passes these flags.

### Local Servers

This project requires the following local servers:
* PaperCut SMTP -> Email (receives on `localhost:2525`, inbox at `localhost:8080`)
* Email worker (`tools/email_worker`) -> sends each paid order's confirmation email to PaperCut

#### How to Install Local Servers

1. Open `docker installation`
2. Find the right device to install Docker Desktop
3. Once installed, start PaperCut from a terminal. The `-p` flags map its ports to your computer; without them `localhost:8080` won't load:
   ```bash
   docker run -d --name papercut -p 2525:2525 -p 8080:8080 changemakerstudiosus/papercut-smtp:latest
   ```
   After the first run, start it again with `docker start papercut`.
4. Open your browser and navigate to `localhost:8080`. Your browser should look like this

#### Running the Email Worker

The `complete-order` Edge Function runs in Supabase's cloud and can't reach PaperCut on your computer. The email worker runs next to PaperCut instead: every 2 seconds it picks up paid orders that haven't been emailed, sends each confirmation email (with a magic link to the buyer's tickets) to `localhost:2525`, and marks it sent.

1. Check the email connection on its own (no Supabase key needed). A test email should appear at `localhost:8080`:
   ```bash
   cd tools/email_worker
   dart pub get
   dart run bin/email_worker.dart --test test@example.com
   ```
2. Copy `.env.example` to `.env` and set `SUPABASE_SECRET_KEY` (Supabase Dashboard → Project Settings → API Keys → Secret keys). `.env` is git-ignored. Never commit this key or put it in the Flutter app.
3. In the Supabase Dashboard, go to Authentication → URL Configuration → Redirect URLs and add your app's local address (e.g. `http://localhost:*/**`) so the magic link opens your tickets.
4. Start the worker and leave it running while you test:
   ```bash
   dart run bin/email_worker.dart
   ```
5. Pay for a cart in the app with test card `4242 4242 4242 4242` (any future expiry date, any CVC). The worker prints `Sent order ...` and the email appears at `localhost:8080`. Orders paid while the worker was stopped are sent when it starts.

#### Troubleshooting

##### I ran my server, but the site still can't be reached

Check that the container was started with `-p 2525:2525 -p 8080:8080` (`docker ps` lists its ports). Then check your device's firewall settings. Ensure that port 8080 from your device is allowing network traffic.

##### I paid, but no email arrived

Check that the email worker is running and printed no errors. Stripe itself doesn't send receipt emails automatically in a sandbox (test mode). Order emails always come from the email worker. To send yourself a real Stripe receipt, open the payment in the Stripe Dashboard and choose **Send receipt**.

## Remote Servers

* Supabase (Local server patch coming soon)
* Stripe (Implemented remotely; working on a patch)

### SECURITY WARNING

DO NOT USE ANY PERSONAL INFORMATION IN THE WEBSITE. THEY WILL GO TO REMOTE SERVERS
(This will be fixed in an upcoming patch)

## Credits

This project is dedicated to my best friend. Check out their other works here:
* Film Festival: `link`
* Just One More: `link`
* Flowershop Website: `link`
