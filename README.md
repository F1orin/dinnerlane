# README

## Overview

Dinnerlane is a Rails 8 prototype that answers the “what can I cook with what I have?” question. The app ingests the supplied AllRecipes dataset (scraped from www.allrecipes.com) into normalized `recipes`, `ingredients`, and `recipe_ingredients` tables, then lets people type pantry items with an autocomplete search. Selected ingredients are stored in session state, and the UI splits the results into perfect matches (recipes that include every chosen ingredient), partial matches ranked by overlap count, and a paginated stream of random inspirations when nothing fits yet. Each recipe card exposes ratings, timings, categories, and the full ingredient list in a modal so users can decide quickly without leaving the page.

## Screenshots

#### Ingredient search flow
<img src="screenshots/img-1.png" alt="Ingredient search flow" width="75%">

#### Recipe matches view
<img src="screenshots/img-2.png" alt="Recipe matches view" width="75%">

#### Recipe detail modal
<img src="screenshots/img-3.png" alt="Recipe detail modal" width="75%">

## Tech Stack

- **App**
    - Ruby 3.4.7 with Rails 8.1.1
    - Active Record with SQLite
    - Puma web server
    - Pagination: Pagy with Bootstrap extra
    - Bootstrap (via CDN) for styling
- **Development Environment**
    - VS Code Dev Containers
    - DBeaver for database inspection
- **Deployment**
    - Docker with Docker Hub registry
    - DigitalOcean droplet with Ubuntu 24.04 (LTS)
    - Kamal deploy configuration

## Running the App

### Configuration

Rails credentials handle sensitive data. For production, set:

```bash
RAILS_MASTER_KEY=<value from config/master.key>
```

### Database setup

#### Development

```bash
# Install dependencies
bundle install

# Setup database (create, migrate, seed)
bin/setup

# Or manually:
bin/rails db:prepare
bin/rails db:seed
```

The seed data is loaded from `db/seed_data/recipes-en.json`.

Smaller datasets also available for testing: `recipes-10.json` and `recipes-100.json`.

#### Production

The database is automatically prepared on first run via the Docker entrypoint script.

### How to run the test suite

```bash
# Run all tests
bin/rails test

# Run system tests
bin/rails test:system

# Prepare test database
bin/rails db:test:prepare
```

Testing tools:
- Minitest (Rails default)
- Capybara with Selenium WebDriver for system tests
- GitHub Actions CI runs tests automatically on push

### Code quality tools

```bash
# Run RuboCop (style checking)
bundle exec rubocop

# Run Brakeman (security analysis)
bundle exec brakeman

# Run bundler-audit (check for vulnerable gems)
bundle exec bundler-audit
```

### Services Overview

- **Web server**: Puma (configured in `config/puma.rb`)
- **Job processing**: Solid Queue (runs in-process via `SOLID_QUEUE_IN_PUMA=true`)
- **Cache**: SQLite-backed (see `config/database.yml` cache section)

### Running locally

```bash
# Start the server
bin/rails server

# Access at http://localhost:3000
# Health check: http://localhost:3000/up
```

### Deployment

This application uses Kamal for containerized deployment to DigitalOcean:

```bash
# First-time setup
#  Add secrets to .kamal/secrets:
#    KAMAL_REGISTRY_PASSWORD=<docker-hub-token>
#    RAILS_MASTER_KEY=<value-from-config/master.key>

# Deploy
kamal deploy

# Other useful commands
kamal app logs -f                   # Tail logs
kamal app exec 'bin/rails db:seed'  # Populate the database
kamal redeploy                      # Redeploy latest image
```

Swap space increase may be required on smaller production servers to seed the database:

```bash
# SSH into server
ssh root@<server_ip>

# Check current swap
free -h

# Create 2GB swap file
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Make it permanent
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

# Verify
free -h
```
