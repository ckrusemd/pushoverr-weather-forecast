# Weather Console

A dark, responsive [Quarto](https://quarto.org/) weather dashboard for Copenhagen. It fetches live [OpenWeatherMap](https://openweathermap.org/api) data, publishes to GitHub Pages, and sends concise forecasts through [Pushover](https://pushover.net/).

## Features

- **Weather Forecasts**: Hourly and daily weather data via OpenWeatherMap One Call API 3.0
- **Dashboard**: Current conditions, outdoor score, 48-hour forecast, seven-day outlook and daylight view
- **Pushover notifications**: A full morning forecast after 05:00 and a refreshed rest-of-day outlook after 15:00 Europe/Copenhagen
- **GitHub Pages**: The site is rebuilt on pushes and once daily after 05:00 Europe/Copenhagen
- **Preserved analysis**: The former detailed report remains in `weather_pushoverr.Rmd` as a historical source during the Quarto migration

## Setup

### Prerequisites

- R 4.2+ and Quarto
- API keys for:
  - [OpenWeatherMap](https://openweathermap.org/api) (One Call API 3.0)
  - [Pushover](https://pushover.net/) (App key + User key)

### Environment Variables

Create a `Renviron.site` file in the project root (this file is gitignored):

```
OPENWEATHERMAP_APIKEY=your_openweathermap_api_key
PUSHOVER_USERKEY=your_pushover_user_key
PUSHOVER_APPKEY=your_pushover_app_key
```

### GitHub Actions

The workflow uses GitHub repository secrets for the three API keys above. Configure them in your repository settings under **Settings > Secrets and variables > Actions**.

## Usage

Render the dashboard locally (with `OPENWEATHERMAP_APIKEY` set):

```bash
quarto render
```

The GitHub Actions workflows need `OPENWEATHERMAP_APIKEY`, `PUSHOVER_USERKEY`, and `PUSHOVER_APPKEY` stored as repository secrets. They never write secrets to files or the published site. Notification delivery is independent from Pages, reconciles every 15 minutes, retries transient failures, and records confirmed Pushover request IDs on the state branch. Delayed GitHub cron runs catch up every missing slot in the same run.

## Workflow startup performance

Publication, fixture validation and notification jobs share a checked R package
library through `.github/actions/setup-weather-packages`. A matching cache skips
pak installation, repository metadata downloads and dependency resolution. R
4.6.1 and the existing explicit package set are retained. The key includes the
runner OS/image, architecture and dependency/checker definitions, and renews
weekly. Every restore must load all required namespaces; a miss or failed check
falls back to the normal dependency installer. The complete tests still run,
and live weather is fetched anew for every admitted render. State and delivery
gates are unchanged. Standard public-repository Ubuntu runners remain in use.

The 27 December 2026 morning publication baseline spent 25 seconds setting up R,
33 seconds in dependency setup, 16 seconds testing and 10 seconds rendering
([run 52053976853](https://github.com/ckrusemd/pushoverr-weather-forecast/actions/runs/52053976853)).
Compare the dependency step on a second run with the same cache key; first-run
cache population is deliberately not counted as a warm-cache speedup.

## License

MIT
