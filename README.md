# Paperless-ngx for Railway

![Template Header](https://raw.githubusercontent.com/vergissberlin/railwayapp-paperless-ngx/main/template-header.svg)

Deploy [Paperless-ngx](https://docs.paperless-ngx.com/) on Railway, done properly: **Postgres 18**, **Valkey** (no Bitnami), **Gotenberg** and **Apache Tika**, with pinned versions, generated credentials and OCR.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/paperless-ngx-7?referralCode=2_sIT9)

# Deploy and Host Paperless-ngx

Five services, wired together over Railway's private network: Paperless-ngx (web UI, consumer, OCR), Postgres 18, password-protected Valkey, and Gotenberg plus Tika for Office documents and emails.

## About Hosting Paperless-ngx

Each component runs as its own service with health checks. Only Paperless has a public domain; Postgres, Valkey, Gotenberg and Tika stay private. Paperless keeps data, media and the consume folder on one persistent volume, and Postgres has its own volume. The admin user, admin password, secret key and database and broker passwords are generated on deploy.

## Why Deploy Paperless-ngx on Railway

* One click instead of wiring five services, volumes and secrets by hand
* Postgres 18 and Valkey instead of SQLite and Bitnami images
* Gotenberg and Tika included, so DOCX, XLSX, PPTX, ODT and EML files are converted and indexed
* OCR with OCRmyPDF for scanned PDFs and images
* `PAPERLESS_URL` set to the Railway domain, so login, CSRF and allowed hosts work immediately
* Pinned versions, Renovate update PRs and Release-Please releases

## Common Use Cases

* Personal or family document archive for invoices, contracts and letters
* Searchable archive for a small business or association
* Scan-to-archive workflow with OCR and automatic tagging
* Document backend for scripts and apps through the Paperless REST API

## Dependencies for Paperless-ngx

| Service | Source | Version | Volume | Public |
| --- | --- | --- | --- | --- |
| Paperless | `paperless/` (from `ghcr.io/paperless-ngx/paperless-ngx`) | 3.6.0 | `/usr/src/paperless/storage` | yes (port 8000) |
| Postgres | `ghcr.io/railwayapp-templates/postgres-ssl:18` | 18 | `/var/lib/postgresql/data` | no |
| Valkey | `valkey/` (from `valkey/valkey`) | 9.2.2-alpine | none (task queue only) | no |
| Gotenberg | `gotenberg/` (from `gotenberg/gotenberg`) | 8.40.0 | none | no |
| Tika | `tika/` (from `apache/tika`) | 3.4.0.0 | none | no |

Paperless, Valkey, Gotenberg and Tika are built from this repository. Each folder contains a thin Dockerfile that pins the upstream image, so Renovate can update versions here.

### Deployment Dependencies

* [Paperless-ngx](https://docs.paperless-ngx.com/)
* [PostgreSQL](https://www.postgresql.org/), [Valkey](https://valkey.io/)
* [Gotenberg](https://gotenberg.dev/), [Apache Tika](https://tika.apache.org/)

## 🏗️ Architecture

```mermaid
flowchart LR
    Client(["🌐 Client"]) -->|HTTPS| Domain["Railway Public Domain"]
    Domain -->|"8000"| App["Paperless-ngx"]
    App --> Volume[("Volume /usr/src/paperless/storage\ndata · media · consume")]
    App -->|"5432"| DB[("Postgres 18")]
    App -->|"6379"| Broker[("Valkey 9")]
    App -->|"9998"| Tika["Apache Tika"]
    App -->|"3000"| Gotenberg["Gotenberg"]
```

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

## ⚙️ Variables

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

## 📏 Resources

About 1.1 GB RAM in total at idle (Paperless ~0.7 GB, Tika ~0.25 GB, Postgres ~0.13 GB), near-zero CPU.

## 🔄 Upgrading

* Image versions are pinned in the service folders. Renovate opens pull requests for new versions.
* Paperless: read the [release notes](https://github.com/paperless-ngx/paperless-ngx/releases) before a major upgrade.
* Postgres is pinned to major `18`. Major upgrades need a dump and restore.
* If Postgres restarts while Paperless is starting, simply redeploy Paperless.

## 🪲 Bug Reporting

[Submit an issue](https://github.com/vergissberlin/railwayapp-paperless-ngx/issues/new) or a pull request.

<!-- footer -->
---

[![Airbyte](https://img.shields.io/badge/Airbyte-615EFF?style=for-the-badge&logo=airbyte&logoColor=white)](https://github.com/vergissberlin/railwayapp-airbyte) [![Apache Airflow](https://img.shields.io/badge/Apache%20Airflow-017CEE?style=for-the-badge&logo=apacheairflow&logoColor=white)](https://github.com/vergissberlin/railwayapp-airflow) [![CloudBeaver](https://img.shields.io/badge/CloudBeaver-382923?style=for-the-badge&logo=dbeaver&logoColor=white)](https://github.com/vergissberlin/railwayapp-cloudbeaver-ce) [![CodiMD](https://img.shields.io/badge/CodiMD-0F766E?style=for-the-badge&logo=markdown&logoColor=white)](https://github.com/vergissberlin/railwayapp-codimd) [![Django](https://img.shields.io/badge/Django-092E20?style=for-the-badge&logo=django&logoColor=white)](https://github.com/vergissberlin/railwayapp-django) [![Email Service](https://img.shields.io/badge/Email%20Service-2563EB?style=for-the-badge&logo=maildotru&logoColor=white)](https://github.com/vergissberlin/railwayapp-email) [![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://github.com/vergissberlin/railwayapp-fastapi) [![Flask](https://img.shields.io/badge/Flask-3fad48?style=for-the-badge&logo=flask&logoColor=white)](https://github.com/vergissberlin/railwayapp-flask) [![Flowise](https://img.shields.io/badge/Flowise-4F46E5?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://github.com/vergissberlin/railwayapp-flowise) [![GitLab CE](https://img.shields.io/badge/GitLab%20CE-FC6D26?style=for-the-badge&logo=gitlab&logoColor=white)](https://github.com/vergissberlin/railwayapp-gitlab) [![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)](https://github.com/vergissberlin/railwayapp-grafana) [![Home Assistant](https://img.shields.io/badge/Home%20Assistant-18BCF2?style=for-the-badge&logo=homeassistant&logoColor=white)](https://github.com/vergissberlin/railwayapp-homeassistant) [![InfluxDB](https://img.shields.io/badge/InfluxDB-22ADF6?style=for-the-badge&logo=influxdb&logoColor=white)](https://github.com/vergissberlin/railwayapp-influxdb) [![MJML](https://img.shields.io/badge/MJML-F45E43?style=for-the-badge&logo=mjml&logoColor=white)](https://github.com/vergissberlin/railwayapp-mjml) [![MongoDB](https://img.shields.io/badge/MongoDB-47A248?style=for-the-badge&logo=mongodb&logoColor=white)](https://github.com/vergissberlin/railwayapp-mongodb) [![Mosquitto MQTT](https://img.shields.io/badge/Mosquitto%20MQTT-3C5280?style=for-the-badge&logo=eclipsemosquitto&logoColor=white)](https://github.com/vergissberlin/railwayapp-mqtt) [![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://github.com/vergissberlin/railwayapp-mysql) [![n8n](https://img.shields.io/badge/n8n-EA4B71?style=for-the-badge&logo=n8n&logoColor=white)](https://github.com/vergissberlin/railwayapp-n8n) [![Node.js](https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://github.com/vergissberlin/railwayapp-nodejs) [![Node-RED](https://img.shields.io/badge/Node-RED-8F0000?style=for-the-badge&logo=nodered&logoColor=white)](https://github.com/vergissberlin/railwayapp-nodered) [![OpenSearch](https://img.shields.io/badge/OpenSearch-005EB8?style=for-the-badge&logo=opensearch&logoColor=white)](https://github.com/vergissberlin/railwayapp-opensearch) [![Open WebUI](https://img.shields.io/badge/Open%20WebUI-D68E42?style=for-the-badge&logo=ollama&logoColor=white)](https://github.com/vergissberlin/railwayapp-openwebui) [![Operately](https://img.shields.io/badge/Operately-3185FF?style=for-the-badge&logo=operately&logoColor=white)](https://github.com/vergissberlin/railwayapp-operately) [![Outerbase Studio](https://img.shields.io/badge/Outerbase%20Studio-000000?style=for-the-badge&logo=outerbase&logoColor=white)](https://github.com/vergissberlin/railwayapp-outerbase-studio) [![Paperless-ngx](https://img.shields.io/badge/Paperless--ngx-17541F?style=for-the-badge&logo=paperlessngx&logoColor=white)](https://github.com/vergissberlin/railwayapp-paperless-ngx) [![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://github.com/vergissberlin/railwayapp-postgresql) [![Redis](https://img.shields.io/badge/Redis-DC382D?style=for-the-badge&logo=redis&logoColor=white)](https://github.com/vergissberlin/railwayapp-redis) [![TYPO3 CMS](https://img.shields.io/badge/TYPO3%20CMS-FF8700?style=for-the-badge&logo=typo3&logoColor=white)](https://github.com/vergissberlin/railwayapp-typo3)
