# Marquee: a streaming-style theme for Jellyfin

A Custom CSS theme for the Jellyfin 12.x web client. It's built from the "Jellyfin Streaming UI" design: a dark background, full-width backdrop on detail pages, a pill-shaped library bar, rounded cards and a single accent colour.

Tested on Jellyfin **12.4.0**, at desktop width (1440 px) and phone width (375 px).

## Install

1. Open your server's web UI as an admin.
2. Go to **Dashboard › Branding**.
3. Paste this one line into **Custom CSS code**:

   ```css
   @import url("https://cdn.jsdelivr.net/gh/joost-groen/jellyfin-marquee-theme@main/theme/marquee.css");
   ```

   It picks up updates to this repo automatically (the CDN can take up to 12 hours to refresh). To stay on a fixed version, paste the whole of [`theme/marquee.css`](theme/marquee.css) instead.
4. Click **Save**, then hard-refresh the page (Cmd/Ctrl + Shift + R). Browsers cache the custom CSS, so a normal reload can still show the old look.

To change the accent colour while using the one-line install, add a line under it:

```css
:root { --mq-accent: #3EC1F3; }
```

For the full-width backdrop on detail pages, turn on **Settings › Display › Backdrops** (this is a per-user setting).

## Change the accent colour

Edit the first variable at the top of the file:

```css
--mq-accent: #9D7BFF;   /* try #3EC1F3, #F2A541 or #5FD39A */
```

## What it styles

- **Header:** a transparent bar over the art, with library links grouped in one floating pill bar.
- **Home and library rows:** rounded cards, a lift on hover and an accent ring on focus (keyboard or remote), with accent-coloured progress bars and badges.
- **Detail pages:** the backdrop becomes a full-width billboard with a large title, a solid white Play button and square icon buttons. Episode rows are wide, and cast photos are round.
- **Player:** gradient control bars, an accent-coloured scrubber and round controls.
- **Dialogs, menus, inputs and tabs:** rounded corners, a dark glass look and accent highlights.
- **Phone widths:** a full-width Play button and tighter spacing.

## Limits

- **CSS only.** It restyles what Jellyfin already shows. The large rotating banner on the design's home screen needs JavaScript (for example a JS-injector plugin), so this file doesn't add it.
- **Where it applies:** the web UI, Jellyfin Media Player and the Jellyfin Android/iOS mobile apps (they load the server's web UI). The native **Android TV** app, Swiftfin and Findroid don't use server CSS.
- **Fonts:** Inter and Inter Tight load from Google Fonts. To avoid that request, delete the `@import` line; the theme then falls back to the system font.

## Local test server

`dev/` contains a throwaway Jellyfin 12.4 setup with fake sample media, used to test the theme:

```bash
cd dev && ./make-media.sh && docker compose up -d && ./setup-server.sh
./push-css.sh   # after each edit of theme/marquee.css
```

It runs at http://localhost:8097. The test login is in `dev/.env`.

```bash
docker compose -f dev/docker-compose.yml down
```
