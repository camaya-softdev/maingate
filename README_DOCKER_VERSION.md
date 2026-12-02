# Maingate Setup (Docker)

## Prerequisites

* **Docker & Docker Compose** installed and running.
* **Node Version Manager (`nvm`)** (recommended) or **Node.js v12** installed directly (see installation options below).

---

### Installing Node.js (Choose One Option)

#### Option A: Using `nvm` (Recommended)

1. **Install `nvm`:**
   * **macOS / Linux:** Follow the installation instructions in the official [nvm GitHub repository](https://github.com/nvm-sh/nvm#installing-and-updating).
   * **Windows:** Download and run the installer from [nvm-windows releases](https://github.com/coreybutler/nvm-windows/releases).

2. **Install and activate Node.js v12:**
   ```sh
   nvm install 12
   nvm use 12
   ```

#### Option B: Direct Node.js Installation (Without `nvm`)

1. Download the **Node.js v12.x** installer for your OS from the [Node.js Previous Releases page](https://nodejs.org/en/about/previous-releases).
2. Run the installer and verify the installation in your terminal:
   ```sh
   node -v
   ```

---

## 1. Configuration

### Docker & Web Server
Duplicate the template configuration files before starting the containers:

```sh
cp docker-compose-dev.yml.save docker-compose-dev.yml
cp nginx/default.conf.save nginx/default.conf
```

### Laravel Environment
Copy `.env.example` to `.env` and populate the required credentials:

```sh
cp .env.example .env
```

**Required Credentials:**
* **Database:** Local MySQL connection details (`DB_*`)
* **Broadcasting:** Pusher app keys (`PUSHER_*`) - [Pusher](https://pusher.com/)
* **Mail:** SMTP server configuration (`MAIL_*`)

---

## 2. Start Docker Services

Build and start the containers:

```sh
docker compose -f docker-compose-dev.yml up --build
```

*(Optional)* Add the `-d` flag to run the containers in detached (background) mode.

---

## 3. Build Frontend Assets

1. **Verify Node.js v12 is active:**
   *(If using `nvm`, ensure you ran `nvm use 12`)*
   ```sh
   node -v
   ```

2. **Install dependencies:**
   ```sh
   npm install
   ```

3. **Compile assets:**
   * **Development (with file watcher):**
     ```sh
     npm run watch
     ```
   * **Production:**
     ```sh
     npm run prod
     ```

---

## 4. Access the Application

Once the containers are running and assets are compiled, open your browser and navigate to:

* **URL:** [https://localhost](https://localhost)
