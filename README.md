# README

See the challenge description [here](Task.md).

## 💡 Ideation

### User Stories

- As a home cook, I want to select ingredients I already have at home so that I can discover recipes I can prepare with them.
- As a home cook, I want to view recipes tailored to those selected ingredients so that I can plan meals using what’s available in my kitchen.
- As a home cook, I want smart ingredient suggestions as I type so that I can add items quickly and avoid spelling mistakes.

### Future Enhancements

- User accounts to store available ingredient lists.
- Mark recipes as favourites to quickly access the ones my household enjoys most.
- Add images to recipes to make them more visually appealing (consider AI-generated images based on cooking instructions).
- Separate core and supplementary ingredients (e.g. we always have water, usually have oil, sugar; users should select the core ingredients they actually have, such as meat or vegetables).

## 🧑‍💻 Implementation

### Tech Stack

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

### Development Process

- Read the assignment carefully several times to ensure full understanding.  
- Created a rough plan outlining the desired result, features, and technologies to use.  
- Completed the Ruby on Rails tutorial (store app).  
- Worked on ingredient import functionality.  
- Developed ingredient normalisation logic using Test-Driven Development (TDD).
- Created separate pages for ingredient selection and recipe display.  
- Initially worked on a smaller dataset, then decided to load full data and optimised the normaliser to improve performance.  
- Added pagination.  
- Moved search functionality to the recipes page for better user experience.  
- Refactored recipe display layout.  
- Added more fields (initially opted for a simple version without ratings, cooking time, etc.).  
- Integrated Bootstrap for an improved interface.  
- Deployed to DigitalOcean.  
- Developed a test suite to validate key features.
- Wrote README (notes taken throughout development).  
- Conducted final testing before submission.

## ⚠️ Known Issues
- The ingredients list is not fully normalised. The normalisation algorithm requires further improvement to ensure that all ingredients are parsed into consistent entities.

## ⚖️ Trade-offs
- **Stack:** Python/Django vs. Ruby on Rails. Chose Ruby as it aligns with the assignment and company’s tech stack.  
- **Database:** SQLite vs. MySQL vs. PostgreSQL. Selected SQLite for its simplicity and lightweight setup.  
- **Pagination:** Pagy, Kaminari, will_paginate. Pagy was chosen for its popularity and ease of setup.  
- **CSS framework:** Bootstrap vs. Tailwind. Bootstrap was selected for quick, out-of-the-box styling.  
- **Testing:** Automated vs. Manual. Opted for manual testing given the project’s simplicity.  
- **Ingredient handling:** Normalisation vs. full-text search. Chose normalisation for better runtime app performance, although the dataset’s inconsistency made this a challenging choice.

## 🤖 AI Usage

### Tools

- **ChatGPT**
    - Brainstorming ideas: task approach, framework comparisons, etc.
    - Code explanations.
    - Minor code tweaks.
    - Algorithm for ingredient normalisation crafting.
    - README refinement.
- **OpenAI Codex (VS code)**
    - Generating small code snippets based on feature ideas, later reviewed and adapted.
- **GitHub Copilot (VS code)**
    - Smart autocompletion (sometimes helpful, occasionally misleading).
    - Assisted with Bootstrap integration.  
    - Helped troubleshoot Kamal deployment errors.

### Validation and refinement of AI-generated code

- Disabled agent mode to reduce unnecessary noise.  
- Requested step-by-step instructions for clarity.  
- Asked AI to highlight changes via comments for easier review.  
- Cross-checked unclear explanations against official documentation.  
- Copied and adapted code snippets in small steps, ensuring the app remained functional throughout.

## ⚙️ Running the App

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
