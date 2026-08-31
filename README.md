# RuralCompany

A modern web app for **RuralCompany** — a platform that connects rural
producers and cooperatives with markets, shared logistics, fair financing, and
price intelligence.

Built with [Vite](https://vitejs.dev/), [React](https://react.dev/), and
TypeScript.

## Features

- Responsive marketing landing page with a modern, accessible UI.
- Animated impact statistics that count up on scroll.
- Interactive **earnings estimator** that shows the income uplift of selling
  through the network.
- Contact form with client-side validation and a success state.

## Getting started

### Prerequisites

- [Node.js](https://nodejs.org/) 18+ (the project is developed on Node 22)
- npm 9+

### Install

```bash
npm install
```

### Run the dev server

```bash
npm run dev
```

The app is served at http://localhost:5173.

### Other scripts

| Command           | Description                                   |
| ----------------- | --------------------------------------------- |
| `npm run dev`     | Start the Vite dev server with HMR.           |
| `npm run build`   | Type-check and build the production bundle.    |
| `npm run preview` | Preview the production build at :4173.         |
| `npm run lint`    | Run ESLint over the project.                   |

## Project structure

```
.
├── index.html                # App entry HTML
├── public/                   # Static assets (favicon, etc.)
├── src/
│   ├── main.tsx              # React entry point
│   ├── App.tsx               # Page layout & sections
│   ├── App.css               # Component styles
│   ├── index.css             # Global styles / design tokens
│   └── components/
│       ├── StatCounter.tsx   # Scroll-triggered animated counter
│       ├── ImpactCalculator.tsx  # Interactive earnings estimator
│       └── ContactForm.tsx   # Validated contact form
├── vite.config.ts
└── .cursor/environment.json  # Cloud Agent dev-environment config
```

## Cloud Agent environment

The [`.cursor/environment.json`](.cursor/environment.json) file configures the
Cursor Cloud Agent environment:

- `install`: `npm install` — installs dependencies after checkout.
- `terminals.dev`: `npm run dev` — runs the Vite dev server on port `5173`.
