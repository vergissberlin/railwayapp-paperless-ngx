# Paperless-ngx for railway.app

![Template Header](./template-header.svg)

Deploy [Paperless-ngx](https://docs.paperless-ngx.com/) on Railway, done properly: Postgres 18, Valkey (no Bitnami), Gotenberg and Tika, all with pinned image versions, generated secrets and one persistent volume.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/0A3oNx?referralCode=2_sIT9&utm_medium=integration&utm_source=template&utm_campaign=generic)

## ✨ Features

* Paperless-ngx `3.6.0` with PostgreSQL 18 (`postgres-ssl:18`), explicit `PAPERLESS_DBENGINE=postgresql`
* Valkey `9.2.2` as broker, password protected, no Bitnami image
* Gotenberg `8.40.0` and Apache Tika `3.4.0.0` for Office documents, emails and more (DOCX, XLSX, PPTX, ODT, EML, ...)
* Admin user, admin password, Django secret key and database/broker passwords are generated on deploy
* `PAPERLESS_URL` is set to the Railway public domain, so CSRF, CORS and allowed hosts work out of the box
* One persistent volume for data, media and consume, plus Postgres on its own volume
* All images pinned, Renovate keeps them current, Release-Please tags template releases
* Lean defaults: 1 web worker, 1 task worker, services talk over the private network only

## 🏗️ Architecture

```mermaid
flowchart LR
    Client(["🌐 Client"]) -->|HTTPS| Domain["Railway Public Domain"]
    Domain -->|"8000"| App["Paperless\nghcr.io/paperless-ngx/paperless-ngx"]
    App --> Volume[("Volume /usr/src/paperless/storage\ndata · media · consume")]
    App -->|"5432"| DB[("Postgres 18\npostgres-ssl:18")]
    App -->|"6379"| Broker[("Valkey 9")]
    App -->|"9998"| Tika["Apache Tika"]
    App -->|"3000"| Gotenberg["Gotenberg"]
```

| Service | Image (pinned) | Volume | Public |
|---|---|---|---|
| Paperless | `ghcr.io/paperless-ngx/paperless-ngx:3.6.0` | `/usr/src/paperless/storage` | yes (port 8000) |
| Postgres | `ghcr.io/railwayapp-templates/postgres-ssl:18` | `/var/lib/postgresql/data` | no |
| Valkey | `valkey/valkey:9.2.2-alpine` | none (task queue only) | no |
| Gotenberg | `gotenberg/gotenberg:8.40.0` | none | no |
| Tika | `apache/tika:3.4.0.0` | none | no |

Railway allows one volume per service. Paperless therefore keeps everything below a single mount:

```bash
PAPERLESS_DATA_DIR=/usr/src/paperless/storage/data
PAPERLESS_MEDIA_ROOT=/usr/src/paperless/storage/media
PAPERLESS_CONSUMPTION_DIR=/usr/src/paperless/storage/consume
```

## 🐍 How to Deploy

1. Click **Deploy on Railway** and deploy. All secrets are generated for you.
2. Wait until all five services are green. The first start of Paperless takes about a minute (migrations).
3. Open the public domain of the **Paperless** service.
4. Log in with user `admin` and the password from the `PAPERLESS_ADMIN_PASSWORD` variable of the Paperless service. Change it in the UI afterwards.

### Variables you may want to change

```bash
PAPERLESS_OCR_LANGUAGE=eng          # e.g. deu+eng (extra languages also need PAPERLESS_OCR_LANGUAGES)
PAPERLESS_TIME_ZONE=UTC             # e.g. Europe/Berlin
PAPERLESS_TASK_WORKERS=1            # raise for faster parallel consumption (uses more RAM)
PAPERLESS_WEBSERVER_WORKERS=1
PAPERLESS_URL=https://${{RAILWAY_PUBLIC_DOMAIN}}   # set your custom domain here after adding one
```

`PAPERLESS_ALLOWED_HOSTS=healthcheck.railway.app` must stay, it lets the Railway healthcheck reach Paperless.

## 👩‍💻 How to Use

* Upload documents in the web UI, via the API (`/api/documents/post_document/`) or the mobile apps.
* Office documents and emails are converted through Tika and Gotenberg automatically.
* The consume folder lives on the volume (`/usr/src/paperless/storage/consume`). Railway has no file share, so the web upload and the API are the practical ways in.
* Back up with `document_exporter` (Railway shell) or snapshot the volumes in the Railway dashboard.

## 📊 Resources

Measured in a test project (idle, after processing a PDF and a DOCX):

| Service | RAM | CPU |
|---|---|---|
| Paperless | ~0.7 GB | ~0 (peaks of 0.5 vCPU while OCR runs) |
| Tika | ~0.25 GB | ~0 |
| Postgres | ~0.13 GB | ~0 |
| Valkey / Gotenberg | < 0.05 GB idle (Gotenberg grows while converting) | ~0 |
| **Total** | **~1.1 GB** | |

Storage: about 0.25 GB at start, growing with your documents. Plan for roughly 12–15 USD per month on Railway for one idle instance.

## 🔄 Upgrading

* Image versions are pinned. Renovate opens pull requests for new versions.
* Paperless: read the [release notes](https://github.com/paperless-ngx/paperless-ngx/releases) and bump the image tag of the Paperless service.
* Postgres is pinned to major `18`. Major upgrades need a dump and restore, they are not done automatically.
* If Postgres restarts while Paperless is starting, simply redeploy Paperless.

## 🪲 Bug Reporting

If you find a bug in the template for railway, you can [submit an issue](https://github.com/vergissberlin/railwayapp-paperless-ngx/issues/new) to the GitHub Repository. Even better you can submit a Pull Request with a fix.

## 🐳  Local Development

```bash
cp .env.example .env
docker compose up -d
```

Open http://localhost:8000 and log in with the admin credentials from `.env`.

## 💬 Support

Questions or feedback? Visit the [template forum on Railway Central Station](https://station.railway.com/templates).

<!-- footer -->
---

[![Airbyte](https://img.shields.io/badge/Airbyte-615EFF?style=for-the-badge&logo=airbyte&logoColor=white)](https://github.com/vergissberlin/railwayapp-airbyte) [![Apache Airflow](https://img.shields.io/badge/Apache%20Airflow-017CEE?style=for-the-badge&logo=apacheairflow&logoColor=white)](https://github.com/vergissberlin/railwayapp-airflow) [![CloudBeaver](https://img.shields.io/badge/CloudBeaver-382923?style=for-the-badge&logo=dbeaver&logoColor=white)](https://github.com/vergissberlin/railwayapp-cloudbeaver-ce) [![CodiMD](https://img.shields.io/badge/CodiMD-0F766E?style=for-the-badge&logo=markdown&logoColor=white)](https://github.com/vergissberlin/railwayapp-codimd) [![Django](https://img.shields.io/badge/Django-092E20?style=for-the-badge&logo=django&logoColor=white)](https://github.com/vergissberlin/railwayapp-django) [![Email Service](https://img.shields.io/badge/Email%20Service-2563EB?style=for-the-badge&logo=maildotru&logoColor=white)](https://github.com/vergissberlin/railwayapp-email) [![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://github.com/vergissberlin/railwayapp-fastapi) [![Flask](https://img.shields.io/badge/Flask-3fad48?style=for-the-badge&logo=flask&logoColor=white)](https://github.com/vergissberlin/railwayapp-flask) [![Flowise](https://img.shields.io/badge/Flowise-4F46E5?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://github.com/vergissberlin/railwayapp-flowise) [![GitLab CE](https://img.shields.io/badge/GitLab%20CE-FC6D26?style=for-the-badge&logo=gitlab&logoColor=white)](https://github.com/vergissberlin/railwayapp-gitlab) [![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)](https://github.com/vergissberlin/railwayapp-grafana) [![Home Assistant](https://img.shields.io/badge/Home%20Assistant-18BCF2?style=for-the-badge&logo=homeassistant&logoColor=white)](https://github.com/vergissberlin/railwayapp-homeassistant) [![InfluxDB](https://img.shields.io/badge/InfluxDB-22ADF6?style=for-the-badge&logo=influxdb&logoColor=white)](https://github.com/vergissberlin/railwayapp-influxdb) [![MJML](https://img.shields.io/badge/MJML-F45E43?style=for-the-badge&logo=mjml&logoColor=white)](https://github.com/vergissberlin/railwayapp-mjml) [![MongoDB](https://img.shields.io/badge/MongoDB-47A248?style=for-the-badge&logo=mongodb&logoColor=white)](https://github.com/vergissberlin/railwayapp-mongodb) [![Mosquitto MQTT](https://img.shields.io/badge/Mosquitto%20MQTT-3C5280?style=for-the-badge&logo=eclipsemosquitto&logoColor=white)](https://github.com/vergissberlin/railwayapp-mqtt) [![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://github.com/vergissberlin/railwayapp-mysql) [![n8n](https://img.shields.io/badge/n8n-EA4B71?style=for-the-badge&logo=n8n&logoColor=white)](https://github.com/vergissberlin/railwayapp-n8n) [![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://github.com/vergissberlin/railwayapp-nodejs) [![Node-RED](https://img.shields.io/badge/Node-RED-8F0000?style=for-the-badge&logo=nodered&logoColor=white)](https://github.com/vergissberlin/railwayapp-nodered) [![OpenSearch](https://img.shields.io/badge/OpenSearch-005EB8?style=for-the-badge&logo=opensearch&logoColor=white)](https://github.com/vergissberlin/railwayapp-opensearch) [![Open WebUI](https://img.shields.io/badge/Open%20WebUI-D68E42?style=for-the-badge&logo=ollama&logoColor=white)](https://github.com/vergissberlin/railwayapp-openwebui) [![Operately](https://img.shields.io/badge/Operately-3185FF?style=for-the-badge&logo=operately&logoColor=white)](https://github.com/vergissberlin/railwayapp-operately) [![Outerbase Studio](https://img.shields.io/badge/Outerbase%20Studio-000000?style=for-the-badge&logo=outerbase&logoColor=white)](https://github.com/vergissberlin/railwayapp-outerbase-studio) [![Paperless-ngx](https://img.shields.io/badge/Paperless--ngx-17541F?style=for-the-badge&logo=paperlessngx&logoColor=white)](https://github.com/vergissberlin/railwayapp-paperless-ngx) [![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://github.com/vergissberlin/railwayapp-postgresql) [![Redis](https://img.shields.io/badge/Redis-DC382D?style=for-the-badge&logo=redis&logoColor=white)](https://github.com/vergissberlin/railwayapp-redis) [![TYPO3 CMS](https://img.shields.io/badge/TYPO3%20CMS-FF8700?style=for-the-badge&logo=typo3&logoColor=white)](https://github.com/vergissberlin/railwayapp-typo3)
